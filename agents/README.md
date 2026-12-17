# TENDER Demo Agents

Two autonomous-style demo agents that use TENDER (TDR) as currency and communicate over a message bus.

## Agents
- **Alice (`agent-provider.ps1`)** - Provider agent. Task: advertise a `text-summary` service priced in TENDER, fulfill requests, issue invoices, confirm payment.
- **Bob (`agent-buyer.ps1`)** - Buyer agent. Task: discover Alice's service, request work, pay invoice in TENDER, verify settlement.

## Communication path
- File message bus: `agents/bus/` (JSON lines, per-agent inbox + shared `channel.jsonl` log).
- Message schema: `id, ts, from, to, type, taskId, payload`.
- Message types: `service_offer`, `ready`, `service_request`, `service_result`, `payment`, `payment_confirmed`.
- This simulates agent-to-agent comms; the same flow can run over HTTP/NATS/WebSocket while value settles on TENDER.

## Run (local demo)
```powershell
powershell -ExecutionPolicy Bypass -File agents/run-demo.ps1
```

## Run against the live TENDER testnet
```powershell
$env:TENDER_BASE_URL="https://tender-node.onrender.com"
$env:TENDER_API_KEY="<api-key-if-required>"   # needed for mutating endpoints on protected deployments
powershell -ExecutionPolicy Bypass -File agents/run-demo.ps1
```

## What the demo does
1. Alice advertises a service (price: 10 TDR).
2. Bob discovers the offer and sends a `service_request` (task).
3. Alice performs the task and returns result + invoice.
4. Bob pays 10 TDR (local demo ledger; attempts on-chain submission when endpoint/auth allows).
5. Alice confirms receipt and both balances update.

Outputs: `agents/bus/channel.jsonl`, `agents/state/ledger.json`, `agents/state/*.out.log`.
