"""Regras do negócio: desconto, nota de venda fácil e texto do post."""
import re

MODELO_PADRAO = """🔥 *{titulo}*

💰 {preco}
🚚 {frete}

🛒 {link}

_Preço pode mudar a qualquer momento. Link de afiliado._"""


def reais(v):
    return "R$ " + f"{v:,.2f}".replace(",", "#").replace(".", ",").replace("#", ".")


def desconto(por, de):
    return int((de - por) / de * 100) if de and de > por > 0 else 0


def nota(posicao, desc, por, frete):
    """0 a 100. Pesa o que faz vender em grupo: procura, desconto, preço de impulso e frete."""
    procura = max(0, 42 - 2 * posicao) if posicao else 0          # 1º = 40, 20º = 2
    vantagem = min(desc, 50) * 0.6                                # 50% ou mais = 30
    impulso = next((p for teto, p in ((50, 20), (100, 16), (200, 10), (400, 4)) if por <= teto), 0)
    return round(procura + vantagem + impulso + (10 if frete else 0))


def montar_texto(modelo, o):
    d = desconto(o["por"], o["de"])
    preco = (f"De ~{reais(o['de'])}~ por *{reais(o['por'])}* ({d}% OFF)"
             if d else f"Por *{reais(o['por'])}*")
    valores = {"titulo": re.sub(r"[*_~`\n]", " ", o["titulo"]).strip(), "preco": preco,
               "frete": "Frete grátis" if o["frete"] else "", "link": o.get("link") or ""}
    linhas = []
    for linha in modelo.splitlines():
        campos = re.findall(r"\{(titulo|preco|frete|link)\}", linha)
        if any(not valores[c] for c in campos):
            continue  # some a linha inteira quando não há o que mostrar
        linhas.append(re.sub(r"\{(titulo|preco|frete|link)\}", lambda m: valores[m.group(1)], linha))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(linhas)).strip()


def link_afiliado_valido(link, loja):
    m = re.match(r"^https://([a-z0-9.-]+)(/\S+)$", link, re.I)
    if not m:
        return False
    host, caminho = m.group(1).lower(), m.group(2)
    if loja == "Mercado Livre":
        # o link comum do produto não rende comissão; só aceita o que sai do gerador
        return host == "meli.la" or (host in ("mercadolivre.com", "www.mercadolivre.com",
                                              "mercadolivre.com.br", "www.mercadolivre.com.br")
                                     and (caminho.startswith("/sec/") or "matt_tool=" in caminho))
    if loja == "Shopee":
        return host in ("s.shopee.com.br", "shope.ee")
    return True
