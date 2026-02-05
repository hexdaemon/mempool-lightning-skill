#!/usr/bin/env bash
set -euo pipefail
PUBKEY="${1:?usage: mempool-ln-node.sh <node_pubkey>}"
BASE="${MEMPOOL_BASE:-https://mempool.space}"
# Mempool LN endpoints vary by version; try common ones.
for url in \
  "$BASE/api/v1/lightning/nodes/$PUBKEY" \
  "$BASE/api/v1/lightning/node/$PUBKEY" \
  "$BASE/api/v1/lightning/nodes/$PUBKEY/stats" \
  ; do
  if curl -fsSL "$url" >/tmp/mpln_node.json 2>/dev/null; then
    cat /tmp/mpln_node.json | jq '{public_key: (.public_key // .pub_key // .node_id), alias: .alias, capacity: (.capacity // .total_capacity), channelcount: (.channelcount // .num_channels // .channels)}'
    exit 0
  fi
done

echo "Could not fetch node info from mempool LN endpoints at $BASE" >&2
exit 1
