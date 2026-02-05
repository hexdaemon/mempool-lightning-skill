#!/usr/bin/env bash
set -euo pipefail
BASE="${MEMPOOL_BASE:-https://mempool.space}"
curl -fsSL "$BASE/api/v1/fees/recommended" | jq -r 'to_entries | sort_by(.key) | .[] | "\(.key): \(.value) sat/vB"'
