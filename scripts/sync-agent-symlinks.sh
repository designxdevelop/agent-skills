#!/usr/bin/env bash
# Sync skills/ in this repo to ~/.agents/skills and tool-specific spokes.
# T3 Code nightly reads those provider directories. It does not read
# ~/.config/agents/skills.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$REPO_ROOT/skills"
AGENTS_HUB="$HOME/.agents/skills"
QUIET=0

if [[ "${1:-}" == "--quiet" ]]; then
  QUIET=1
fi

log() {
  if [[ "$QUIET" -eq 0 ]]; then
    printf '%s\n' "$*"
  fi
}

link_skill() {
  local source="$1"
  local destination="$2"

  if [[ -L "$destination" ]]; then
    ln -sfn "$source" "$destination"
  elif [[ -e "$destination" ]]; then
    log "  skip $(basename "$destination") (standalone directory; not overwriting)"
  else
    ln -s "$source" "$destination"
  fi
}

if [[ ! -d "$SKILLS_DIR" ]]; then
  log "No skills/ directory at $SKILLS_DIR; nothing to sync."
  exit 0
fi

mkdir -p "$AGENTS_HUB"

# Spoke dirs symlink into the shared hub (relative paths from each spoke root).
# Only spokes whose parent harness directory exists are populated, so uninstalled
# harnesses do not get empty dot-folders created in $HOME.
declare -a SPOKE_DIRS=(
  "$HOME/.cursor/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.config/opencode/skills"
  "$HOME/.gemini/config/skills"
)

declare -a SPOKE_REL=(
  "../../.agents/skills"
  "../../.agents/skills"
  "../../.agents/skills"
  "../../../.agents/skills"
  "../../../.agents/skills"
)

# Prune stale symlinks pointing at removed skills from this repo.
for hub_entry in "$AGENTS_HUB"/*; do
  [[ -L "$hub_entry" ]] || continue
  target="$(readlink "$hub_entry")"
  if [[ "$target" == "$SKILLS_DIR"/* && ! -e "$hub_entry" ]]; then
    stale_name="$(basename "$hub_entry")"
    rm "$hub_entry"
    log "  pruned stale hub/$stale_name"
    for spoke_dir in "${SPOKE_DIRS[@]}"; do
      [[ -L "$spoke_dir/$stale_name" && ! -e "$spoke_dir/$stale_name" ]] && rm "$spoke_dir/$stale_name"
    done
  fi
done

synced=0

for skill_path in "$SKILLS_DIR"/*/; do
  [[ -d "$skill_path" ]] || continue
  [[ -f "${skill_path}SKILL.md" ]] || continue

  name="$(basename "$skill_path")"
  link_skill "$skill_path" "$AGENTS_HUB/$name"

  for i in "${!SPOKE_DIRS[@]}"; do
    spoke_dir="${SPOKE_DIRS[$i]}"
    spoke_rel="${SPOKE_REL[$i]}"
    [[ -d "$(dirname "$spoke_dir")" ]] || continue
    mkdir -p "$spoke_dir"
    link_skill "${spoke_rel}/${name}" "${spoke_dir}/${name}"
  done

  synced=$((synced + 1))
  log "  linked $name"
done

if [[ "$synced" -eq 0 ]]; then
  log "No skills with SKILL.md found under skills/."
else
  log "Synced $synced skill(s) to ~/.agents/skills and agent spokes."
fi
