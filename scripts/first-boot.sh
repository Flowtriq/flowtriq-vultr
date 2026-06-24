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

# If API_KEY is set (via Vultr user-data or environment), auto-configure
if [ -n "${FLOWTRIQ_API_KEY:-}" ]; then
  echo "==> API key detected, running automatic setup..."
  ftagent --setup --api-key "$FLOWTRIQ_API_KEY" && {
    echo "==> ftagent configured and running."
    touch "$MARKER"
    exit 0
  }
  echo "==> Automatic setup failed. Run manually: sudo ftagent --setup"
  exit 1
fi

# Check if user-data provides the key via cloud-init
if [ -f /var/lib/cloud/instance/user-data.txt ]; then
  KEY=$(grep -oP 'FLOWTRIQ_API_KEY=\K.+' /var/lib/cloud/instance/user-data.txt 2>/dev/null || true)
  if [ -n "$KEY" ]; then
    echo "==> API key found in user-data, running automatic setup..."
    ftagent --setup --api-key "$KEY" && {
      echo "==> ftagent configured and running."
      touch "$MARKER"
      exit 0
    }
    echo "==> Automatic setup failed. Run manually: sudo ftagent --setup"
    exit 1
  fi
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
