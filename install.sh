#!/usr/bin/env bash
# Links this repo into ~/.claude so Claude Code picks up skills and subagents.
# Safe to re-run: existing correct links are left alone, real files are never overwritten.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="$HOME/.claude"

link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ]; then
    [ "$(readlink "$dest")" = "$src" ] && return
    echo "skip: $dest is a symlink to $(readlink "$dest")"
  elif [ -e "$dest" ]; then
    echo "skip: $dest already exists and is not a symlink"
  else
    ln -s "$src" "$dest"
    echo "linked: $dest -> $src"
  fi
}

# User-level instructions loaded into every session.
link "$REPO/CLAUDE.md" "$CLAUDE/CLAUDE.md"

# Subagents: link the whole directory.
mkdir -p "$REPO/agents"
link "$REPO/agents" "$CLAUDE/agents"

# Skills: link each skill individually, since ~/.claude/skills also holds synced org skills.
mkdir -p "$CLAUDE/skills"
for skill in "$REPO"/skills/*/; do
  skill="${skill%/}"
  [ -f "$skill/SKILL.md" ] || continue
  link "$skill" "$CLAUDE/skills/$(basename "$skill")"
done
