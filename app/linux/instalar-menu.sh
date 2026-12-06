#!/bin/bash
# =============================================================================
# install-menu.sh - adds Bible Quiz to the applications menu
# How to use: right-click this file and choose "Run as a Program".
# Or, in the Terminal, inside this folder: ./install-menu.sh
# No password (no sudo). You can run it again as many times as you like.
# Only touches ~/.local/share/bible-quiz-app and the shortcut
# ~/.local/share/applications/bible-quiz.desktop.
# Progress stays in ~/.local/share/bible-quiz (not erased here).
# (Copied from the Quiz Biblico install script; in the repository: app/linux/instalar-menu.sh)
# =============================================================================
set -e

TITULO="Bible Quiz"
LOG="${HOME:-/tmp}/bible-quiz-install.log"
avisar() {
    if [ "$1" = erro ]; then echo "$2" >&2; else echo "$2"; fi
    if [ -t 0 ] || [ -t 1 ]; then return 0; fi
    if [ -n "$DISPLAY$WAYLAND_DISPLAY" ] && command -v zenity >/dev/null 2>&1; then
        if [ "$1" = erro ]; then
            zenity --error --title="$TITULO" --no-wrap --text="$2" >/dev/null 2>&1 && return 0
        else
            zenity --info --title="$TITULO" --no-wrap --text="$2" >/dev/null 2>&1 && return 0
        fi
    fi
    if [ -n "$DISPLAY$WAYLAND_DISPLAY" ] && command -v notify-send >/dev/null 2>&1; then
        notify-send --app-name="$TITULO" "$TITULO" "$2" >/dev/null 2>&1 && return 0
    fi
    { echo "== $(date '+%Y-%m-%d %H:%M:%S') install-menu.sh ($1)"; echo "$2"; echo; } >> "$LOG" 2>/dev/null || true
}
trap 'avisar erro "Error: the installation did not finish. Open the Terminal in this folder and run ./install-menu.sh to see why."' ERR

cd "$(dirname "$(readlink -f "$0")")"
ORIGEM="$(pwd)"
if [ -z "$HOME" ] || [ ! -d "$HOME" ]; then
    trap - ERR; avisar erro "Error: home folder (HOME) not found."; exit 1
fi
if [ ! -f "$ORIGEM/bible-quiz" ] || [ ! -f "$ORIGEM/ui/index.html" ]; then
    trap - ERR; avisar erro "Error: run this file from inside the BibleQuiz folder (the one from the download)."; exit 1
fi

DESTINO="$HOME/.local/share/bible-quiz-app"
MENU="$HOME/.local/share/applications"
ATALHO="$MENU/bible-quiz.desktop"

mkdir -p "$DESTINO"
if [ "$ORIGEM" != "$(readlink -f "$DESTINO")" ]; then
    rm -rf "$DESTINO/ui"
    cp -f "$ORIGEM/bible-quiz" "$ORIGEM/bible-quiz.png" "$DESTINO/"
    cp -r "$ORIGEM/ui" "$DESTINO/"
    for f in README.txt install-menu.sh uninstall.sh; do
        if [ -f "$ORIGEM/$f" ]; then cp -f "$ORIGEM/$f" "$DESTINO/"; fi
    done
fi
find "$DESTINO" -type d -exec chmod 755 {} +
find "$DESTINO" -type f -exec chmod 644 {} +
chmod 755 "$DESTINO/bible-quiz"
for f in install-menu.sh uninstall.sh; do
    if [ -f "$DESTINO/$f" ]; then chmod 755 "$DESTINO/$f"; fi
done

# StartupWMClass equal to the GtkApplication id in src/app_linux.c
mkdir -p "$MENU"
cat > "$ATALHO" <<EOF
[Desktop Entry]
Type=Application
Version=1.5
Name=Bible Quiz
GenericName=Bible quiz
Comment=Bible Quiz: 1,338 questions from the 66 books, without internet
Exec="$DESTINO/bible-quiz"
Path=$DESTINO
Icon=$DESTINO/bible-quiz.png
Terminal=false
Categories=Education;Game;
Keywords=Bible;Quiz;
StartupNotify=true
StartupWMClass=br.app.biblialivre.biblequiz
EOF
chmod 644 "$ATALHO"

FALTA=""
if command -v ldd >/dev/null 2>&1 && ldd "$DESTINO/bible-quiz" 2>/dev/null | grep -q "not found"; then
    FALTA="

A part is missing on this system. Open the Terminal and run (only once; it asks for the computer password):
  sudo apt install -y libwebkit2gtk-4.1-0"
fi

trap - ERR
avisar info "Done! Look for \"Bible Quiz\" in the applications menu.
Installed in: $DESTINO
To remove: run $DESTINO/uninstall.sh$FALTA"
if [ -t 0 ] && [ -z "$BIBLEQUIZ_SEM_PAUSA" ]; then
    read -r -p "Press ENTER to close..." _ || true
fi
