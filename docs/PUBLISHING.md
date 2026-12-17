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
