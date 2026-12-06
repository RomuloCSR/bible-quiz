#!/bin/bash
# empacotar.sh - gera releases-1.0/BibleQuiz-Linux.tar.gz (pasta BibleQuiz com o programa
# bible-quiz, ui/, icone, install-menu.sh, uninstall.sh e README.txt).
# A pasta ui/ e copiada de app/ui a cada vez (nao duplique a mao).
# Uso (WSL):  bash app/linux/empacotar.sh [nome.tar.gz]
set -e
cd "$(dirname "$0")"
NOME="${1:-BibleQuiz-Linux.tar.gz}"
SAIDA="$(cd ../.. && pwd)/releases-1.0"
mkdir -p "$SAIDA"

# Compila numa pasta do Linux (no disco do Windows as permissoes nao funcionam)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -r src compilar.sh "$TMP/"
sed -i 's/\r$//' "$TMP/compilar.sh"
bash "$TMP/compilar.sh"

P="$TMP/pacote/BibleQuiz"
mkdir -p "$P"
cp "$TMP/build/bible-quiz" "$P/"
cp -r ../ui "$P/"
cp bible-quiz.png "$P/"
cp instalar-menu.sh "$P/install-menu.sh"
cp desinstalar.sh "$P/uninstall.sh"
sed -i 's/\r$//' "$P/install-menu.sh" "$P/uninstall.sh"

cat > "$P/README.txt" <<'EOF'
Bible Quiz - Wisdom and Knowledge - App for Linux 1.0

TO OPEN
Double-click "bible-quiz" (if it asks, choose "Run").
Or, in the Terminal, inside this folder:  ./bible-quiz
No internet needed.

TO ADD IT TO THE APPLICATIONS MENU (no password)
Right-click "install-menu.sh" and choose "Run as a Program".
Or, in the Terminal, inside this folder:  ./install-menu.sh
Then look for "Bible Quiz" in the menu.

TO REMOVE IT FROM THE MENU AND THE COMPUTER
In the Terminal:  ~/.local/share/bible-quiz-app/uninstall.sh

IF IT DOES NOT OPEN
Install the missing part (only once):
  sudo apt install -y libwebkit2gtk-4.1-0
If it says the file is not executable, in the Terminal, inside this folder:
  chmod +x bible-quiz install-menu.sh uninstall.sh

NEEDS
Ubuntu 24.04 or newer, or another similar Linux.

Bible text: WEB (public domain, ebible.org)
Open project: https://github.com/RomuloCSR/bible-quiz
Site: https://www.biblialivre.app.br/bible-quiz/
Free, no ads and no data collected.
Found an error? Please report it only on GitHub, in the Issues tab.
Voluntary donations to the ministry via PayPal: rocosari@gmail.com
EOF

find "$P" -type d -exec chmod 0755 {} +
find "$P" -type f -exec chmod 0644 {} +
chmod 0755 "$P/bible-quiz" "$P/install-menu.sh" "$P/uninstall.sh"

rm -f "$SAIDA/$NOME"
tar --sort=name --owner=0 --group=0 --numeric-owner -czf "$SAIDA/$NOME" -C "$TMP/pacote" BibleQuiz
ls -l "$SAIDA/$NOME"
sha256sum "$SAIDA/$NOME"
