# TENDER live endpoints (testnet)

> Experimental testnet. No mainnet, no guaranteed value.

## Render (live)
- Base URL: https://tender-node.onrender.com
- Dashboard: https://tender-node.onrender.com/
- Health: https://tender-node.onrender.com/health
- Chain: https://tender-node.onrender.com/api/chain
- Mempool: https://tender-node.onrender.com/api/mempool

## Fly.io (ready to deploy)
Config: `go-chain/fly.toml`
```bash
cd go-chain
fly launch --no-deploy --copy-config --name tender-testnet
fly secrets set TENDER_API_KEY=$(openssl rand -hex 16)
fly volumes create tender_data --size 1
fly deploy
# expected: https://tender-testnet.fly.dev/health
```

## VPS (ready to deploy)
Script: `scripts/deploy-vps.sh`
```bash
curl -fsSL https://raw.githubusercontent.com/NICTOLabs/TENDER/main/scripts/deploy-vps.sh | sudo bash
# then: http://<server-ip>:8080/health (put HTTPS in front before sharing)
```

## Verify
```bash
curl https://tender-node.onrender.com/health
curl https://tender-node.onrender.com/api/chain
```
