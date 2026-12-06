#!/usr/bin/env python3
# HISTÓRICO: script já usado na tradução (dezembro de 2026). Precisa da pasta de trabalho antiga, fora deste
# repositório: os 66 JSON completos do Quiz Bíblico ARC-1911 (pasta irmã Quiz-Biblia-ARC1911) e grava em _docs/trabalho.
# O gerador e o conferidor do site não usam este script.
"""Monta os arquivos de trabalho da tradução: _docs/trabalho/NN-XXX.json.

Cada item traz a pergunta pt-BR (fonte), a mesma referência na WEB e o versículo WEB copiado do arquivo baixado.
Só ajuda quem traduz; o site é gerado por gerar_site.py.
"""
import glob
import json
import os
import re

from web import RAIZ, POR_CODIGO, ler_web, versiculo

DOCS = os.path.dirname(RAIZ)
JSONS = os.path.join(DOCS, "Quiz-Biblia-ARC1911", "perguntas", "livros")
SAIDA = os.path.join(RAIZ, "_docs", "trabalho")
RE_REF = re.compile(r"^(.+) (\d+:[\d\-]+)$")


def main():
    web = ler_web()
    os.makedirs(SAIDA, exist_ok=True)
    total = 0
    for caminho in sorted(glob.glob(os.path.join(JSONS, "[0-9][0-9]-*.json"))):
        base = os.path.basename(caminho)
        cod = base[3:6]
        n, _, vpl, nome, refnome = POR_CODIGO[cod]
        itens = []
        for q in json.load(open(caminho, encoding="utf-8")):
            m = RE_REF.match(q["versiculo"].replace("–", "-"))
            cv = m.group(2)
            itens.append({
                "id": q["id"],
                "pt_pergunta": q["pergunta"],
                "pt_opcoes": q["opcoes"],
                "pt_correta": q["correta"],
                "pt_versiculo": q["versiculo"],
                "pt_texto": q["texto"],
                "pt_aprendizado": q["aprendizado"],
                "web_ref": f"{refnome} {cv}",
                "web_texto": versiculo(web, vpl, cv),
            })
        total += len(itens)
        with open(os.path.join(SAIDA, base), "w", encoding="utf-8", newline="\n") as fh:
            json.dump({"livro_en": nome, "ref_nome": refnome, "itens": itens}, fh, ensure_ascii=False, indent=1)
            fh.write("\n")
    print("itens", total)


if __name__ == "__main__":
    main()
