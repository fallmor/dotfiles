variable "state_passphrase" {
  type      = string
  sensitive = true
}

terraform {
  encryption {
    key_provider "pbkdf2" "main" {
      passphrase = var.state_passphrase
    }
    method "aes_gcm" "main" {
      keys = key_provider.pbkdf2.main
    }
    state {
      method   = method.aes_gcm.main
      enforced = true
    }
    plan {
      method   = method.aes_gcm.main
      enforced = true
    }
  }

  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.26"
    }
  }
}

provider "ovh" {}

variable "datacenter" {
  type    = string
  default = "GRA"
}

variable "subsidiary" {
  type    = string
  default = "FR"
}

resource "ovh_vps" "ovh_1" {
  display_name   = "ovh-1"
  ovh_subsidiary = var.subsidiary

  plan = [
    {
      plan_code    = "vps-2027-model2"
      duration     = "P1M"
      pricing_mode = "default"
      configuration = [
        {
          label = "vps_datacenter"
          value = var.datacenter
        },
        {
          label = "vps_os"
          value = "Debian 13"
        }
      ]
    }
  ]

  lifecycle {
    # destroy résilie l'abonnement
    prevent_destroy = true
    ignore_changes  = [plan]
  }
}

output "host" {
  value = ovh_vps.ovh_1.name
}
