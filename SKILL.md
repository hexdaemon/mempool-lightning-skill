---
name: mempool-lightning
description: Query mempool.space REST API for Bitcoin on-chain and Lightning Network graph data (nodes, channels, fees), and reconcile/compare public graph channels vs local CLN node channels during hive admin (e.g., detect channels that exist in public graph but missing locally, verify funding outpoints, check close/confirm status, pick feerates).
---

Use the bundled scripts in `scripts/`.

## Scripts

- `scripts/mempool-fees.sh` — print recommended feerates.
- `scripts/mempool-tx.sh <txid>` — tx status/summary.
- `scripts/mempool-outspend.sh <txid> <vout>` — spent/unspent check.
- `scripts/mempool-ln-node.sh <pubkey>` — node summary.
- `scripts/mempool-ln-channels.sh <pubkey>` — list channels for a node.
- `scripts/mempool-ln-diff.sh <pubkey> <cln_rest_url> <rune>` — diff mempool channels vs CLN `listpeerchannels`.

## Notes / Conventions

- Default mempool instance: `https://mempool.space` (override with `MEMPOOL_BASE`).
- CLN REST calls use POST and require a Commando rune header: `Rune: <...>`.
- Channel identity for diffs uses `short_channel_id` when available; falls back to `txid:vout` when needed.
