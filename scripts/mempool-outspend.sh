#!/usr/bin/env bash
set -euo pipefail
TXID="${1:?usage: mempool-outspend.sh <txid> <vout>}"
VOUT="${2:?usage: mempool-outspend.sh <txid> <vout>}"
BASE="${MEMPOOL_BASE:-https://mempool.space}"
curl -fsSL "$BASE/api/tx/$TXID/outspend/$VOUT" | jq -r '"spent: \(.spent)" + (if .spent then "\nspending_txid: \(.txid)\nvin: \(.vin)" else "" end)'
