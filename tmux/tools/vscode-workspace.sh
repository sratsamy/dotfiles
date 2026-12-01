#!/usr/bin/env bash

# Filename: ~/.dotfiles/tmux/tools/vscode-workspace.sh
#
# Find every *.code-workspace file under my project roots and open the
# chosen one in VS Code, picked via fzf.
#
# Speed: the fzf list is read from a cache so it appears instantly. The
# cache is rebuilt in the background AFTER each run (see update_cache).
# The rebuild ignores SIGHUP so it survives the tmux popup closing —
# otherwise it gets killed mid-search and the cache never updates, which
# is why every run used to fall back to a slow ~4s live find.

# Cache configuration
CACHE_FILE="${HOME}/.cache/vscode-workspaces.txt"
CACHE_DIR="$(dirname "$CACHE_FILE")"

# Create cache directory if it doesn't exist
mkdir -p "$CACHE_DIR"

# Roots to search. Note: ~/code/insights is intentionally NOT listed
# separately — it lives under ~/code, so listing both would find every
# workspace there twice (that was the old duplicate-entries bug).
SEARCH_ROOTS=("${HOME}/github" "${HOME}/code" "${HOME}/insights/hawaii/pkg")

# Rebuild the cache in a detached background subshell.
#   - trap '' HUP  -> ignore SIGHUP so closing the tmux popup doesn't kill
#                     the search before it finishes writing the cache
#   - sort -u      -> keep the list deduplicated
#   - write to .tmp then mv -> the real cache is never left half-written
update_cache() {
  (
    trap '' HUP
    find "${SEARCH_ROOTS[@]}" -name "*.code-workspace" 2>/dev/null \
      | sort -u > "${CACHE_FILE}.tmp" \
      && mv "${CACHE_FILE}.tmp" "${CACHE_FILE}"
  ) >/dev/null 2>&1 &
}

# Check if one argument is being provided
if [[ $# -eq 1 ]]; then
  # Use the provided argument as the selected workspace directly
  selected=$1
elif [[ $# -eq 0 ]]; then
  # Use cache if it exists, otherwise fall back to a live search
  if [[ -f "$CACHE_FILE" ]]; then
    selected=$(fzf < "$CACHE_FILE")
  else
    # Cache doesn't exist (first run) — do a live search this once
    selected=$(find "${SEARCH_ROOTS[@]}" -name "*.code-workspace" 2>/dev/null | sort -u | fzf)
  fi
  # Update cache in background for next time
  update_cache

  # Debugging, uncomment below if you need to see what's being selected
  # tmux display-message -d 10000 "Directory selected via fzf: $selected"
elif [[ $# -eq 2 ]]; then
  # Use the second argument as the directory path for the find command
  dir_to_search="$2"
  # Make sure the directory exists
  if [[ -d "$dir_to_search" ]]; then
    selected=$(find "$dir_to_search" -name "*.code-workspace" 2>/dev/null | sort -u | fzf)
    # Update cache in background for next time
    update_cache
  else
    tmux display-message -d 3000 "Directory does not exist: $dir_to_search"
    exit 1
  fi
else
  # This will hopefully catch your attention
  tmux display-message -d 3000 "This script expects zero, one or two arguments."
  exit 1
fi

# Exit the script if no workspace is selected
if [[ -z $selected ]]; then
  # Debugging
  # tmux display-message -d 5000 "No workspace selected. Exiting."
  exit 0
fi

code "$selected"
