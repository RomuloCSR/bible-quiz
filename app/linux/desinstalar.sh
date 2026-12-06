#!/bin/bash
# =============================================================================
# uninstall.sh - removes Bible Quiz from the menu and the computer
# How to use: right-click and choose "Run as a Program".
# Or, in the Terminal:  ~/.local/share/bible-quiz-app/uninstall.sh
# No password (no sudo). Does not touch the folder you downloaded.
# Erases ~/.local/share/bible-quiz-app, the shortcut
# ~/.local/share/applications/bible-quiz.desktop, the saved progress
# ~/.local/share/bible-quiz (and the cache ~/.cache/bible-quiz).
# (Copied from the Quiz Biblico uninstall script; in the repository: app/linux/desinstalar.sh)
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
    { echo "== $(date '+%Y-%m-%d %H:%M:%S') uninstall.sh ($1)"; echo "$2"; echo; } >> "$LOG" 2>/dev/null || true
}
trap 'avisar erro "Error: the removal did not finish. In the Terminal, run ~/.local/share/bible-quiz-app/uninstall.sh to see why."' ERR

if [ -z "$HOME" ] || [ ! -d "$HOME" ]; then
    trap - ERR; avisar erro "Error: home folder (HOME) not found."; exit 1
fi
DESTINO="$HOME/.local/share/bible-quiz-app"
DADOS="$HOME/.local/share/bible-quiz"
CACHE="$HOME/.cache/bible-quiz"
ATALHO="$HOME/.local/share/applications/bible-quiz.desktop"

rm -f "$ATALHO"
for p in "$DESTINO" "$DADOS" "$CACHE"; do
    case "$p" in
        */.local/share/bible-quiz-app|*/.local/share/bible-quiz|*/.cache/bible-quiz) rm -rf "$p" ;;
        *) trap - ERR; avisar erro "Error: unexpected folder, nothing was erased."; exit 1 ;;
    esac
done

trap - ERR
avisar info "Done! Bible Quiz was removed from the menu and the computer.
The folder you downloaded (BibleQuiz) was not erased."
if [ -t 0 ] && [ -z "$BIBLEQUIZ_SEM_PAUSA" ]; then
    read -r -p "Press ENTER to close..." _ || true
fi
