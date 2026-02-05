#!/usr/bin/env bash
set -euo pipefail

PUBKEY="${1:?usage: mempool-ln-diff.sh <node_pubkey> <cln_rest_url> <rune>}"
CLN_URL="${2:?usage: mempool-ln-diff.sh <node_pubkey> <cln_rest_url> <rune>}"
RUNE="${3:?usage: mempool-ln-diff.sh <node_pubkey> <cln_rest_url> <rune>}"
BASE="${MEMPOOL_BASE:-https://mempool.space}"

# 1) Get mempool channels (SCIDs)
TMP_M=$(mktemp)
TMP_C=$(mktemp)

# Attempt mempool LN channels endpoint
if ! (curl -fsSL "$BASE/api/v1/lightning/nodes/$PUBKEY/channels" 2>/dev/null || curl -fsSL "$BASE/api/v1/lightning/node/$PUBKEY/channels" 2>/dev/null) \
  | jq -r '.. | objects | (.short_id? // .short_channel_id? // empty)' \
  | sed '/^$/d' | sort -u > "$TMP_M"; then
  echo "Failed to fetch mempool LN channels for $PUBKEY from $BASE" >&2
  exit 2
fi

# 2) Get CLN channels (SCIDs)
if ! curl -fsSL -X POST "$CLN_URL/v1/listpeerchannels" \
  -H "Rune: $RUNE" \
  | jq -r '.channels[].short_channel_id // empty' \
  | sort -u > "$TMP_C"; then
  echo "Failed to fetch CLN listpeerchannels from $CLN_URL" >&2
  exit 3
fi

# 3) Diff
echo "=== In mempool graph but NOT in CLN (possible orphan/closed/missed) ==="
comm -23 "$TMP_M" "$TMP_C" || true

echo
echo "=== In CLN but NOT in mempool graph (private/unannounced/new) ==="
comm -13 "$TMP_M" "$TMP_C" || true

rm -f "$TMP_M" "$TMP_C"
