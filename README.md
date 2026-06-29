# Flowtriq DDoS Detection Agent for Vultr Marketplace

> **[Integration Guide](https://flowtriq.com/integrations/vultr)** | **[Documentation](https://flowtriq.com/docs)** | **[Sign Up](https://flowtriq.com/signup)**

One-click deployment of the Flowtriq DDoS detection agent on Vultr. Deploy a server from this Marketplace image, run `ftagent --setup`, and your node is connected to your Flowtriq dashboard within seconds.

## What is Flowtriq?

Flowtriq provides real-time DDoS detection and auto-mitigation for network operators. The agent (ftagent) runs on your server and detects attacks in sub-second time, automatically applying firewall rules, BGP FlowSpec announcements, and capturing PCAPs for forensic analysis.

## Quick Start

1. Sign up at [flowtriq.com/signup](https://flowtriq.com/signup) and grab your API key.
2. Deploy this Marketplace image on Vultr.
3. SSH into the server and run:

```bash
sudo ftagent --setup
```

4. Follow the prompts to enter your API key. The agent starts immediately.

## Automatic Setup via User-Data

If you want to skip the interactive setup, pass your API key and node UUID via Vultr user-data when deploying:

```
FLOWTRIQ_API_KEY=your-api-key-here
FLOWTRIQ_NODE_UUID=your-node-uuid-here
```

Both values are required. Get them from your [Flowtriq dashboard](https://flowtriq.com/dashboard). The first-boot script writes the config and starts ftagent automatically.

## What's Included in the Image

- Ubuntu 24.04 LTS
- Python 3, libpcap
- ftagent (latest from PyPI)
- ftagent systemd service (enabled, starts on boot after setup)

## Building the Image

You need [Packer](https://www.packer.io/) and a Vultr API key.

```bash
export VULTR_API_KEY="your-vultr-api-key"
cd packer
packer init vultr.pkr.hcl
packer build vultr.pkr.hcl
```

To build for a specific region or plan:

```bash
packer build -var region=lax -var plan=vc2-2c-4gb vultr.pkr.hcl
```

## Repository Structure

```
packer/vultr.pkr.hcl          Packer template (HCL2, Vultr builder)
scripts/install.sh             Provisioning script (runs during image build)
scripts/first-boot.sh          Cloud-init per-instance script (runs on first deploy)
marketplace.json               Vultr Marketplace app metadata
.github/workflows/build.yml    CI workflow to validate the Packer template
```

## Documentation

Full documentation: [flowtriq.com/docs](https://flowtriq.com/docs)

## Get Started

Start your free 14-day trial at [flowtriq.com/signup](https://flowtriq.com/signup).

---

Built by [Flowtriq](https://flowtriq.com) - Real-time DDoS detection and mitigation.
