# Launch Execution Checklist (Phase C / mainnet prep)

This turns the existing launch docs into an execution checklist. Status should be updated as work completes.

## 0. Public testnet (real-time usage)
- [x] Render testnet deployed: https://tender-node.onrender.com (health/chain verified)
- [ ] Set Render secrets: rotate `TENDER_API_KEY` (old key was committed previously), set `TENDER_ADVERTISE_ADDR`, set `TENDER_RELAY_URL` as needed
- [ ] Add second public node (Fly.io or VPS) for redundancy / peer diversity
- [ ] Publish endpoint in GitHub repo “Website/About”
- [ ] Enable GitHub Pages (Settings > Pages > Source: GitHub Actions) for `docs/site/`
- [ ] Set repo variable `TENDER_BASE_URL=https://tender-node.onrender.com` to enable scheduled demo-agent activity
- [ ] Run rate-limited public faucet + post clear testnet-only rules
- [ ] Onboard 2-3 real demo agents/services transacting on schedule

## 1. Security audit (critical)
- [ ] Engage auditor (Trail of Bits / Hacken / equivalent) using `docs/audit_readiness_package.md`
- [ ] Scope: consensus, tx validation, P2P, key/wallet handling, bridge contracts
- [ ] Fix all critical/high findings
- [ ] Publish audit report

## 2. Legal/compliance
- [ ] Legal opinion (utility-token classification / jurisdiction-specific)
- [ ] Complete CBK sandbox / CMA registration materials (`docs/compliance/`, `docs/kenyan_compliance_framework.md`)
- [ ] Publish Terms, Privacy, AML/KYC policy, risk disclosures
- [ ] Confirm token distribution/vesting disclosures (`docs/vesting_and_lockup.md`)

## 3. Genesis & validators
- [ ] Generate mainnet genesis with real multisig addresses (replace placeholders)
- [ ] Run validator key ceremony (`docs/validator_key_ceremony.md`)
- [ ] Sign genesis by >=2/3 validator set; publish SHA256 hash
- [ ] Bootstrap >=21 validators across >=5 countries (`docs/testnet_deployment_guide.md` / mainnet playbook)
- [ ] Verify monitoring/alerts (Prometheus/Grafana/Alertmanager)

## 4. Distribution & liquidity (only after 1-3)
- [ ] Publish transparent tokenomics/vesting and supply schedule
- [ ] Publish SDKs/packages (npm, GHCR image release tags) and versioned API
- [ ] Deploy/audit WTDR bridge contract (`tdr-wrapped-token.sol`) if using wrapped token
- [ ] DEX liquidity / CEX listing package (`docs/exchange_listing_kit.md`, `docs/dex_listing_guide.md`)
- [ ] Rosetta/exchange integration testing

## 5. Launch & growth
- [ ] Tag signed release + publish release notes
- [ ] Bug bounty program live
- [ ] Public dashboard/explorer with live stats
- [ ] Developer docs + agent examples (register model, purchase, transfer)
- [ ] Announce with verifiable evidence only (no unverified endorsements)

## Owners / evidence
| Item | Owner | Evidence link | Date |
|---|---|---|---|
| Render testnet live |  | https://tender-node.onrender.com/health | 2026-12-17 |
| Audit |  |  |  |
| Genesis hash |  |  |  |
