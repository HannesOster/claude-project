# Beispielkonfiguration für claude-project.
# Kopieren nach ~/.config/claude-project/config.zsh und anpassen.
# Ohne diese Datei rät das Script die üblichen Orte (~/Projects, ~/Sites,
# ~/Code, ~/dev, ~/src, ~/repos) — für die meisten reicht das schon.

# ─── Wo liegen deine Projekte? ────────────────────────────────────
# Reihenfolge = Suchreihenfolge.
CLAUDE_PROJECT_ROOTS=(
  "$HOME/Sites"
  "$HOME/Projects"
)

# ─── Wie tief wird gesucht? ───────────────────────────────────────
# 2 (Vorgabe) findet auch Projekte in einem Sammelordner, also
# ~/Projects/kunde/projekt. 1 sucht nur direkt unter den Wurzeln.
CLAUDE_PROJECT_DEPTH=2

# ─── OPTIONAL: zweiter Bereich ────────────────────────────────────
# Trennt zum Beispiel Privates von Dienstlichem. Stehst du unterhalb von
# SCOPE_PATH, schlägt Tab nur noch die SCOPE_ROOTS vor — und umgekehrt.
# Tippst du trotzdem einen Namen aus dem anderen Bereich, wird er gefunden;
# nur vorgeschlagen wird er dort nicht.
#
# Beide Zeilen auskommentiert lassen = Funktion aus, überall dieselbe Liste.
#
# CLAUDE_PROJECT_SCOPE_PATH="$HOME/Privat"
# CLAUDE_PROJECT_SCOPE_ROOTS=(
#   "$HOME/Privat/Projects"
# )
