"""Lê o texto bíblico WEB baixado (_docs/fonte-web/vpl/engwebp_vpl.txt) e monta o versículo de uma referência.

O texto é copiado como está no arquivo: para um intervalo (ex. 13:8-9) os versículos são unidos com um espaço.
"""
import os
import re

from livros_en import LIVROS

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
VPL = os.path.join(RAIZ, "_docs", "fonte-web", "vpl", "engwebp_vpl.txt")
RE_LINHA = re.compile(r"^(\S+) (\d+):(\d+) (.*)$")
RE_REF = re.compile(r"^(\d+):(\d+)(?:-(\d+))?$")


def ler_web():
    """{(código VPL, cap, vers): texto}"""
    web = {}
    with open(VPL, encoding="utf-8") as fh:
        for ln in fh:
            ln = ln.rstrip("\r\n")
            if not ln:
                continue
            m = RE_LINHA.match(ln)
            if not m:
                raise SystemExit("linha VPL inesperada: " + ln[:60])
            web[(m.group(1), int(m.group(2)), int(m.group(3)))] = m.group(4)
    return web


def versiculo(web, vpl, capvers):
    """capvers = '13:8' ou '13:8-9'. Devolve o texto WEB ou None se faltar algum versículo."""
    m = RE_REF.match(capvers)
    if not m:
        return None
    cap, ini = int(m.group(1)), int(m.group(2))
    fim = int(m.group(3) or ini)
    partes = []
    for v in range(ini, fim + 1):
        t = web.get((vpl, cap, v))
        if t is None:
            return None
        partes.append(t)
    return " ".join(partes)


def texto_site(web, vpl, capvers):
    """Texto mostrado no site. Um versículo: o texto WEB como está.
    Intervalo (13:8-9): "8 <texto WEB do 8> 9 <texto WEB do 9>", igual ao formato do quiz-biblico."""
    m = RE_REF.match(capvers)
    if not m:
        return None
    cap, ini = int(m.group(1)), int(m.group(2))
    fim = int(m.group(3) or ini)
    if fim == ini:
        return web.get((vpl, cap, ini))
    partes = []
    for v in range(ini, fim + 1):
        t = web.get((vpl, cap, v))
        if t is None:
            return None
        partes.append(f"{v} {t}")
    return " ".join(partes)


POR_CODIGO = {c: (n, c, vpl, nome, ref) for n, c, vpl, nome, ref in LIVROS}
