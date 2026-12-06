# fontes/ — o que o gerador e o conferidor do site leem

Copiado para dentro do repositório em 06/12/2026, para o projeto não depender de nenhuma pasta de fora.
Os scripts `scripts/gerar_site.py` e `scripts/verificar_site.py` leem só daqui (e de `dados/` e `assets/`).

| Arquivo | O que é | De onde veio |
|---|---|---|
| `web/engwebp_vpl.txt` | Texto bíblico WEB em inglês (domínio público), um versículo por linha: `GEN 1:1 texto`. Os versículos do site são copiados daqui como estão. | Arquivo VPL baixado do eBible.org (pasta antiga `_docs/fonte-web/vpl/`, fora do git). Cópia byte a byte. |
| `pt-br/livros/NN-XXX.json` | Para cada uma das 1.338 perguntas do quiz em português: só o `id` e o `versiculo` (referência ARC-1911). Dá a ordem das perguntas e a referência de cada uma. | Extraído dos 66 JSON do projeto Quiz Bíblico ARC-1911 (`perguntas/livros/`), sem os textos das perguntas. |
| `pt-br/livros.js` | Lista dos 66 livros do site em português, com a pasta de cada livro (para o `hreflang`). | Cópia de `site/quiz-biblico/dados/livros.js` do site Quiz Bíblico. |
| `pt-br/paginas-quiz-biblico.txt` | Lista das páginas HTML do site em português. O conferidor usa para ver se cada link para o quiz-biblico existe. | Lista dos arquivos `.html` de `site/quiz-biblico/` do site Quiz Bíblico. |

Se o quiz em português mudar (perguntas novas, ordem, pastas), copie de novo estes arquivos antes de gerar o site.
