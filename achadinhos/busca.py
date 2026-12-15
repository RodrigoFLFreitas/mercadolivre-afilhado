"""Busca em segundo plano: mais vendidos -> preço -> filtro de desconto."""
import threading
from concurrent.futures import ThreadPoolExecutor, as_completed

from . import banco, regras
from .mercadolivre import ErroML, consultar

MAX_PRODUTOS = 500
MAX_SUBCATEGORIAS = 10
estado = {"rodando": False, "feitos": 0, "total": 0, "novas": 0, "mensagem": "", "erro": ""}
_trava = threading.Lock()


def iniciar(ml):
    with _trava:
        if estado["rodando"]:
            return False
        estado.update(rodando=True, feitos=0, total=0, novas=0, erro="",
                      mensagem="Consultando os mais vendidos…")
    threading.Thread(target=_rodar, args=(ml,), daemon=True).start()
    return True


def _rodar(ml):
    try:
        executar(ml)
    except ErroML as e:
        estado["erro"] = str(e)
    except Exception as e:  # a tela precisa saber que parou
        estado["erro"] = f"A busca parou por um erro inesperado: {e!r}"
    finally:
        estado["rodando"] = False


def _ranking(ml, cat):
    try:
        return ml.mais_vendidos(cat)
    except ErroML as e:
        if e.status == 404:  # categoria sem ranking
            return []
        raise


def executar(ml):
    aj = banco.ajustes()
    ml.token()
    cats = []
    for raiz in aj["categorias"]:
        cats.append((raiz, ""))
        cats += [(s["id"], s["name"]) for s in ml.subcategorias(raiz)[:MAX_SUBCATEGORIAS]]

    achados, sem_suporte = {}, 0
    with ThreadPoolExecutor(5) as ex:
        for (cat, nome), ranking in zip(cats, ex.map(lambda c: _ranking(ml, c[0]), cats)):
            for r in ranking:
                if r.get("type") not in ("PRODUCT", "ITEM"):
                    sem_suporte += 1
                    continue
                pos = r.get("position") or 20
                if r["id"] not in achados or pos < achados[r["id"]][1]:
                    achados[r["id"]] = (r["type"], pos, nome)
    fila = sorted(achados.items(), key=lambda x: x[1][1])[:MAX_PRODUTOS]
    estado.update(total=len(fila), mensagem="Conferindo preços e descontos…")

    def serve(por, de):
        return (aj["preco_min"] <= por <= aj["preco_max"]
                and regras.desconto(por, de) >= aj["desconto_min"])

    falhas, bloqueios = 0, 0
    with ThreadPoolExecutor(5) as ex:
        futuros = {ex.submit(consultar, ml, pid, t, serve): (pid, t, pos, nome)
                   for pid, (t, pos, nome) in fila}
        for f in as_completed(futuros):
            pid, t, pos, nome = futuros[f]
            estado["feitos"] += 1
            try:
                d = f.result()
            except ErroML as e:
                if e.status != 404:  # 404 = produto sem anúncio ativo
                    falhas += 1
                    bloqueios += e.status == 403
                continue
            if d and not d.get("descartado"):
                estado["novas"] += banco.gravar(pid, t, d, nome, pos, aj["dias_repetir"])
    banco.limpar_vencidas()

    if not fila:
        estado["erro"] = "O Mercado Livre não devolveu mais vendidos para as categorias escolhidas."
    elif bloqueios and bloqueios == falhas and falhas >= len(fila) * 0.8:
        estado["erro"] = ("O Mercado Livre bloqueou a consulta de preços para a sua aplicação (403). "
                          "Use Testar conexão em Ajustes. Enquanto isso, dá para cadastrar ofertas na mão.")
    msg = f"{len(fila)} produtos conferidos, {estado['novas']} ofertas novas."
    if falhas:
        msg += f" {falhas} não puderam ser consultados."
    if sem_suporte:
        msg += f" {sem_suporte} foram pulados porque a API não informa o preço deles."
    estado["mensagem"] = msg


def testar(ml):
    """Testa cada permissão separadamente, para saber exatamente o que está bloqueado."""
    passos = []

    def passo(nome, fn):
        try:
            r = fn()
            passos.append({"nome": nome, "ok": True, "detalhe": ""})
            return r
        except (ErroML, KeyError, AttributeError) as e:
            passos.append({"nome": nome, "ok": False, "detalhe": str(e)})

    if not passo("App ID e chave secreta", ml.token):
        return passos
    def primeiro_ranking():
        # categorias principais podem não ter ranking próprio; as subcategorias têm
        for raiz in banco.ajustes()["categorias"] or ["MLB1574"]:
            for cat in [raiz] + [s["id"] for s in ml.subcategorias(raiz)[:MAX_SUBCATEGORIAS]]:
                ranking = _ranking(ml, cat)
                if ranking:
                    return ranking
        raise ErroML("Nenhuma categoria escolhida tem ranking de mais vendidos")

    ranking = passo("Mais vendidos", primeiro_ranking)
    pids = [r["id"] for r in ranking or [] if r.get("type") == "PRODUCT"]
    if not pids:
        passos.append({"nome": "Preço e desconto", "ok": False, "detalhe": "Nenhum produto para testar"})
        return passos
    passo("Nome e foto do produto", lambda: ml.produto(pids[0])["name"])

    def precos():
        for pid in pids:
            try:
                return ml.anuncios(pid)
            except ErroML as e:
                if e.status != 404:
                    raise
        raise ErroML("Nenhum dos produtos testados tinha anúncio ativo")
    passo("Preço e desconto", precos)
    return passos
