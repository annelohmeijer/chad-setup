#!/usr/bin/env bash
# Pick a URL from the focused pane's scrollback with fzf and open it (tmux-fzf-url for herdr).
set -euo pipefail

pane="${HERDR_ACTIVE_PANE_ID:?run from a herdr keybinding}"

urls=$("$HERDR_BIN_PATH" pane read "$pane" --source recent-unwrapped --lines 1000 \
  | grep -oE 'https?://[^][[:space:]"<>`'"'"'()]+' \
  | sed -E 's/[.,;:!?]+$//' \
  | tail -r | awk '!seen[$0]++' || true)  # newest first, no duplicates

[ -n "$urls" ] || { echo "no URLs in pane"; sleep 1; exit 0; }

echo "$urls" | fzf --multi --no-sort --prompt 'url> ' | while read -r url; do open "$url"; done
