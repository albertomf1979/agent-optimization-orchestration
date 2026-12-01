#!/usr/bin/env bash
# Instala la skill agent-optimization-orchestration en Claude Code.
# Installs the agent-optimization-orchestration skill in Claude Code.
#
#   ./install.sh                 enlaza es/ en ~/.claude/skills/   (links es/)
#   ./install.sh --lang en       enlaza en/ en vez de es/          (links en/ instead)
#   ./install.sh --copy          copia en vez de enlazar           (copies instead of linking)
#   ./install.sh --uninstall     retira el enlace                  (removes the link)
set -euo pipefail

NAME="agent-optimization-orchestration"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="$HOME/.claude/skills/$NAME"
LANG_DIR="es"
MODE="link"

while [ $# -gt 0 ]; do
  case "$1" in
    --lang) shift; LANG_DIR="${1:-}" ;;
    --lang=*) LANG_DIR="${1#--lang=}" ;;
    --copy) MODE="copy" ;;
    --uninstall) MODE="uninstall" ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "opción desconocida / unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

case "$LANG_DIR" in
  es|en) ;;
  *) echo "--lang debe ser es o en / --lang must be es or en" >&2; exit 2 ;;
esac

SRC="$ROOT/$LANG_DIR"
[ -f "$SRC/SKILL.md" ] || { echo "No encuentro / not found: $SRC/SKILL.md" >&2; exit 1; }

case "$MODE" in
  uninstall)
    if [ -L "$TARGET" ]; then rm "$TARGET"; echo "retirado / removed: $TARGET"
    elif [ -d "$TARGET" ]; then echo "$TARGET es una copia; bórrala a mano / is a copy; delete it by hand"
    else echo "nada en / nothing at: $TARGET"; fi
    exit 0 ;;
  link|copy)
    mkdir -p "$(dirname "$TARGET")"
    if [ -L "$TARGET" ]; then rm "$TARGET"
    elif [ -e "$TARGET" ]; then echo "ya existe y no es un enlace / already exists and is not a link: $TARGET" >&2; exit 1; fi
    if [ "$MODE" = link ]; then
      ln -s "$SRC" "$TARGET"; echo "enlazado / linked: $TARGET → $SRC"
    else
      mkdir -p "$TARGET"
      (cd "$SRC" && tar --exclude .DS_Store -cf - .) | (cd "$TARGET" && tar -xf -)
      echo "copiado / copied: $TARGET ($LANG_DIR)"
    fi ;;
esac

echo
echo "Listo / Done. En Claude Code / In Claude Code: /$NAME"
