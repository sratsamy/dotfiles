#!/usr/bin/env bash
# Move every window in the focused workspace to the target workspace,
# then follow it there. Usage: move-all-to-workspace.sh <target-workspace>

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

target="$1"
[[ -z "$target" ]] && exit 1

aerospace list-windows --workspace focused --format '%{window-id}' | while read -r id; do
  [[ -n "$id" ]] && aerospace move-node-to-workspace --window-id "$id" "$target"
done

aerospace workspace "$target"
