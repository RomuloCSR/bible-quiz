#!/usr/bin/env python3
# HISTÓRICO: script já usado na tradução (dezembro de 2026). Precisa da pasta de trabalho antiga _docs/trabalho
# (fora do git, feita por preparar_traducao.py). O gerador e o conferidor do site não usam este script.
"""Confere os arquivos dados/perguntas-en/NN-XXX.json contra _docs/trabalho/NN-XXX.json.

Uso: python3 scripts/checar_traducao.py [NN-XXX ...]   (sem argumento: todos)
Erros param o site. Avisos (resposta certa sem palavra em comum com o versículo WEB) pedem revisão.
"""
import glob
import json
import os
import re
import sys

from web import RAIZ, POR_CODIGO, ler_web, versiculo

TRAB = os.path.join(RAIZ, "_docs", "trabalho")
EN = os.path.join(RAIZ, "dados", "perguntas-en")
PROIBIDO = re.compile(r"child|kid\b|kids\b|world english|PIX\b", re.I)
PALAVRA = re.compile(r"[A-Za-z']+")
VAZIAS = set("""the and that this with from have has had was were will would shall should their there them they then than
what when where which who whom whose why how into unto upon your yours about also been being does done for not but are his her
him she you all any can may one two our out over said says say very just only some such each more most other these those its
it's don't doesn't didn't let""".split())


def palavras(t):
    return {w.lower().strip("'") for w in PALAVRA.findall(t) if len(w.strip("'")) >= 3} - VAZIAS


def raiz(w):
    for suf in ("ings", "ing", "ies", "ied", "es", "ed", "s"):
        if w.endswith(suf) and len(w) - len(suf) >= 3:
            return w[: -len(suf)]
    return w


def checar(base, web, erros, avisos):
    trab = json.load(open(os.path.join(TRAB, base), encoding="utf-8"))
    caminho = os.path.join(EN, base)
    if not os.path.exists(caminho):
        erros.append(f"{base}: falta o arquivo")
        return 0
    en = json.load(open(caminho, encoding="utf-8"))
    vpl = POR_CODIGO[base[3:6]][2]
    refnome = trab["ref_nome"]
    ids = [i["id"] for i in trab["itens"]]
    if [q.get("id") for q in en] != ids:
        erros.append(f"{base}: ids diferentes da fonte (ordem e quantidade devem ser iguais)")
        return 0
    for q, t in zip(en, trab["itens"]):
        qid = q["id"]
        extra = set(q) - {"id", "question", "options", "correct", "lesson", "ref", "note"}
        if extra:
            erros.append(f"{qid}: campos a mais {sorted(extra)}")
        for c in ("question", "options", "correct", "lesson"):
            if c not in q:
                erros.append(f"{qid}: falta {c}")
        if not isinstance(q.get("options"), list) or len(q["options"]) != 3 or len(set(q["options"])) != 3:
            erros.append(f"{qid}: precisa de 3 opções diferentes")
            continue
        if q.get("correct") not in ("A", "B", "C"):
            erros.append(f"{qid}: correct deve ser A, B ou C")
            continue
        ref = q.get("ref", t["web_ref"])
        if not ref.startswith(refnome + " "):
            erros.append(f"{qid}: ref deve começar com {refnome!r}")
            continue
        texto = versiculo(web, vpl, ref[len(refnome) + 1:])
        if texto is None:
            erros.append(f"{qid}: ref {ref!r} não existe na WEB")
            continue
        tudo = " ".join([q["question"], *q["options"], q["lesson"]])
        if PROIBIDO.search(tudo):
            erros.append(f"{qid}: palavra proibida: {PROIBIDO.search(tudo).group(0)!r}")
        if re.search(r"[^\x00-\x7f\u2019\u2018\u201c\u201d\u2014\u2013]", tudo):
            erros.append(f"{qid}: caractere fora do inglês: {tudo!r}")
        certa = q["options"]["ABC".index(q["correct"])]
        pv = {raiz(w) for w in palavras(texto)}
        if not ({raiz(w) for w in palavras(certa)} & pv):
            avisos.append(f"{qid}: resposta certa sem palavra do versículo: {certa!r} | {ref}")
    return len(en)


def main():
    web = ler_web()
    nomes = [a + ".json" for a in sys.argv[1:]] or sorted(os.path.basename(f) for f in glob.glob(os.path.join(TRAB, "*.json")))
    erros, avisos, n = [], [], 0
    for base in nomes:
        n += checar(base, web, erros, avisos)
    for a in avisos:
        print("AVISO", a)
    for e in erros:
        print("ERRO", e)
    print(f"perguntas={n} erros={len(erros)} avisos={len(avisos)}")
    sys.exit(1 if erros else 0)


if __name__ == "__main__":
    main()
