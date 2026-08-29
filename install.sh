#!/usr/bin/env bash
# Hängt claude-project in die ~/.zshrc ein.
#   git clone https://github.com/HannesOster/claude-project.git ~/claude-project
#   ~/claude-project/install.sh
set -euo pipefail

D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSHRC="$HOME/.zshrc"
MARKE="# claude-project"

if grep -q "$MARKE" "$ZSHRC" 2>/dev/null; then
  echo "Ist schon in $ZSHRC eingetragen — nichts zu tun."
else
  {
    echo ""
    echo "$MARKE — \`claude <projektname>\` startet im Projektordner"
    # compinit muss vorher gelaufen sein, sonst kennt zsh compdef nicht.
    echo "[[ -o zle ]] && ! typeset -f compdef >/dev/null && autoload -Uz compinit && compinit -C"
    echo "source \"$D/claude-project.zsh\""
  } >> "$ZSHRC"
  echo "In $ZSHRC eingetragen."
fi

CFG="${XDG_CONFIG_HOME:-$HOME/.config}/claude-project"
if [ ! -f "$CFG/config.zsh" ]; then
  mkdir -p "$CFG"
  cp "$D/config.example.zsh" "$CFG/config.zsh"
  echo "Beispielkonfiguration nach $CFG/config.zsh gelegt (alles auskommentiert)."
fi

echo
echo "Fertig. Neues Terminal öffnen oder: exec zsh"
echo "Dann: claude <tab>"
