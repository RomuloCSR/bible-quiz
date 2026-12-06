# Bible Quiz — apps 1.0 (Android, Windows, Linux)

Gêmeo em inglês dos apps do Quiz Bíblico. Uma tela só (`app/ui`, HTML + CSS + JS) aberta pelos 3 apps:
Android (WebView), Windows (WebView2) e Linux (GTK + WebKitGTK). Sem internet, sem anúncios, sem rastreamento.
Tudo o que aparece na tela está em inglês (en-US), com os textos do site Bible Quiz.

## O que tem na tela

- Topo: "Bible Quiz", linha amarela "Bible text: WEB · Public domain", "Wisdom and Knowledge".
- Home: All (1,338), Old Testament (884), New Testament (454), By book, e "Recommend the app".
- Pergunta com 3 respostas (A, B, C, embaralhadas), dica que mostra o versículo, verde/vermelho, versículo + lição, Next.
- Placar, placar final, próximo desafio, sorteio sem repetir guardado no aparelho.
- 4 cores e modo claro/escuro. About (botão i): WEB (ebible.org), feito com ajuda de IA e revisado,
  github.com/RomuloCSR/bible-quiz, erros só pelo GitHub Issues, versão 1.0, site e doação via PayPal. Sem PIX.

## Arquivos

| Arquivo | Para quê |
|---|---|
| `app/ui/` | a tela (`index.html`, `css/estilo.css`, `js/tema.js`, `js/sorteio.js`, `js/quiz.js`, `imagens/icone.png`) |
| `app/ui/dados/perguntas.js` | as 1.338 perguntas (gerado, não editar à mão) |
| `app/ferramentas/gerar_dados.py` / `conferir_dados.py` | gera e confere o `perguntas.js` com os 66 JSON de `dados/perguntas-en` (e os versículos do site) |
| `app/ferramentas/gerar-icones.ps1` | ícones do Android, `.ico` do Windows e `.png` do Linux, a partir do ícone do site |
| `app/ferramentas/teste-sorteio.html` | teste do sorteio e do fluxo da tela |
| `app/ferramentas/testes.ps1` | teste do sorteio, capturas Edge, app Windows de verdade, palavras proibidas |
| `app/android/` | projeto Android; `montar-apk.sh` monta e confere o APK |
| `app/windows/` | `compilar.ps1`, `empacotar.ps1`, `capturar-janela.ps1`, `testar-indicar.ps1` |
| `app/linux/` | `compilar.sh`, `empacotar.sh`, `instalar-menu.sh` (no pacote: `install-menu.sh`), `desinstalar.sh` (`uninstall.sh`), `testar-wslg.sh` |

## Como refazer tudo (PowerShell)

```
wsl --cd /mnt/c/Users/Shalom/Documents/bible-quiz-apps -e sh -c "python3 -B app/ferramentas/gerar_dados.py && python3 -B app/ferramentas/conferir_dados.py"
wsl -e bash /mnt/c/Users/Shalom/Documents/bible-quiz-apps/app/android/montar-apk.sh
powershell -ExecutionPolicy Bypass -File C:\Users\Shalom\Documents\bible-quiz-apps\app\windows\compilar.ps1
powershell -ExecutionPolicy Bypass -File C:\Users\Shalom\Documents\bible-quiz-apps\app\windows\empacotar.ps1
wsl -e bash /mnt/c/Users/Shalom/Documents/bible-quiz-apps/app/linux/empacotar.sh
wsl -e bash /mnt/c/Users/Shalom/Documents/bible-quiz-apps/app/linux/testar-wslg.sh
powershell -ExecutionPolicy Bypass -File C:\Users\Shalom\Documents\bible-quiz-apps\app\ferramentas\testes.ps1
```

O conferir tem que dizer `RESULTADO: OK, iguais`. Os arquivos prontos ficam em `releases-1.0\` (fora do git):
`BibleQuiz.apk`, `BibleQuiz-Windows.zip`, `BibleQuiz-Linux.tar.gz`. As capturas ficam em `_capturas\` (fora do git).

## Detalhes técnicos

- Android: ID `br.app.biblialivre.biblequiz` (instala junto com Quiz Bíblico, ARC-1911 e Bíblia Traduzida), versão 1.0 (code 1),
  Android 7 ou mais novo, sem nenhuma permissão. Assinado do mesmo jeito do Quiz e da Bíblia Traduzida (chave debug do SDK).
- Windows: `BibleQuiz.exe` + `WebView2Loader.dll` + `ui\`. Dados em `%LOCALAPPDATA%\BibleQuiz`.
- Linux: `bible-quiz` (GTK 3 + WebKitGTK 4.1). Dados em `~/.local/share/bible-quiz`.
- Link do "Recommend the app": https://github.com/RomuloCSR/bible-quiz/releases/latest (constante `LINK_DOWNLOAD` em `app/ui/js/quiz.js`).
