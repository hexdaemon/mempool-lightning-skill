#!/usr/bin/env bash
set -euo pipefail
TXID="${1:?usage: mempool-tx.sh <txid>}"
BASE="${MEMPOOL_BASE:-https://mempool.space}"
status=$(curl -fsSL "$BASE/api/tx/$TXID/status")
conf=$(echo "$status" | jq -r '.confirmed')
block=$(echo "$status" | jq -r '.block_height // empty')

if [[ "$conf" == "true" ]]; then
  echo "confirmed: true"
  echo "block_height: $block"
else
  echo "confirmed: false"
fi

# lightweight summary
tx=$(curl -fsSL "$BASE/api/tx/$TXID")
echo "vin: $(echo "$tx" | jq '.vin|length')"
echo "vout: $(echo "$tx" | jq '.vout|length')"
echo "fee_sats: $(echo "$tx" | jq -r '.fee')"
