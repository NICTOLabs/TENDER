# Quickstart (TENDER testnet node)

This gets a TENDER node running locally. For a public endpoint, deploy the same container to Render/Fly/VPS.

## 1) Run
```bash
cd go-chain
cp .env.example .env   # set TENDER_API_KEY
docker compose up --build
# or: docker build -t tender-node . && docker run --rm -p 8080:8080 -e TENDER_API_KEY=change-me -e TENDER_API_PORT=8080 tender-node
```

## 2) Verify
- Dashboard: http://localhost:8080/
- Health:    http://localhost:8080/health
- Chain:     http://localhost:8080/api/chain
- Mempool:   http://localhost:8080/api/mempool

```bash
curl http://localhost:8080/health
curl http://localhost:8080/api/chain
```

## 3) Get testnet funds (faucet)
```bash
curl -X POST http://localhost:8080/api/faucet \
  -H 'Content-Type: application/json' \
  -d '{"address":"<your-tender-address>","amount":1000}'
```
Note: enable auth / rate limits before exposing the faucet publicly.

## 4) Use the JS SDK
```js
const { TDRClient } = require('./tdr-sdk.js');
const client = new TDRClient({ baseUrl: 'http://localhost:8080' });
client.health().then(console.log);
```

## 5) Go public (real-time usage)
Deploy `go-chain/` (see `go-chain/fly.toml`, `render.yaml`, `docs/PUBLISHING.md`), then share the public URL + chain-id/genesis hash and run demo agents against it.
