# claude-project

`claude <projektname>` startet Claude Code direkt im passenden Projektordner —
mit Tab-Vervollständigung über alle Projekte.

```bash
claude kundenprojekt     # → cd ~/Sites/kundenprojekt, dann claude
claude kunden            # Teiltreffer, eindeutig → dasselbe
claude <tab>             # listet alle Projekte
```

Statt `cd ~/Sites/irgendwas/tief/verschachtelt && claude` reicht der Projektname.
Nach dem Beenden der Session stehst du im Projektordner — der Wechsel ist echt.

## Installation

```bash
git clone https://github.com/HannesOster/claude-project.git ~/claude-project
~/claude-project/install.sh
exec zsh
```

Braucht **zsh**. [fzf](https://github.com/junegunn/fzf) ist optional und wird
genutzt, wenn ein Name mehrfach vorkommt (`brew install fzf`); ohne fzf kommt
eine nummerierte Auswahl.

## Konfiguration

Ohne Konfiguration werden die üblichen Orte durchsucht: `~/Projects`, `~/Sites`,
`~/Code`, `~/dev`, `~/src`, `~/repos`. Für die meisten reicht das.

Anpassen in `~/.config/claude-project/config.zsh` (legt der Installer an):

```zsh
CLAUDE_PROJECT_ROOTS=(
  "$HOME/Sites"
  "$HOME/Projects"
)
```

### Zwei Ebenen tief

Gesucht wird standardmäßig zwei Ebenen tief, damit auch
`~/Projects/kunde/projekt` gefunden wird. Ein Ordner mit Projekt-Merkmal
(`.git`, `package.json`, `CLAUDE.md`, `go.mod`, `composer.json`, `index.php` …)
gilt als Projekt und wird nicht weiter aufgeklappt — sonst tauchen bei
Monorepos alle Unterpakete in der Liste auf. Ein Ordner ohne Merkmal gilt als
Sammelordner und wird aufgeklappt.

Abschalten mit `CLAUDE_PROJECT_DEPTH=1`.

### Optional: zwei getrennte Bereiche

Wer Privates und Dienstliches trennen will, kann einen zweiten Bereich
definieren. Unterhalb von `SCOPE_PATH` schlägt Tab dann nur noch dessen
Wurzeln vor, überall sonst nur die normalen:

```zsh
CLAUDE_PROJECT_SCOPE_PATH="$HOME/Privat"
CLAUDE_PROJECT_SCOPE_ROOTS=(
  "$HOME/Privat/Projects"
)
```

Tippst du trotzdem einen Namen aus dem anderen Bereich, wird er gefunden — nur
*vorgeschlagen* wird er dort nicht. Sonst wäre der falsche Ordner eine Sackgasse.

Beide Zeilen weglassen = Funktion aus. **Für die meisten unnötig.**

## Was der Befehl NICHT anfasst

Die Funktion legt sich vor das echte `claude` und reicht unverändert durch, wenn

- keine Argumente kommen (`claude`)
- das erste Argument ein Flag ist (`claude --resume`, `claude -p "…"`)
- das erste Argument ein existierender Pfad ist (`claude ./src`)
- kein Projekt so heißt (`claude "erklär mir das Repo"` → geht als Prompt durch)

Du verlierst also nichts, was `claude` vorher konnte.

## Mehrdeutige Namen

Gibt es einen Namen mehrfach, kommt eine Auswahl statt einer stillen
Entscheidung. Exakte Treffer schlagen Teiltreffer: bei vorhandenem `shop` zieht
`claude shop` nicht zusätzlich `shop-alt` in die Auswahl.

## Deinstallieren

Die drei Zeilen mit `# claude-project` aus der `~/.zshrc` entfernen,
`~/.config/claude-project/` und das geklonte Verzeichnis löschen.
