# ══════════════════════════════════════════════════════════════════
#  claude-project — `claude <projektname>` startet Claude Code direkt
#  im passenden Projektordner, mit Tab-Vervollständigung.
#
#  Siehe README.md. Konfiguriert wird über ~/.config/claude-project/config.zsh
#  oder indem die Variablen vor dem `source` gesetzt werden.
# ══════════════════════════════════════════════════════════════════

# ─── Konfiguration ────────────────────────────────────────────────
# Nutzerkonfiguration zuerst laden, damit sie die Vorgaben überschreibt.
[[ -f ${XDG_CONFIG_HOME:-$HOME/.config}/claude-project/config.zsh ]] &&
  source ${XDG_CONFIG_HOME:-$HOME/.config}/claude-project/config.zsh

# Wo liegen die Projekte? Ohne eigene Angabe werden die üblichen Orte geraten.
if (( ! ${#CLAUDE_PROJECT_ROOTS} )); then
  typeset -ga CLAUDE_PROJECT_ROOTS=()
  for _d in "$HOME/Projects" "$HOME/Sites" "$HOME/Code" "$HOME/code" \
            "$HOME/dev" "$HOME/src" "$HOME/repos"; do
    [[ -d $_d ]] && CLAUDE_PROJECT_ROOTS+=("$_d")
  done
  unset _d
fi

# OPTIONAL: zweiter Bereich, der nur unterhalb eines bestimmten Pfads gilt.
# Beispiel — private Projekte von dienstlichen trennen:
#   CLAUDE_PROJECT_SCOPE_PATH="$HOME/Privat"
#   CLAUDE_PROJECT_SCOPE_ROOTS=("$HOME/Privat/Projects")
# Steht unterhalb von SCOPE_PATH, schlägt Tab nur noch SCOPE_ROOTS vor.
# Leer lassen = Funktion aus, dann gelten überall dieselben Wurzeln.
: ${CLAUDE_PROJECT_SCOPE_PATH:=""}
(( ${#CLAUDE_PROJECT_SCOPE_ROOTS} )) || typeset -ga CLAUDE_PROJECT_SCOPE_ROOTS=()

# Wie tief unter einer Wurzel wird gesucht? 2 findet auch Projekte, die in
# einem Sammelordner liegen (kunde/projekt). 1 schaltet das ab.
: ${CLAUDE_PROJECT_DEPTH:=2}

# ─── Bereich bestimmen ────────────────────────────────────────────
_claude_scope() {
  [[ -n $CLAUDE_PROJECT_SCOPE_PATH && $PWD/ == $CLAUDE_PROJECT_SCOPE_PATH/* ]] &&
    print scope || print haupt
}

_claude_roots() {
  if [[ $(_claude_scope) == scope ]]; then
    print -l -- $CLAUDE_PROJECT_SCOPE_ROOTS
  else
    print -l -- $CLAUDE_PROJECT_ROOTS
  fi
}

# Wurzeln des jeweils anderen Bereichs — Rückfallebene beim Auflösen.
_claude_roots_other() {
  [[ -n $CLAUDE_PROJECT_SCOPE_PATH ]] || return
  if [[ $(_claude_scope) == scope ]]; then
    print -l -- $CLAUDE_PROJECT_ROOTS
  else
    print -l -- $CLAUDE_PROJECT_SCOPE_ROOTS
  fi
}

# ─── Projekte finden ──────────────────────────────────────────────
# Sieht ein Verzeichnis nach einem Projekt aus — oder nach einem Sammelordner,
# in dem die eigentlichen Projekte erst eine Ebene tiefer liegen?
#
# Bewusst NICHT auf .claude prüfen: ein Sammelordner kann projektübergreifende
# Claude-Einstellungen tragen und würde sonst als Projekt gelten — dann fände
# man nichts mehr darunter.
_claude_ist_projekt() {
  local d=$1
  [[ -d $d/.git      || -f $d/package.json || -f $d/CLAUDE.md     ||
     -f $d/go.mod    || -f $d/Cargo.toml   || -f $d/composer.json ||
     -f $d/pyproject.toml || -f $d/Gemfile || -f $d/pom.xml       ||
     -f $d/index.php || -f $d/index.html ]]
}

# Gibt "name<TAB>pfad" für jedes gefundene Projekt aus.
_claude_projects() {
  local root d sub
  for root in "$@"; do
    [[ -d $root ]] || continue
    for d in $root/*(N/); do
      print -r -- "${d:t}"$'\t'"$d"
      (( CLAUDE_PROJECT_DEPTH >= 2 )) || continue
      # Ordner MIT Merkmal sind selbst das Projekt — nicht hineingehen,
      # sonst tauchen bei Monorepos alle Unterpakete in der Liste auf.
      _claude_ist_projekt "$d" && continue
      for sub in $d/*(N/); do
        print -r -- "${sub:t}"$'\t'"$sub"
      done
    done
  done
}

# Bei mehreren Treffern auswählen lassen — mit fzf, sonst nummeriert.
_claude_pick() {
  local -a paths=("$@")
  if command -v fzf >/dev/null; then
    printf '%s\n' "${paths[@]}" |
      fzf --height 40% --layout=reverse --border --prompt='Projekt: ' --select-1
  else
    local i
    for i in {1..$#paths}; do
      print -u2 -r -- "  $i) ${paths[$i]/#$HOME/~}"
    done
    local n
    print -n -u2 "Nummer: "
    read -r n
    [[ $n == <-> ]] && (( n >= 1 && n <= $#paths )) && print -r -- "${paths[$n]}"
  fi
}

_claude_find_in() {
  local q=${1:l}; shift
  (( $# )) || return 1
  local name path
  local -a exact substr
  while IFS=$'\t' read -r name path; do
    case ${name:l} in
      $q)   exact+=("$path") ;;
      *$q*) substr+=("$path") ;;
    esac
  done < <(_claude_projects "$@")

  # Exakte Treffer schlagen Teiltreffer — sonst zöge `claude shop` bei
  # vorhandenem `shop` auch noch `shop-alt` mit in die Auswahl.
  local -a hits
  if (( $#exact )); then hits=("${exact[@]}"); else hits=("${substr[@]}"); fi

  case $#hits in
    0) return 1 ;;
    1) print -r -- "${hits[1]}" ;;
    *) _claude_pick "${hits[@]}" ;;
  esac
}

# Erst im aktiven Bereich suchen, dann im anderen. Ohne den Rückfall wäre ein
# Projektname aus dem anderen Bereich eine Sackgasse.
_claude_resolve() {
  _claude_find_in "$1" $(_claude_roots) && return 0
  _claude_find_in "$1" $(_claude_roots_other)
}

# ─── Der Befehl ───────────────────────────────────────────────────
claude() {
  local bin
  bin=$(whence -p claude) || { print -u2 "claude: Binary nicht im PATH"; return 127; }

  # Ohne Argumente, bei einem Flag oder einem existierenden Pfad nichts
  # interpretieren, sondern unverändert durchreichen.
  if (( $# == 0 )) || [[ $1 == -* || -e $1 ]]; then
    "$bin" "$@"
    return
  fi

  local target
  target=$(_claude_resolve "$1")

  # Kein Projekt dieses Namens — dann war das erste Argument ein Prompt.
  if [[ -z $target ]]; then
    "$bin" "$@"
    return
  fi

  shift
  cd "$target" || return
  print -u2 -r -- "→ ${target/#$HOME/~}"
  "$bin" "$@"
}

# ─── Tab-Vervollständigung ────────────────────────────────────────
_claude_complete() {
  if (( CURRENT == 2 )); then
    local -a namen
    namen=(${(f)"$(_claude_projects $(_claude_roots) | cut -f1 | sort -u)"})
    _describe -t projects 'Projekt' namen
    _files -/
  else
    _default
  fi
}
compdef _claude_complete claude
