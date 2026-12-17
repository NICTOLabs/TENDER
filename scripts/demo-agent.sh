#!/usr/bin/env bash
# Demo agent: generates real-time testnet activity (wallet, faucet, transfers).
# Usage: BASE_URL=https://your-node.example.com ./scripts/demo-agent.sh
set -euo pipefail
BASE_URL="${BASE_URL:-http://localhost:8080}"
ADDR="tdr_demo_$(date +%s)_$RANDOM"

echo "Base URL: $BASE_URL"
echo "Health:"; curl -fsS "$BASE_URL/health"; echo
echo "Requesting faucet funds for $ADDR..."
curl -fsS -X POST "$BASE_URL/api/faucet" -H 'Content-Type: application/json' \
  -d "{\"address\":\"$ADDR\",\"amount\":1000}" || true
echo
echo "Submitting demo transfer tx..."
NONCE=$(date +%s)
TX='{"type":"Transfer","from":"'"$ADDR"'","to":"tdr_demo_sink","amount":1,"fee":1,"nonce":'"$NONCE"',"timestamp":'"$NONCE"',"public_key":"","signature":"","chain_id":"tdr-mainnet-1"}'
curl -fsS -X POST "$BASE_URL/api/transactions" -H 'Content-Type: application/json' -d "$TX" || true
echo
echo "Chain tip:"; curl -fsS "$BASE_URL/api/chain" | head -c 400; echo
echo "Mempool:"; curl -fsS "$BASE_URL/api/mempool" | head -c 400; echo
echo "Done. Run this on a schedule (cron/GitHub Actions) against a public endpoint to show real-time activity."
