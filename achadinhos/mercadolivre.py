"""Cliente da API oficial do Mercado Livre (somente leitura, sem bibliotecas externas)."""
import json
import os
import threading
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = os.environ.get("ML_API_BASE", "https://api.mercadolibre.com")


class ErroML(Exception):
    def __init__(self, mensagem, status=0):
        super().__init__(mensagem)
        self.status = status


class MercadoLivre:
    def __init__(self, client_id, client_secret):
        self.client_id = client_id
        self.client_secret = client_secret
        self._token = None
        self._expira = 0
        self._trava = threading.Lock()

    def _abrir(self, req):
        try:
            with urllib.request.urlopen(req, timeout=20) as r:
                return json.loads(r.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            espera = e.headers.get("Retry-After") if e.headers else None
            erro = ErroML(f"O Mercado Livre respondeu {e.code}", e.code)
            erro.espera = int(espera) if espera and espera.isdigit() else None
            raise erro from None
        except (urllib.error.URLError, TimeoutError, OSError) as e:
            raise ErroML(f"Sem conexão com o Mercado Livre ({e})") from None
        except ValueError:
            raise ErroML("O Mercado Livre devolveu uma resposta inválida") from None

    def token(self):
        with self._trava:
            if self._token and time.time() < self._expira:
                return self._token
            if not (self.client_id and self.client_secret):
                raise ErroML("Preencha o App ID e a chave secreta em Ajustes")
            corpo = urllib.parse.urlencode({
                "grant_type": "client_credentials",
                "client_id": self.client_id,
                "client_secret": self.client_secret,
            }).encode()
            req = urllib.request.Request(BASE + "/oauth/token", data=corpo, headers={
                "Content-Type": "application/x-www-form-urlencoded",
                "Accept": "application/json"})
            try:
                dados = self._abrir(req)
            except ErroML as e:
                if e.status in (400, 401, 403):
                    raise ErroML("O Mercado Livre recusou o App ID ou a chave secreta", e.status) from None
                raise
            self._token = dados["access_token"]
            self._expira = time.time() + int(dados.get("expires_in", 21600)) - 120
            return self._token

    def get(self, caminho):
        for tentativa in range(3):
            req = urllib.request.Request(BASE + caminho, headers={
                "Authorization": "Bearer " + self.token(), "Accept": "application/json"})
            try:
                return self._abrir(req)
            except ErroML as e:
                # 429 = muitas consultas; 5xx e queda de rede costumam ser passageiros
                if tentativa == 2 or not (e.status in (0, 429) or e.status >= 500):
                    raise
                time.sleep(min(getattr(e, "espera", None) or 2 ** tentativa, 30))

    def categorias(self):
        return self.get("/sites/MLB/categories")

    def subcategorias(self, cat):
        return self.get(f"/categories/{cat}").get("children_categories") or []

    def mais_vendidos(self, cat):
        """Até 20 itens: {id, position, type}."""
        return self.get(f"/highlights/MLB/category/{cat}").get("content") or []

    def produto(self, pid):
        return self.get(f"/products/{pid}")

    def anuncios(self, pid):
        return self.get(f"/products/{pid}/items").get("results") or []

    def anuncio(self, item_id):
        return self.get(f"/items/{item_id}")


def _foto(fotos):
    for f in fotos or []:
        url = f.get("secure_url") or f.get("url")
        if url:
            return url.replace("http://", "https://", 1)
    return ""


def preco_bloqueado(ml, pids):
    """True quando a API nega o preço (403) de todos os produtos da amostra."""
    negados = 0
    for pid in pids:
        try:
            ml.anuncios(pid)
            return False
        except ErroML as e:
            if e.status == 403:
                negados += 1
            elif e.status not in (400, 404):  # 400/404 = produto sem anúncio
                raise
    return negados > 0


def consultar_sem_preco(ml, pid):
    p = ml.produto(pid)
    return {"titulo": p.get("name") or pid, "foto": _foto(p.get("pictures")),
            "url": f"https://www.mercadolivre.com.br/p/{pid}"}


def consultar(ml, pid, tipo, desconto_ok=None):
    """Devolve os dados atuais de um produto ou None se não houver anúncio à venda.

    desconto_ok(por, de): se informado e falso, evita a segunda consulta (nome e foto).
    """
    if tipo == "ITEM":
        a = ml.anuncio(pid)
        if a.get("status") not in (None, "active") or not a.get("price"):
            return None
        por, de = float(a["price"]), float(a.get("original_price") or 0)
        if desconto_ok and not desconto_ok(por, de):
            return {"descartado": True}
        return {"titulo": a.get("title", pid), "por": por, "de": de,
                "frete": bool((a.get("shipping") or {}).get("free_shipping")),
                "foto": _foto(a.get("pictures")), "url": a.get("permalink", "")}

    lista = [a for a in ml.anuncios(pid)
             if a.get("price") and a.get("condition") in (None, "new")
             and a.get("currency_id") in (None, "BRL")]
    if not lista:
        return None
    a = min(lista, key=lambda x: x["price"])
    por, de = float(a["price"]), float(a.get("original_price") or 0)
    if desconto_ok and not desconto_ok(por, de):
        return {"descartado": True}
    p = ml.produto(pid)
    url = f"https://www.mercadolivre.com.br/p/{pid}"
    if a.get("item_id"):  # abre a página já no anúncio do preço encontrado
        url += f"?pdp_filters=item_id:{a['item_id']}"
    return {"titulo": p.get("name", pid), "por": por, "de": de,
            "frete": bool((a.get("shipping") or {}).get("free_shipping")),
            "foto": _foto(p.get("pictures")), "url": url}
