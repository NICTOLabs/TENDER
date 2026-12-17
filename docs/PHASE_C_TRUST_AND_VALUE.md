# Phase C: Trust & Value Plan

Phase C makes TENDER *credible* before it makes any value claims. No mainnet/value promises until the gates below are met.

## Gates (must be true before any mainnet/value claim)
- [ ] Independent security audit completed; critical/high issues fixed; report published.
- [ ] Public, signed genesis + documented key ceremony; SHA256 hash published.
- [ ] Distributed validator set (target: >=21 validators, >=5 countries) with monitoring.
- [ ] Transparent token distribution/vesting published (addresses, cliffs, unlocks).
- [ ] Legal/compliance review for target jurisdictions; required registrations/terms published.
- [ ] Bug bounty live; incident response/runbooks tested.

## Workstreams

### 1) Security & audit
- Package: docs/audit_readiness_package.md, SECURITY.md.
- Scope: consensus/finality, tx validation/replay, P2P/auth, wallet/keys, faucet/admin endpoints, bridge contract (	dr-wrapped-token.sol).
- Deliverables: threat model, audit report, fixes, regression tests, public disclosure.

### 2) Genesis, keys, validators
- Run key ceremony (docs/validator_key_ceremony.md, docs/genesis_signing_ceremony.md).
- Generate mainnet genesis with real multisig addresses (no placeholders); publish hash.
- Bootstrap validators per docs/mainnet_launch_playbook.md / docs/testnet_deployment_guide.md.

### 3) Tokenomics transparency (no hype)
- Publish supply, allocation, vesting, and unlock schedule (docs/vesting_and_lockup.md, docs/tokenomics_investor_summary.md).
- Publish treasury/multisig addresses and on-chain attestations.
- No promises of price appreciation; clear testnet/mainnet status labels.

### 4) Compliance & governance
- Complete jurisdiction review (Kenya: docs/compliance/, docs/kenyan_compliance_framework.md).
- Publish Terms/Privacy/risk disclosures/AML-KYC as required.
- Define governance/process for upgrades and emergency pauses.

### 5) Distribution & real usage (after gates)
- Real-time usage: public endpoints, faucet (rate-limited), explorer/dashboard, demo agents transacting on schedule.
- SDK/packages: versioned releases, npm/GHCR, API stability.
- Liquidity/listings only after audit+legal: DEX/bridge (docs/dex_listing_guide.md) and exchange kit (docs/exchange_listing_kit.md), Rosetta tests.

## Evidence (public)
| Gate | Evidence |
|---|---|
| Testnet live | https://tender-node.onrender.com/health |
| Audit report | TBD |
| Signed genesis hash | TBD |
| Vesting addresses | TBD |
| Terms/compliance | TBD |
