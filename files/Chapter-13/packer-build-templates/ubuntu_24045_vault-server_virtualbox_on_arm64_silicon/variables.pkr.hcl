variable "headless_build" {
  type    = bool
  default = false
}

variable "memory_amount" {
  type    = string
  default = "4096"
}

variable "user-ssh-password" {
  type    = string
  default = "vagrant"
}

variable "build_artifact_location" {
  type    = string
  default = "../build/"
}

variable "iso_url" {
  type = string
  default = "https://cdimage.ubuntu.com/releases/24.04.5/release/ubuntu-24.04.5-live-server-arm64.iso"
}

variable "iso_checksum" {
  type = string
  default = "file:https://cdimage.ubuntu.com/releases/24.04.5/release/SHA256SUMS"
}

locals {
  timestamp = regex_replace(timestamp(), "[- TZ:]", "")
}

packer {
  required_plugins {
    virtualbox = {
      source  = "github.com/hashicorp/virtualbox"
      version = "~> 1"
    }

    vagrant = {
      source  = "github.com/hashicorp/vagrant"
      version = "~> 1"
    }
  }
}
