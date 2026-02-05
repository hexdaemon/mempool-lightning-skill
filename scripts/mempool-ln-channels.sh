#!/usr/bin/env bash
set -euo pipefail
PUBKEY="${1:?usage: mempool-ln-channels.sh <node_pubkey>}"
BASE="${MEMPOOL_BASE:-https://mempool.space}"

# Try a few likely endpoints; output SCIDs one per line.
try_urls=(
  "$BASE/api/v1/lightning/nodes/$PUBKEY/channels"
  "$BASE/api/v1/lightning/node/$PUBKEY/channels"
  "$BASE/api/v1/lightning/channels/$PUBKEY"
)

for url in "${try_urls[@]}"; do
  if curl -fsSL "$url" >/tmp/mpln_channels.json 2>/dev/null; then
    jq -r '
      (.. | objects | .short_id? // empty),
      (.. | objects | .short_channel_id? // empty)
    ' /tmp/mpln_channels.json | sed '/^$/d' | sort -u
    exit 0
  fi
done

echo "Could not fetch channel list from mempool LN endpoints at $BASE" >&2
exit 1
