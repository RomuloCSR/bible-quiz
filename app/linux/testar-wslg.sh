#!/bin/bash
# Teste no WSLg: extrai o pacote, abre o bible-quiz, salva o print de cada tela e fecha sozinho.
# Tambem testa o install-menu.sh e o uninstall.sh numa pasta pessoal de teste.
# Uso (PowerShell): wsl -e bash /mnt/c/Users/Shalom/Documents/bible-quiz-apps/app/linux/testar-wslg.sh
set -e
RAIZ="$(cd "$(dirname "RAIZ=/mnt/c/Users/Shalom/Documents/bible-quiz-apps")/../.." && pwd)"  # raiz deste projeto, onde quer que esteja
CAP="$RAIZ/_capturas"
T="$HOME/kc-biblequiz-linux-teste"
rm -rf "$T"; mkdir -p "$T" "$CAP"
tar -xzf "$RAIZ/releases-1.0/BibleQuiz-Linux.tar.gz" -C "$T"
cd "$T/BibleQuiz"
ls -l
export DISPLAY="${DISPLAY:-:0}" WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/mnt/wslg/runtime-dir}"
echo "== ldd (faltando):"; ldd ./bible-quiz | grep "not found" || echo "nada faltando"
tela() { BIBLEQUIZ_CAPTURA="$CAP/linux-$1.png" timeout 40 ./bible-quiz "$2" 2>/dev/null || echo "FALHOU $1"; }
tela 01-inicio         '?tema=claro#inicio'
tela 02-por-livro      '?tema=claro#livros'
tela 03-pergunta       '?tema=claro&q=MAT-002#quiz/livro-40'
tela 04-dica-aberta    '?tema=claro&q=MAT-002&dica=1#quiz/livro-40'
tela 05-certa          '?tema=claro&q=MAT-002&resp=certa#quiz/livro-40'
tela 06-errada         '?tema=claro&q=GEN-001&resp=errada#quiz/geral'
tela 07-placar-final   '?tema=claro&fim=24#quiz/livro-40'
tela 08-escuro         '?tema=escuro&q=REV-001#quiz/nt'
tela 09-cor-verde      '?tema=claro&cor=verde#inicio'
tela 10-sobre          '?tema=claro&sobre=1#inicio'
echo "== sem parametro (guarda no ~/.local/share/bible-quiz):"
tela 11-abrir-normal ''
find "$HOME/.local/share/bible-quiz" -type f | head -5
echo "== install-menu.sh / uninstall.sh numa HOME de teste"
H="$T/home"; mkdir -p "$H"
HOME="$H" BIBLEQUIZ_SEM_PAUSA=1 ./install-menu.sh </dev/null >/dev/null
test -x "$H/.local/share/bible-quiz-app/bible-quiz" && grep -q '^Name=Bible Quiz$' "$H/.local/share/applications/bible-quiz.desktop" && echo "INSTALAR_OK"
HOME="$H" BIBLEQUIZ_SEM_PAUSA=1 "$H/.local/share/bible-quiz-app/uninstall.sh" </dev/null >/dev/null
test ! -e "$H/.local/share/bible-quiz-app" && test ! -e "$H/.local/share/applications/bible-quiz.desktop" && echo "DESINSTALAR_OK"
