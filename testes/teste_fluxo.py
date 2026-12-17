"""Fluxo completo contra um Mercado Livre simulado. Rodar: python testes/teste_fluxo.py"""
import json, os, sys, tempfile, threading, time, unittest, urllib.error, urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer

estado = {"preco": 59.9, "bloqueio": False, "limite": 1, "consultas": []}


class Falso(BaseHTTPRequestHandler):
    def log_message(self, *a): pass

    def sair(self, d, s=200):
        b = json.dumps(d).encode(); self.send_response(s); self.send_header("Content-Length", str(len(b)))
        self.end_headers(); self.wfile.write(b)

    def do_POST(self):
        corpo = self.rfile.read(int(self.headers["Content-Length"])).decode()
        self.sair({"access_token": "T", "expires_in": 21600} if "client_secret=certa" in corpo else {}, 200 if "client_secret=certa" in corpo else 400)

    def do_GET(self):
        p = self.path; estado["consultas"].append(p)
        if self.headers.get("Authorization") != "Bearer T": return self.sair({}, 401)
        if p == "/categories/MLB1574": return self.sair({"children_categories": [{"id": "MLB1", "name": "Cozinha"}, {"id": "MLB2", "name": "Vazia"}]})
        if p.startswith("/categories/"): return self.sair({"children_categories": []})
        if p == "/highlights/MLB/category/MLB1":
            if estado["limite"]: estado["limite"] -= 1; return self.sair({}, 429)
            return self.sair({"content": [{"id": i, "position": n, "type": t} for n, (i, t) in enumerate(
                [("BOM", "PRODUCT"), ("SEMDESC", "PRODUCT"), ("CARO", "PRODUCT"), ("MLB777", "PRODUCT"), ("ITEM1", "ITEM"), ("UP", "USER_PRODUCT")], 1)]})
        if p.startswith("/highlights/"): return self.sair({}, 404)
        if p.endswith("/items") and estado["bloqueio"]: return self.sair({}, 403)
        precos = {"BOM": [(99, 100), (estado["preco"], 119.8)], "SEMDESC": [(50, None)], "CARO": [(900, 2000)]}
        pid = p.split("/")[2]
        if p.endswith("/items"):
            if pid not in precos: return self.sair({}, 404)
            return self.sair({"results": [{"item_id": f"MLB{n}", "price": a, "original_price": b, "condition": "new", "currency_id": "BRL", "shipping": {"free_shipping": True}} for n, (a, b) in enumerate(precos[pid])]})
        if p == "/items/ITEM1": return self.sair({"title": "Garrafa *térmica* <b>", "price": 40, "original_price": 80, "status": "active", "permalink": "https://produto.mercadolivre.com.br/x", "pictures": []})
        self.sair({"name": "Panela antiaderente", "pictures": [{"url": "http://http2.mlstatic.com/a.jpg"}]})


falso = HTTPServer(("127.0.0.1", 0), Falso); threading.Thread(target=falso.serve_forever, daemon=True).start()
os.environ.update(ML_API_BASE=f"http://127.0.0.1:{falso.server_port}", ACHADINHOS_DADOS=tempfile.mkdtemp(), ACHADINHOS_PORTA=os.environ.get("ACHADINHOS_PORTA", "8799"))
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import app
from achadinhos import banco, regras
banco.iniciar(); srv = app.HTTP(("127.0.0.1", app.PORTA), app.Servidor); threading.Thread(target=srv.serve_forever, daemon=True).start()


def api(p, d=None, cab=None):
    r = urllib.request.Request(f"http://127.0.0.1:{app.PORTA}/api/{p}", None if d is None else json.dumps(d).encode(), {"X-Achadinhos": "1"} if cab is None else cab)
    try:
        with urllib.request.urlopen(r) as x: return x.status, json.loads(x.read())
    except urllib.error.HTTPError as e: return e.code, json.loads(e.read())


def lista(s): return {o["id"]: o for o in api("ofertas?situacao=" + s)[1]["ofertas"]}


def buscar():
    assert api("buscar", {})[0] == 200
    for _ in range(200):
        time.sleep(.05); b = api("estado")[1]["busca"]
        if not b["rodando"]: return b
    raise AssertionError("busca não terminou")


AJ = {"desconto_min": 20, "preco_min": 15, "preco_max": 200, "dias_repetir": 15, "categorias": ["MLB1574"], "modelo": ""}


class Fluxo(unittest.TestCase):
    def test_1_regras(self):
        self.assertEqual(regras.reais(1234.5), "R$ 1.234,50")
        self.assertEqual(regras.desconto(100, 0), 0)
        for l, ok in [("https://meli.la/abc", 1), ("https://mercadolivre.com/sec/1", 1), ("https://www.mercadolivre.com.br/p/MLB1", 0), ("https://meli.la.golpe.com/a", 0), ("javascript:alert(1)", 0)]:
            self.assertEqual(regras.link_afiliado_valido(l, "Mercado Livre"), bool(ok), l)
        self.assertNotIn("🚚", regras.montar_texto(regras.MODELO_PADRAO, {"titulo": "a", "por": 1, "de": 0, "frete": 0, "link": "x"}))
        self.assertFalse(app.foto_permitida("https://mlstatic.com.golpe.com/a")); self.assertFalse(app.foto_permitida("https://127.0.0.1/a"))

    def test_2_fluxo(self):
        self.assertEqual(api("buscar", {})[0], 400)  # sem credencial
        self.assertEqual(api("ajustes", {**AJ, "client_id": "1", "client_secret": "errada"})[0], 200)
        self.assertIn("recusou", buscar()["erro"])
        self.assertEqual(api("ajustes", {**AJ, "client_secret": "certa"})[0], 200)
        self.assertNotIn("certa", json.dumps(api("estado")[1]))  # chave nunca volta para a tela
        b = buscar(); self.assertEqual(b["erro"], ""); self.assertEqual(b["novas"], 2)
        n = lista("nova"); self.assertEqual(set(n), {"BOM", "ITEM1"})
        self.assertEqual((n["BOM"]["por"], n["BOM"]["desconto"], n["BOM"]["categoria"]), (59.9, 50, "Cozinha"))
        self.assertIn("item_id:MLB1", n["BOM"]["url"]); self.assertTrue(n["BOM"]["foto"].startswith("https://"))
        self.assertNotIn("/products/SEMDESC", estado["consultas"])  # não gasta consulta à toa
        for i in n: self.assertEqual(api("situacao", {"id": i, "situacao": "aprovada"})[0], 200)
        self.assertEqual(api("situacao", {"id": "BOM", "situacao": "postada"})[0], 400)
        # um link ruim cancela o lote inteiro
        self.assertEqual(api("links", {"links": [{"id": "BOM", "link": "https://meli.la/1"}, {"id": "ITEM1", "link": "https://www.mercadolivre.com.br/p/1"}]})[0], 400)
        self.assertEqual(len(lista("aprovada")), 2)
        self.assertEqual(api("links", {"links": [{"id": "BOM", "link": "https://meli.la/1"}, {"id": "ITEM1", "link": "https://meli.la/1"}]})[0], 400)
        self.assertEqual(api("links", {"links": [{"id": "BOM", "link": "https://meli.la/1"}]})[0], 200)
        t = lista("pronta")["BOM"]["texto"]; self.assertIn("De ~R$ 119,80~ por *R$ 59,90* (50% OFF)", t); self.assertIn("https://meli.la/1", t)
        estado["preco"] = 69.9
        self.assertTrue(api("conferir", {"id": "BOM"})[1]["mudou"]); o = lista("pronta")["BOM"]
        self.assertIn("69,90", o["texto"]); self.assertIn("mudou", o["aviso"]); self.assertEqual(o["ja_foi"]["por"], 59.9)
        api("situacao", {"id": "BOM", "situacao": "postada"}); buscar(); self.assertNotIn("BOM", lista("nova"))
        estado["preco"] = 45; buscar(); self.assertIn("BOM", lista("nova"))  # caiu mais de 10%
        self.assertTrue(all(p["ok"] for p in api("testar", {})[1]["passos"]))
        estado["bloqueio"] = True
        self.assertTrue(any(not p["ok"] for p in api("testar", {})[1]["passos"]))
        # preço bloqueado: mais vendidos entram sem preço e o botão completa a mesma oferta
        api("situacao", {"id": "BOM", "situacao": "descartada"})
        b = buscar(); self.assertEqual(b["erro"], ""); n = lista("nova")
        self.assertEqual(n["MLB777"]["por"], 0); self.assertNotIn("BOM", n)
        self.assertEqual(api("situacao", {"id": "MLB777", "situacao": "aprovada"})[0], 400)
        imp = {"loja": "Mercado Livre", "titulo": "Panela", "por": 50, "de": 100, "frete": True, "foto": "", "link": "",
               "url": "https://www.mercadolivre.com.br/panela/p/MLB777"}
        self.assertEqual(api("manual", imp)[1], {"id": "MLB777", "situacao": "aprovada"})
        o = lista("aprovada")["MLB777"]; self.assertEqual((o["por"], o["posicao"], o["desconto"]), (50, 4, 50))
        buscar(); self.assertEqual(lista("aprovada")["MLB777"]["por"], 50)  # nova busca não apaga o preço
        self.assertEqual(api("manual", imp)[0], 400); self.assertNotIn("MLB777", lista("nova"))
        estado["bloqueio"] = False

    def test_3_manual_e_seguranca(self):
        m = {"loja": "Shopee", "titulo": "Luz LED", "link": "https://s.shopee.com.br/abc", "por": "29.9", "de": "59.9", "frete": True, "foto": ""}
        self.assertEqual(api("manual", m)[0], 200); self.assertEqual(api("manual", m)[0], 400)
        self.assertEqual(api("manual", {**m, "link": "https://shopee.com.br/produto"})[0], 400)
        self.assertEqual(api("manual", {**m, "link": "https://s.shopee.com.br/z", "por": "x"})[0], 400)
        v = {**m, "titulo": "Copo", "link": "", "url": "https://shopee.com.br/Copo-i.1.2"}
        self.assertEqual(api("manual", {**m, "link": ""})[0], 400)
        self.assertEqual(api("manual", {**v, "url": "https://shopee.com.br.golpe.com/x"})[0], 400)
        self.assertEqual(api("manual", v)[1]["situacao"], "aprovada"); self.assertEqual(api("manual", v)[0], 400)
        self.assertEqual(api("buscar", {}, {})[0], 403); self.assertEqual(api("estado", None, {"Host": "golpe.com"})[0], 403)


if __name__ == "__main__": unittest.main()
