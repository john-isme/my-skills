#!/usr/bin/env bash
# Add or update Claude Code skills from this repo, choosing which ones.
#
#   ./install.sh                     interactive: pick skills from a numbered list
#   ./install.sh why tdd             add/update only these skills
#   ./install.sh --all               add/update every skill
#   ./install.sh --changed           add/update only skills that are new or differ
#   ./install.sh list                show each skill's status
#   ./install.sh save <name...>      copy skills from this machine INTO the repo (add/update repo copy)
#
# Options (install): --link   symlink instead of copy, so repo edits apply live
#                    --force  reinstall even if already up to date
# Env: CLAUDE_SKILLS_DIR   target folder (default ~/.claude/skills)
set -euo pipefail

REPO_SKILLS="$(cd "$(dirname "$0")" && pwd)/skills"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
BACKUP_ROOT="${DEST%/}-backup"   # outside DEST so backups are not loaded as skills

LINK=0
FORCE=0

die() { echo "error: $*" >&2; exit 1; }

repo_skill_names() {
  local d
  for d in "$REPO_SKILLS"/*/; do
    [ -f "$d/SKILL.md" ] && basename "$d"
  done
}

# Prints one of: new | update | ok | linked
status_of() {
  local name="$1" src="$REPO_SKILLS/$1" target="$DEST/$1"
  if [ -L "$target" ] && [ "$(cd "$target" 2>/dev/null && pwd -P)" = "$(cd "$src" && pwd -P)" ]; then
    echo linked
  elif [ ! -e "$target" ] && [ ! -L "$target" ]; then
    echo new
  elif diff -rq "$src" "$target" >/dev/null 2>&1; then
    echo ok
  else
    echo update
  fi
}

describe() {
  sed -n 's/^description:[[:space:]]*//p' "$REPO_SKILLS/$1/SKILL.md" | head -1 | cut -c1-70
}

print_list() {
  local i=0 name st
  printf '  %-3s %-22s %-8s %s\n' "#" "SKILL" "STATUS" "DESCRIPTION"
  for name in $(repo_skill_names); do
    i=$((i + 1))
    st="$(status_of "$name")"
    printf '  %-3s %-22s %-8s %s\n' "$i" "$name" "$st" "$(describe "$name")"
  done
  echo
  echo "  status: new = not installed, update = installed but differs, ok = up to date, linked = symlinked to repo"
  echo "  target: $DEST"
}

backup() {
  local name="$1" stamp dir
  stamp="$(date +%Y%m%d-%H%M%S)"
  dir="$BACKUP_ROOT/$stamp"
  mkdir -p "$dir"
  mv "$DEST/$name" "$dir/$name"
  echo "  backed up old $name -> $dir/$name"
}

install_one() {
  local name="$1" src="$REPO_SKILLS/$1" st
  [ -f "$src/SKILL.md" ] || { echo "  skip $name: not in repo"; return; }
  st="$(status_of "$name")"
  if [ "$FORCE" -eq 0 ] && { [ "$st" = ok ] || [ "$st" = linked ]; }; then
    echo "  $name: already up to date ($st)"
    return
  fi
  [ "$st" = new ] || backup "$name"
  if [ "$LINK" -eq 1 ]; then
    ln -s "$src" "$DEST/$name"
  else
    cp -R "$src" "$DEST/$name"
  fi
  if [ "$st" = new ]; then echo "  added   $name"; else echo "  updated $name"; fi
}

save_one() {
  local name="$1" from="$DEST/$1"
  if [ ! -f "$from/SKILL.md" ]; then
    if [ -f "$REPO_SKILLS/$name/SKILL.md" ]; then
      echo "  skip $name: it's in the repo but not installed on this machine."
      echo "        'save' copies machine -> repo. To install it: ./install.sh $name"
    else
      echo "  skip $name: not found in $DEST or in the repo"
    fi
    return
  fi
  if [ -L "$from" ]; then echo "  skip $name: already a symlink to the repo"; return; fi
  if [ -d "$REPO_SKILLS/$name" ]; then
    rm -rf "$REPO_SKILLS/$name"
    cp -R "$from" "$REPO_SKILLS/$name"
    echo "  updated repo copy of $name"
  else
    cp -R "$from" "$REPO_SKILLS/$name"
    echo "  added $name to repo (remember to add it to README.md)"
  fi
}

# Turn "1 3 5", "all", "changed" or names into skill names.
resolve_choice() {
  local all tok n=0 name
  all="$(repo_skill_names)"
  for tok in "$@"; do
    case "$tok" in
      all) echo "$all" ;;
      changed)
        for name in $all; do
          case "$(status_of "$name")" in new|update) echo "$name" ;; esac
        done ;;
      *[!0-9]*) echo "$tok" ;;
      *)
        n=0
        for name in $all; do
          n=$((n + 1))
          [ "$n" -eq "$tok" ] && echo "$name"
        done
        [ "$tok" -ge 1 ] && [ "$tok" -le "$n" ] || echo "  ignoring invalid number $tok" >&2 ;;
    esac
  done
}

run_install() {
  local names=() arg chosen
  for arg in "$@"; do
    case "$arg" in
      --link) LINK=1 ;;
      --force) FORCE=1 ;;
      --all) names+=(all) ;;
      --changed) names+=(changed) ;;
      -*) die "unknown option $arg" ;;
      *) names+=("$arg") ;;
    esac
  done

  if [ "${#names[@]}" -eq 0 ]; then
    [ -t 0 ] || die "no skills given (use names, --all, or run in a terminal)"
    print_list
    echo
    read -r -p "Choose skills (numbers/names, 'all', 'changed', Enter to cancel): " -a names || true
    [ "${#names[@]}" -gt 0 ] || { echo "Cancelled."; exit 0; }
  fi

  chosen="$(resolve_choice "${names[@]}" | awk '!seen[$0]++')"
  [ -n "$chosen" ] || { echo "Nothing to install."; exit 0; }

  mkdir -p "$DEST"
  echo "Installing into $DEST"
  for arg in $chosen; do install_one "$arg"; done
  echo "Done. Restart Claude Code to pick up changes."
}

case "${1:-}" in
  -h|--help|help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//' ;;
  list|ls) print_list ;;
  save)
    shift
    [ "$#" -gt 0 ] || die "usage: ./install.sh save <skill-name...>"
    for n in "$@"; do save_one "$n"; done ;;
  *) run_install "$@" ;;
esac
