#!/usr/bin/env bash
# Move ALL windows of the currently focused application (across all
# monitors/workspaces) to the target workspace, then follow it there.
# Usage: move-app-to-workspace.sh <target-workspace>

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

target="$1"
[[ -z "$target" ]] && exit 1

app_id=$(aerospace list-windows --focused --format '%{app-bundle-id}')
[[ -z "$app_id" ]] && exit 1

aerospace list-windows --monitor all --app-bundle-id "$app_id" --format '%{window-id}' | while read -r id; do
  [[ -n "$id" ]] && aerospace move-node-to-workspace --window-id "$id" "$target"
done

aerospace workspace "$target"
