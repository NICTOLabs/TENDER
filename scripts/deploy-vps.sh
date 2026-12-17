#!/usr/bin/env bash
# VPS deploy script (Ubuntu/Debian) - run as root on a fresh VM.
# Usage: curl -fsSL https://raw.githubusercontent.com/NICTOLabs/TENDER/main/scripts/deploy-vps.sh | bash
set -euo pipefail
apt-get update && apt-get install -y docker.io docker-compose-plugin git curl
if [ ! -d /opt/tender ]; then
  git clone https://github.com/NICTOLabs/TENDER.git /opt/tender
else
  cd /opt/tender && git pull
fi
cd /opt/tender/go-chain
API_KEY="${TENDER_API_KEY:-$(openssl rand -hex 16)}"
cat > /opt/tender/go-chain/.env <<EOF
TENDER_API_KEY=$API_KEY
TENDER_API_PORT=8080
TENDER_P2P_PORT=3030
TENDER_DATA_DIR=/data
TENDER_CONSENSUS=pos
TENDER_ENABLE_AUTH=true
TENDER_STRICT_P2P=false
EOF
docker compose up -d --build
echo "TENDER node starting. Health: http://$(hostname -I | awk '{print $1}'):8080/health"
echo "API key stored in /opt/tender/go-chain/.env (keep it secret)."
