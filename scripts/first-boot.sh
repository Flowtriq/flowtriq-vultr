#!/usr/bin/env bash
set -euo pipefail

MARKER="/etc/ftagent/.first-boot-done"

# Only run once
if [ -f "$MARKER" ]; then
  exit 0
fi

echo "=============================================="
echo "  Flowtriq DDoS Detection Agent"
echo "=============================================="
echo ""

# Check if user-data provides credentials via cloud-init
if [ -f /var/lib/cloud/instance/user-data.txt ]; then
  FLOWTRIQ_API_KEY="${FLOWTRIQ_API_KEY:-$(grep -oP 'FLOWTRIQ_API_KEY=\K.+' /var/lib/cloud/instance/user-data.txt 2>/dev/null || true)}"
  FLOWTRIQ_NODE_UUID="${FLOWTRIQ_NODE_UUID:-$(grep -oP 'FLOWTRIQ_NODE_UUID=\K.+' /var/lib/cloud/instance/user-data.txt 2>/dev/null || true)}"
fi

# If both API_KEY and NODE_UUID are set, write config and start the agent
if [ -n "${FLOWTRIQ_API_KEY:-}" ] && [ -n "${FLOWTRIQ_NODE_UUID:-}" ]; then
  echo "==> API key and node UUID detected, writing config..."
  mkdir -p /etc/ftagent
  cat > /etc/ftagent/config.json <<CONF
{
  "api_key": "${FLOWTRIQ_API_KEY}",
  "node_uuid": "${FLOWTRIQ_NODE_UUID}",
  "api_base": "https://flowtriq.com/api/v1",
  "interface": "auto",
  "pcap_enabled": true,
  "pcap_mode": "tcpdump",
  "dynamic_threshold": true
}
CONF
  chmod 600 /etc/ftagent/config.json
  systemctl enable --now ftagent.service && {
    echo "==> ftagent configured and running."
    touch "$MARKER"
    exit 0
  }
  echo "==> Failed to start ftagent. Run manually: sudo ftagent --setup"
  exit 1
fi

# No API key provided -- leave a message for the user
cat > /etc/motd <<'MOTD'

  =============================================
   Flowtriq DDoS Detection Agent
  =============================================

  To connect this node to your Flowtriq dashboard:

    sudo ftagent --setup

  You will need your API key from:
    https://flowtriq.com/signup

  Documentation:
    https://flowtriq.com/docs

  =============================================

MOTD

echo "==> No API key provided. Log in and run: sudo ftagent --setup"
touch "$MARKER"
