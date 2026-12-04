#!/usr/bin/env bash
# Rebuilds the gitignored .agents/skills discovery shim on macOS/Linux.
# One symlink per skill folder in .manifest/skills so tools find each skill as
# .agents/skills/<name>/SKILL.md. Flows stay in .manifest/flows and are not
# linked. Safe to re-run; run it again after adding, renaming, or removing a
# skill, and after every clone.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
shim="$root/.agents/skills"
skills_root="$root/.manifest/skills"

names=()
srcs=()
if [ -d "$skills_root" ]; then
  for dir in "$skills_root"/*/; do
    [ -d "$dir" ] || continue
    dir="${dir%/}"
    name="$(basename "$dir")"
    if [ ! -f "$dir/SKILL.md" ]; then
      echo "warning: skipping $dir: no SKILL.md" >&2
      continue
    fi
    declared="$(head -n 20 "$dir/SKILL.md" | sed -n 's/^name:[[:space:]]*["'\'']\{0,1\}\([^"'\''[:space:]]*\).*$/\1/p' | head -n 1)"
    if [ -n "$declared" ] && [ "$declared" != "$name" ]; then
      echo "warning: $dir/SKILL.md: name '$declared' does not match folder '$name'; tools may not load it" >&2
    fi
    names+=("$name")
    srcs+=(".manifest/skills/$name")
  done
fi

mkdir -p "$shim"

# Remove only links this script owns: targets under .manifest/skills, or dangling.
for item in "$shim"/* "$shim"/.[!.]*; do
  [ -L "$item" ] || continue
  target="$(readlink "$item")"
  case "$target" in
    */.manifest/skills*) rm "$item" ;;
    *) [ -e "$item" ] || rm "$item" ;;
  esac
done

if [ "${#names[@]}" -gt 0 ]; then
  for i in "${!names[@]}"; do
    link="$shim/${names[$i]}"
    if [ -e "$link" ] || [ -L "$link" ]; then
      echo "warning: skipping ${names[$i]}: $link already exists and is not a manifest link" >&2
      continue
    fi
    ln -s "../../${srcs[$i]}" "$link"
    echo "linked ${names[$i]} -> ${srcs[$i]}"
  done
fi

# Claude Code discovers project skills in .claude/skills: point it at the shim.
mkdir -p "$root/.claude"
claude_skills="$root/.claude/skills"
if [ ! -e "$claude_skills" ] && [ ! -L "$claude_skills" ]; then
  ln -s "../.agents/skills" "$claude_skills"
  echo "linked .claude/skills -> .agents/skills"
elif [ ! -L "$claude_skills" ]; then
  echo "warning: skipping .claude/skills: it already exists and is not a link" >&2
fi

echo "Done: ${#names[@]} skill(s) found."
