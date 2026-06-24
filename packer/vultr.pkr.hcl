packer {
  required_plugins {
    vultr = {
      version = ">= 2.6.0"
      source  = "github.com/vultr/vultr"
    }
  }
}

variable "vultr_api_key" {
  type      = string
  sensitive = true
  default   = env("VULTR_API_KEY")
}

variable "region" {
  type    = string
  default = "ewr"
}

variable "plan" {
  type    = string
  default = "vc2-1c-1gb"
}

source "vultr" "ftagent" {
  api_key              = var.vultr_api_key
  os_id                = 2284 # Ubuntu 24.04 LTS x64
  plan_id              = var.plan
  region_id            = var.region
  snapshot_description = "Flowtriq DDoS Detection Agent"
  state_timeout        = "15m"

  ssh_username = "root"
}

build {
  sources = ["source.vultr.ftagent"]

  # Install ftagent and dependencies
  provisioner "shell" {
    script = "../scripts/install.sh"
  }

  # Upload first-boot script
  provisioner "file" {
    source      = "../scripts/first-boot.sh"
    destination = "/tmp/first-boot.sh"
  }

  # Place first-boot script for cloud-init per-instance execution
  provisioner "shell" {
    inline = [
      "mkdir -p /var/lib/cloud/scripts/per-instance",
      "mv /tmp/first-boot.sh /var/lib/cloud/scripts/per-instance/first-boot.sh",
      "chmod +x /var/lib/cloud/scripts/per-instance/first-boot.sh"
    ]
  }
}
