#!/usr/bin/env python3
# HISTÓRICO: script já usado na tradução (dezembro de 2026). Precisa da pasta de trabalho antiga _docs/trabalho
# (fora do git, feita por preparar_traducao.py). O gerador e o conferidor do site não usam este script.
"""Mostra uma amostra de perguntas em inglês com o versículo WEB, para revisão humana.
Uso: python3 scripts/amostra.py [N] [semente]"""
import glob
import json
import os
import random
import sys

from web import RAIZ

TRAB = os.path.join(RAIZ, "_docs", "trabalho")
EN = os.path.join(RAIZ, "dados", "perguntas-en")
n = int(sys.argv[1]) if len(sys.argv) > 1 else 40
random.seed(int(sys.argv[2]) if len(sys.argv) > 2 else 1)
todos, trocas = [], 0
for f in sorted(glob.glob(os.path.join(TRAB, "*.json"))):
    t = json.load(open(f, encoding="utf-8"))["itens"]
    e = json.load(open(os.path.join(EN, os.path.basename(f)), encoding="utf-8"))
    for a, b in zip(t, e):
        todos.append((a, b))
        trocas += a["pt_correta"] != b["correct"]
print(f"letra certa diferente da pt-BR: {trocas}")
for a, b in random.sample(todos, n):
    ops = " | ".join(("*" if "ABC"[i] == b["correct"] else "") + o for i, o in enumerate(b["options"]))
    print(f"\n{b['id']} {b.get('ref', a['web_ref'])}: {b['question']}\n  {ops}\n  V: {a['web_texto'][:300]}\n  L: {b['lesson']}")
