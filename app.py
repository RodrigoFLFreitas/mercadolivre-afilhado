"""Achadinhos: abre em http://127.0.0.1:8765 e só atende este computador."""
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request
import uuid
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from achadinhos import banco, busca, regras
from achadinhos.mercadolivre import ErroML, MercadoLivre, consultar

PORTA = int(os.environ.get("ACHADINHOS_PORTA", "8765"))
RAIZ = os.path.dirname(os.path.abspath(__file__))
CREDENCIAIS = os.path.join(banco.PASTA, "credenciais.json")
HOSTS_FOTO = (".mlstatic.com", ".susercontent.com", ".shopee.com.br")
CATEGORIAS = [("MLB1574", "Casa, Móveis e Decoração"), ("MLB1246", "Beleza e Cuidado Pessoal"),
              ("MLB5726", "Eletrodomésticos"), ("MLB263532", "Ferramentas"),
              ("MLB1000", "Eletrônicos, Áudio e Vídeo"), ("MLB1648", "Informática"),
              ("MLB1051", "Celulares e Telefones"), ("MLB1276", "Esportes e Fitness"),
              ("MLB1430", "Calçados, Roupas e Bolsas"), ("MLB1132", "Brinquedos e Hobbies"),
              ("MLB1384", "Bebês"), ("MLB1071", "Pet Shop")]
_cliente = None


class Invalido(Exception):
    pass


def cliente():
    global _cliente
    if _cliente is None:
        cred = {}
        if os.path.exists(CREDENCIAIS):
            with open(CREDENCIAIS, encoding="utf-8") as f:
                cred = json.load(f)
        _cliente = MercadoLivre(cred.get("id", ""), cred.get("segredo", ""))
    return _cliente


def numero(v, nome, minimo=0, maximo=1e7):
    try:
        n = float(v)
    except (TypeError, ValueError):
        raise Invalido(f"{nome}: informe um número") from None
    if not minimo <= n <= maximo:
        raise Invalido(f"{nome}: use um valor entre {minimo:g} e {maximo:g}")
    return n


def buscar_oferta(c, oid):
    o = c.execute("SELECT * FROM ofertas WHERE id=?", (oid,)).fetchone()
    if not o:
        raise Invalido("Esta oferta não existe mais. Atualize a tela.")
    return o


# ---------- ações ----------
def a_estado(_):
    return {"contagem": banco.contar(), "busca": busca.estado, "ajustes": banco.ajustes(),
            "configurado": bool(cliente().client_id and cliente().client_secret),
            "categorias": [{"id": i, "nome": n} for i, n in CATEGORIAS],
            "modelo_padrao": regras.MODELO_PADRAO}


def a_buscar(_):
    if not (cliente().client_id and cliente().client_secret):
        raise Invalido("Preencha o App ID e a chave secreta em Ajustes antes de buscar.")
    if not banco.ajustes()["categorias"]:
        raise Invalido("Escolha ao menos uma categoria em Ajustes.")
    busca.iniciar(cliente())
    return {}


def a_situacao(d):
    destino = d.get("situacao")
    if destino not in ("nova", "aprovada", "pronta", "postada", "descartada"):
        raise Invalido("Situação desconhecida")
    with banco.conexao() as c:
        o = buscar_oferta(c, d.get("id"))
        if not o["por"] and destino in ("aprovada", "pronta", "postada"):
            raise Invalido("Falta o preço. Abra o produto e clique em Mandar para o Achadinhos.")
        if destino == "aprovada" and o["link"]:
            destino = "pronta"
        if destino in ("pronta", "postada") and not o["link"]:
            raise Invalido("Falta o link de afiliado desta oferta.")
        c.execute("UPDATE ofertas SET situacao=?, mudou_em=? WHERE id=?", (destino, time.time(), o["id"]))
    return {"situacao": destino}


def a_links(d):
    pares = [(p.get("id"), (p.get("link") or "").strip()) for p in d.get("links") or []]
    if not pares:
        raise Invalido("Nenhum link informado.")
    usados = [l for _, l in pares]
    if len(set(usados)) != len(usados):
        raise Invalido("Há links repetidos. Cada oferta precisa do seu próprio link.")
    with banco.conexao() as c:  # grava tudo ou nada
        for oid, link in pares:
            o = buscar_oferta(c, oid)
            if not regras.link_afiliado_valido(link, o["loja"]):
                raise Invalido(f"“{link[:60]}” não parece um link de afiliado ({o['loja']}). "
                               "Copie o link que o gerador de links criou.")
            if c.execute("SELECT 1 FROM ofertas WHERE link=? AND id<>?", (link, oid)).fetchone():
                raise Invalido(f"O link {link} já está em outra oferta.")
            c.execute("UPDATE ofertas SET link=?, situacao='pronta', mudou_em=? WHERE id=?",
                      (link, time.time(), oid))
    return {"salvos": len(pares)}


def a_texto(d):
    with banco.conexao() as c:
        o = buscar_oferta(c, d.get("id"))
        c.execute("UPDATE ofertas SET texto=?, aviso='' WHERE id=?", ((d.get("texto") or "").strip(), o["id"]))
    return {}


def a_conferir(d):
    with banco.conexao() as c:
        o = buscar_oferta(c, d.get("id"))
    if o["tipo"] == "MANUAL":
        raise Invalido("Oferta cadastrada na mão: confira o preço abrindo o link.")
    try:
        atual = consultar(cliente(), o["id"], o["tipo"])
    except ErroML as e:
        if e.status != 404:
            raise
        atual = None
    if not atual:
        with banco.conexao() as c:
            c.execute("UPDATE ofertas SET aviso=? WHERE id=?",
                      ("Este produto não está mais à venda. Não poste.", o["id"]))
        return {"mudou": True}
    agora = time.time()
    with banco.conexao() as c:
        c.execute("UPDATE ofertas SET aviso='' WHERE id=?", (o["id"],))
        banco.registrar_preco(c, o["id"], atual["por"], agora)
        banco.atualizar_preco(c, buscar_oferta(c, o["id"]), atual, o["posicao"], agora)
    return {"mudou": abs(atual["por"] - o["por"]) >= 0.01}


def a_manual(d):
    titulo, link = (d.get("titulo") or "").strip(), (d.get("link") or "").strip()
    foto, loja = (d.get("foto") or "").strip(), d.get("loja")
    if not titulo:
        raise Invalido("Informe o nome do produto.")
    if loja not in ("Mercado Livre", "Shopee", "Outra"):
        raise Invalido("Escolha a loja.")
    url = (d.get("url") or "").strip()
    if url and not pagina_da_loja(url, loja):
        raise Invalido("O endereço do produto não é desta loja.")
    if not link and not url:
        raise Invalido("Informe o link de afiliado.")
    if link and not regras.link_afiliado_valido(link, loja):
        raise Invalido("O link não parece ser de afiliado. Use o link criado no painel de afiliados da loja.")
    if foto and not foto_permitida(foto):
        raise Invalido("O endereço da foto precisa ser do Mercado Livre ou da Shopee. Se preferir, deixe em branco.")
    por = numero(d.get("por"), "Preço atual", 0.01)
    de = numero(d.get("de") or 0, "Preço antigo")
    agora, oid = time.time(), "M-" + uuid.uuid4().hex[:10]
    with banco.conexao() as c:
        # produto que a busca já trouxe: completa a mesma oferta em vez de duplicar
        m = re.search(r"/p/(MLB\d+)", url) if loja == "Mercado Livre" else None
        velha = c.execute("SELECT * FROM ofertas WHERE id=?", (m.group(1),)).fetchone() if m else None
        if velha and velha["situacao"] in ("aprovada", "pronta"):
            raise Invalido("Este produto já está na sua lista.")
        if velha:
            oid = velha["id"]
        if link and c.execute("SELECT 1 FROM ofertas WHERE link=? AND id<>?", (link, oid)).fetchone():
            raise Invalido("Este link já está cadastrado.")
        if url and c.execute("SELECT 1 FROM ofertas WHERE url=? AND id<>? AND situacao IN ('nova','aprovada','pronta')",
                             (url, oid)).fetchone():
            raise Invalido("Este produto já está na sua lista.")
        pos, cat = (velha["posicao"], velha["categoria"]) if velha else (0, "")
        banco.registrar_preco(c, oid, por, agora)
        c.execute("""REPLACE INTO ofertas(id,tipo,loja,titulo,por,de,frete,foto,url,link,posicao,categoria,nota,
                     situacao,visto_em,mudou_em) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
                  (oid, "MANUAL", loja, titulo, por, de, bool(d.get("frete")), foto, url or link, link, pos, cat,
                   regras.nota(pos, regras.desconto(por, de), por, bool(d.get("frete"))),
                   "pronta" if link else "aprovada", agora, agora))
    return {"id": oid, "situacao": "pronta" if link else "aprovada"}


def a_ajustes(d):
    global _cliente
    minimo, maximo = numero(d.get("preco_min"), "Preço mínimo"), numero(d.get("preco_max"), "Preço máximo", 1)
    if minimo > maximo:
        raise Invalido("O preço mínimo está maior que o máximo.")
    cats = d.get("categorias") or []
    if not all(isinstance(x, str) and re.fullmatch(r"MLB\d+", x) for x in cats):
        raise Invalido("Categoria inválida.")
    modelo = (d.get("modelo") or "").strip() or regras.MODELO_PADRAO
    if "{link}" not in modelo or "{preco}" not in modelo:
        raise Invalido("O modelo do post precisa ter {preco} e {link}.")
    banco.salvar_ajustes({
        "desconto_min": int(numero(d.get("desconto_min"), "Desconto mínimo", 1, 90)),
        "preco_min": minimo, "preco_max": maximo,
        "dias_repetir": int(numero(d.get("dias_repetir"), "Dias para repetir", 0, 365)),
        "categorias": cats, "modelo": modelo})
    cid, seg = (d.get("client_id") or "").strip(), (d.get("client_secret") or "").strip()
    if cid or seg:
        novo = {"id": cid or cliente().client_id, "segredo": seg or cliente().client_secret}
        with open(CREDENCIAIS, "w", encoding="utf-8") as f:
            json.dump(novo, f)
        _cliente = None
    return {}


def a_testar(_):
    return {"passos": busca.testar(cliente())}


POSTS = {"buscar": a_buscar, "situacao": a_situacao, "links": a_links, "texto": a_texto,
         "conferir": a_conferir, "manual": a_manual, "ajustes": a_ajustes, "testar": a_testar}


# ---------- servidor ----------
def pagina_da_loja(url, loja):
    p = urllib.parse.urlparse(url)
    dominio = {"Mercado Livre": ".mercadolivre.com.br", "Shopee": ".shopee.com.br"}.get(loja)
    return p.scheme == "https" and bool(dominio) and ("." + (p.hostname or "")).endswith(dominio)


def foto_permitida(url):
    p = urllib.parse.urlparse(url)
    return p.scheme == "https" and ("." + (p.hostname or "")).endswith(HOSTS_FOTO)


class SemRedirecionar(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a):
        return None


class Servidor(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def responder(self, status, corpo, tipo="application/json; charset=utf-8"):
        if not isinstance(corpo, bytes):
            corpo = json.dumps(corpo, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(corpo)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(corpo)

    def local(self):
        # impede que outro site, aberto no mesmo navegador, converse com este servidor
        if self.headers.get("Host") in (f"127.0.0.1:{PORTA}", f"localhost:{PORTA}"):
            return True
        self.responder(403, {"erro": "Acesso negado"})
        return False

    def do_GET(self):
        if not self.local():
            return
        u = urllib.parse.urlparse(self.path)
        q = dict(urllib.parse.parse_qsl(u.query))
        if u.path == "/":
            with open(os.path.join(RAIZ, "tela", "index.html"), "rb") as f:
                return self.responder(200, f.read(), "text/html; charset=utf-8")
        if u.path == "/api/estado":
            return self.executar(a_estado, None)
        if u.path == "/api/ofertas":
            return self.executar(lambda _: {"ofertas": banco.listar(q.get("situacao", "nova"))}, None)
        if u.path == "/foto":
            return self.foto(q.get("id", ""))
        self.responder(404, {"erro": "Não encontrado"})

    def do_POST(self):
        if not self.local():
            return
        if self.headers.get("X-Achadinhos") != "1":
            return self.responder(403, {"erro": "Acesso negado"})
        acao = POSTS.get(self.path.removeprefix("/api/"))
        if not acao:
            return self.responder(404, {"erro": "Não encontrado"})
        tamanho = int(self.headers.get("Content-Length") or 0)
        if tamanho > 1_000_000:
            return self.responder(413, {"erro": "Conteúdo grande demais"})
        try:
            dados = json.loads(self.rfile.read(tamanho) or b"{}")
        except ValueError:
            return self.responder(400, {"erro": "Dados inválidos"})
        self.executar(acao, dados)

    def executar(self, fn, dados):
        try:
            self.responder(200, fn(dados))
        except (Invalido, ErroML) as e:
            self.responder(400, {"erro": str(e)})
        except Exception as e:
            print("Erro:", repr(e), file=sys.stderr)
            self.responder(500, {"erro": "Erro inesperado. Veja a janela preta do programa."})

    def foto(self, oid):
        with banco.conexao() as c:
            o = c.execute("SELECT foto FROM ofertas WHERE id=?", (oid,)).fetchone()
        if not o or not foto_permitida(o["foto"]):
            return self.responder(404, {"erro": "Sem foto"})
        try:
            abridor = urllib.request.build_opener(SemRedirecionar)
            req = urllib.request.Request(o["foto"], headers={"User-Agent": "Achadinhos/1.0"})
            with abridor.open(req, timeout=15) as r:
                tipo = r.headers.get_content_type()
                corpo = r.read(8_000_000)
        except OSError:
            return self.responder(502, {"erro": "Não foi possível baixar a foto"})
        if tipo not in ("image/jpeg", "image/png", "image/webp"):
            return self.responder(502, {"erro": "Formato de foto não aceito"})
        self.responder(200, corpo, tipo)


class HTTP(ThreadingHTTPServer):
    allow_reuse_address = os.name != "nt"  # no Windows isso deixaria abrir duas cópias
    daemon_threads = True


def principal():
    endereco = f"http://127.0.0.1:{PORTA}"
    try:
        srv = HTTP(("127.0.0.1", PORTA), Servidor)
    except OSError:
        print("O Achadinhos já está aberto. Abrindo a tela…")
        webbrowser.open(endereco)
        return
    banco.iniciar()
    print(f"\n  Achadinhos rodando em {endereco}\n  Deixe esta janela aberta. Para encerrar, feche-a.\n")
    if "--sem-navegador" not in sys.argv:
        webbrowser.open(endereco)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    principal()
