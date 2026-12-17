# PUBLISHING / DEPLOYING TENDER (Phase A)

This guide makes the repo safe to publish and easy for others to try. It does **not** make TENDER a mainnet currency by itself.

## 1) Publish the code (credibility first)
- Remove unverified claims/endorsements and keep documentation factual.
- Add a clear status banner: **experimental/testnet software, not investment advice, no guaranteed value**.
- Tag a release:
  - `git tag v0.1.0-testnet`
  - `git push origin v0.1.0-testnet`
- Create a GitHub Release with: what works, known limits, API endpoint, genesis/chain-id (when public), and security contact.

## 2) Run a public testnet node (fastest path to real usage)
### Docker (local or VPS)
```bash
cd go-chain
docker build -t tender-node .
docker run -d --name tender-node \
  -p 8080:8080 -p 3030:3030 \
  -e TENDER_API_KEY=change-me \
  -e TENDER_API_PORT=8080 \
  -e TENDER_P2P_PORT=3030 \
  -e TENDER_DATA_DIR=/data \
  -e TENDER_CONSENSUS=pos \
  -v tender-data:/data \
  tender-node
```
Verify:
- `GET http://<host>:8080/health`
- `GET http://<host>:8080/api/chain`
- Dashboard: `http://<host>:8080/`

### Render
- Use `render.yaml` as a blueprint, but set secrets in the Render dashboard (do not commit them).
- Set `TENDER_API_KEY` as a secret, and set `TENDER_ADVERTISE_ADDR` to your public host:port.
- After deploy, publish the public URL + `/openapi.yaml` + dashboard link.

## 3) Publish the SDKs
- JS (browser/node client in `tdr-sdk.js` / `sdk/js`): pick one canonical package name, add README, run `npm pack`, then `npm publish --access public`.
- Pin the node API version and document the base URL.

## 4) Make it "real-time" (observable activity)
- Run a public faucet (testnet only) and rate-limit it.
- Publish an explorer/dashboard URL and the chain parameters (chain-id, genesis hash).
- Provide 2-minute examples: create wallet, get funds, register model, purchase API key, transfer.
- Onboard 2-3 real agent demos that transact on a schedule (shows live usage).

## 5) Before any mainnet / value claims
Follow the repo's own gates:
- External security audit and published report (`docs/audit_readiness_package.md`).
- Signed genesis + validator key ceremony (`docs/genesis_signing_ceremony.md`, `docs/validator_key_ceremony.md`).
- Compliance/legal review for your jurisdiction (`docs/compliance/`, `docs/kenyan_compliance_framework.md`).
- Transparent token distribution/vesting and no misleading marketing.

## Safety checklist
- No secrets in git (API keys, private keys, mnemonics).
- Use HTTPS/TLS for public nodes.
- Enable auth/rate limits for public endpoints.
- Back up validator keys and data dir.
## Phase B — Deploy a public testnet (make it real-time)

**Live now (Render):** https://tender-node.onrender.com (health: /health, chain: /api/chain).


You need a publicly reachable node + a URL you can share. Pick one:

### Option 1: Render (already configured)
1. In Render, create a Blueprint from this repo (uses `render.yaml`).
2. Set secrets in the Render dashboard (do **not** commit):
   - `TENDER_API_KEY` = a strong random value (rotate the old exposed one)
   - `TENDER_ADVERTISE_ADDR` = `<your-service>.onrender.com:3030` (or your public P2P addr)
   - `TENDER_RELAY_URL` = your relay URL (only if you use relay transport)
3. Deploy. Verify:
   - `https://<your-service>.onrender.com/health`
   - `https://<your-service>.onrender.com/api/chain`
   - Dashboard: `https://<your-service>.onrender.com/`
4. Publish the URL, chain-id/genesis hash, and faucet instructions.

### Option 2: Fly.io (one command)
```bash
cd go-chain
fly launch --no-deploy --copy-config --name tender-testnet
fly secrets set TENDER_API_KEY=$(openssl rand -hex 16)
fly volumes create tender_data --size 1
fly deploy
fly status
```
Then verify `https://tender-testnet.fly.dev/health`.

CI option: this repo includes `.github/workflows/fly-deploy.yml`. Set repo secret `FLY_API_TOKEN` and repo variable `FLY_APP_NAME`, then run the workflow.

### Option 3: VPS (Docker)
```bash
git clone https://github.com/NICTOLabs/TENDER.git && cd TENDER/go-chain
docker build -t tender-node .
docker run -d --name tender-node --restart unless-stopped \
  -p 80:8080 -p 3030:3030 \
  -e TENDER_API_KEY=$(openssl rand -hex 16) \
  -e TENDER_API_PORT=8080 -e TENDER_P2P_PORT=3030 \
  -e TENDER_DATA_DIR=/data -e TENDER_CONSENSUS=pos \
  -v tender-data:/data tender-node
curl http://localhost/health
```
Put HTTPS in front (Caddy/Nginx) before sharing publicly.

### After deploy (this is what creates "real-time value")
- Publish the public endpoint in README and GitHub repo "About/Website".
- Share: dashboard URL, `/health`, `/api/chain`, OpenAPI (`openapi.yaml`), and chain-id/genesis hash.
- Keep the faucet rate-limited/auth-gated for public testnet; monitor with the included Prometheus/Grafana configs.
- Run 2-3 demo agents that register/purchase/transfer on a schedule so the chain shows live activity.
- Cut a GitHub Release/tag and announce the endpoint (X/Discord/Telegram/dev forums).

