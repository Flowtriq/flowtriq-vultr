#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing Flowtriq DDoS Detection Agent"

# Update and install dependencies
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y --no-install-recommends \
  python3 \
  python3-pip \
  python3-venv \
  libpcap-dev \
  curl \
  jq

# Install ftagent from PyPI
pip install ftagent --break-system-packages

# Create config directory
mkdir -p /etc/ftagent

# Enable the systemd service so it starts on boot
systemctl enable ftagent.service || true

# Clean up for a smaller snapshot image
apt-get clean
rm -rf /var/lib/apt/lists/*
rm -rf /tmp/* /var/tmp/*
journalctl --vacuum-size=0 2>/dev/null || true

echo "==> ftagent installation complete"
