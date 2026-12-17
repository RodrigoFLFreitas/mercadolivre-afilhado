"""Tudo fica em dados/achadinhos.db, nesta máquina."""
import json
import os
import sqlite3
import time
from contextlib import contextmanager

from . import regras

PASTA = os.environ.get("ACHADINHOS_DADOS") or os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "dados")
PADRAO = {"desconto_min": 20, "preco_min": 15, "preco_max": 200, "dias_repetir": 15,
          "categorias": ["MLB1574", "MLB1246", "MLB5726", "MLB263532"],
          "modelo": regras.MODELO_PADRAO}
DIA = 86400


@contextmanager
def conexao():
    os.makedirs(PASTA, exist_ok=True)
    c = sqlite3.connect(os.path.join(PASTA, "achadinhos.db"), timeout=15)
    c.row_factory = sqlite3.Row
    try:
        with c:
            yield c
    finally:
        c.close()


def iniciar():
    with conexao() as c:
        c.executescript("""
        CREATE TABLE IF NOT EXISTS ofertas(
          id TEXT PRIMARY KEY, tipo TEXT, loja TEXT, titulo TEXT, por REAL, de REAL,
          frete INTEGER, foto TEXT, url TEXT, link TEXT DEFAULT '', categoria TEXT DEFAULT '',
          posicao INTEGER DEFAULT 0, nota INTEGER DEFAULT 0,
          situacao TEXT DEFAULT 'nova', texto TEXT DEFAULT '', aviso TEXT DEFAULT '',
          visto_em REAL, mudou_em REAL);
        CREATE TABLE IF NOT EXISTS precos(id TEXT, por REAL, em REAL);
        CREATE INDEX IF NOT EXISTS ix_precos ON precos(id, em);
        CREATE TABLE IF NOT EXISTS ajustes(chave TEXT PRIMARY KEY, valor TEXT);
        """)


def ajustes():
    with conexao() as c:
        salvos = {r["chave"]: json.loads(r["valor"]) for r in c.execute("SELECT * FROM ajustes")}
    return {**PADRAO, **salvos}


def salvar_ajustes(novos):
    with conexao() as c:
        for k in PADRAO:
            if k in novos:
                c.execute("REPLACE INTO ajustes VALUES(?,?)", (k, json.dumps(novos[k])))


def registrar_preco(c, oid, por, agora):
    ult = c.execute("SELECT por, em FROM precos WHERE id=? ORDER BY em DESC LIMIT 1", (oid,)).fetchone()
    if not ult or ult["por"] != por or agora - ult["em"] > DIA:
        c.execute("INSERT INTO precos VALUES(?,?,?)", (oid, por, agora))


def gravar(oid, tipo, d, categoria, posicao, dias_repetir, agora=None):
    """Grava o que a busca achou. Devolve True quando entra uma oferta nova na fila."""
    agora = agora or time.time()
    n = regras.nota(posicao, regras.desconto(d["por"], d["de"]), d["por"], d["frete"])
    with conexao() as c:
        velha = c.execute("SELECT * FROM ofertas WHERE id=?", (oid,)).fetchone()
        registrar_preco(c, oid, d["por"], agora)
        if not velha:
            c.execute("""INSERT INTO ofertas(id,tipo,loja,titulo,por,de,frete,foto,url,categoria,
                         posicao,nota,visto_em,mudou_em) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
                      (oid, tipo, "Mercado Livre", d["titulo"], d["por"], d["de"], d["frete"],
                       d["foto"], d["url"], categoria, posicao, n, agora, agora))
            return True
        if velha["situacao"] in ("descartada", "postada"):
            # só volta se já passou o prazo ou se ficou pelo menos 10% mais barata
            if agora - velha["mudou_em"] < dias_repetir * DIA and d["por"] > velha["por"] * 0.9:
                return False
            c.execute("""UPDATE ofertas SET situacao='nova', link='', texto='', aviso='', titulo=?, por=?,
                         de=?, frete=?, foto=?, url=?, categoria=?, posicao=?, nota=?, visto_em=?,
                         mudou_em=? WHERE id=?""",
                      (d["titulo"], d["por"], d["de"], d["frete"], d["foto"], d["url"], categoria,
                       posicao, n, agora, agora, oid))
            return True
        c.execute("UPDATE ofertas SET posicao=?, categoria=? WHERE id=?", (posicao, categoria, oid))
        atualizar_preco(c, velha, d, posicao, agora)
        return False


def gravar_sem_preco(pid, d, categoria, posicao, dias_repetir, agora=None):
    """Mais vendido cujo preço a API não informa: entra na fila com preço 0, a preencher pelo botão."""
    agora = agora or time.time()
    n = max(0, 42 - 2 * posicao)
    with conexao() as c:
        velha = c.execute("SELECT * FROM ofertas WHERE id=?", (pid,)).fetchone()
        if velha and velha["situacao"] == "nova" and not velha["por"]:
            c.execute("UPDATE ofertas SET categoria=?, posicao=?, nota=?, visto_em=? WHERE id=?",
                      (categoria, posicao, n, agora, pid))
            return False
        if velha and (velha["situacao"] not in ("descartada", "postada")
                      or agora - velha["mudou_em"] < dias_repetir * DIA):
            return False
        c.execute("""REPLACE INTO ofertas(id,tipo,loja,titulo,por,de,frete,foto,url,categoria,posicao,nota,
                     visto_em,mudou_em) VALUES(?,'PRODUCT','Mercado Livre',?,0,0,0,?,?,?,?,?,?,?)""",
                  (pid, d["titulo"], d["foto"], d["url"], categoria, posicao, n, agora, agora))
        return True


def atualizar_preco(c, velha, d, posicao, agora):
    aviso = velha["aviso"]
    if abs(velha["por"] - d["por"]) >= 0.01 and velha["situacao"] != "nova":
        aviso = f"O preço mudou de {regras.reais(velha['por'])} para {regras.reais(d['por'])}."
        if velha["texto"]:
            aviso += " O texto que você editou ainda pode ter o preço antigo."
    n = regras.nota(posicao, regras.desconto(d["por"], d["de"]), d["por"], d["frete"])
    # a url não muda em oferta já aprovada: o link de afiliado foi gerado para ela
    url = d["url"] if velha["situacao"] == "nova" else velha["url"]
    c.execute("UPDATE ofertas SET por=?, de=?, frete=?, url=?, nota=?, aviso=?, visto_em=? WHERE id=?",
              (d["por"], d["de"], d["frete"], url, n, aviso, agora, velha["id"]))


def limpar_vencidas(agora=None):
    agora = agora or time.time()
    with conexao() as c:
        c.execute("DELETE FROM ofertas WHERE situacao='nova' AND tipo<>'MANUAL' AND visto_em<?", (agora - DIA,))


def listar(situacao):
    ordem = "mudou_em DESC" if situacao == "postada" else "nota DESC, mudou_em"
    modelo = ajustes()["modelo"]
    saida = []
    with conexao() as c:
        for r in c.execute(f"SELECT * FROM ofertas WHERE situacao=? ORDER BY {ordem} LIMIT 300", (situacao,)):
            o = dict(r)
            o["desconto"] = regras.desconto(o["por"], o["de"])
            o["editado"] = bool(o["texto"])
            o["texto"] = o["texto"] or regras.montar_texto(modelo, o)
            menor = c.execute("SELECT por, em FROM precos WHERE id=? AND por<? ORDER BY por LIMIT 1",
                              (o["id"], o["por"] - 0.01)).fetchone()
            o["ja_foi"] = dict(menor) if menor else None
            saida.append(o)
    return saida


def contar():
    with conexao() as c:
        return {r[0]: r[1] for r in c.execute("SELECT situacao, COUNT(*) FROM ofertas GROUP BY situacao")}
