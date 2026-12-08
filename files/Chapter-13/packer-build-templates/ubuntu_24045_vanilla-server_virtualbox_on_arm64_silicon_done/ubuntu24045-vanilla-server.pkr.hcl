###############################################################################################################
# Packer Virtualbox-iso documentation: https://developer.hashicorp.com/packer/plugins/builders/virtualbox/iso
###############################################################################################################
locals { timestamp = regex_replace(timestamp(), "[- TZ:]", "") }

###############################################################################################################
# Packer Init Block -- plugins needed to build Vagrant Boxes
###############################################################################################################
packer {
  required_plugins {
    virtualbox = {
      source  = "github.com/hashicorp/virtualbox"
      version = "~> 1"
    }
      vagrant = {
      version = "~> 1"
      source = "github.com/hashicorp/vagrant"
    }
  }
}

# Packer Virtualbox-iso documentation
# https://developer.hashicorp.com/packer/integrations/hashicorp/virtualbox/latest/components/builder/iso

source "virtualbox-iso" "ubuntu-vanilla-server" {
  boot_wait            = "10s"
  disk_size            = 3500
  hard_drive_interface = "sata"
  sata_port_count      = 2
  iso_checksum         = "${var.iso_checksum}"
  iso_interface        = "sata"
  iso_urls             = ["${var.iso_url}"]
  firmware             = "efi"
  guest_os_type        = "Ubuntu_ARM64"
  vboxmanage = [
    ["modifyvm", "{{.Name}}", "--boot1", "dvd"],
    ["modifyvm", "{{.Name}}", "--boot2", "disk"],
    ["modifyvm", "{{.Name}}", "--boot3", "none"],
    ["modifyvm", "{{.Name}}", "--boot4", "none"],
    ["modifyvm", "{{.Name}}", "--nat-localhostreachable1", "on"]
  ]
  gfx_vram_size        = 32
  gfx_controller       = "vmsvga"
  nic_type             = "virtio"
  cpus                 = 2
  memory               = "${var.memory_amount}"
  shutdown_command     = "echo 'vagrant' | sudo -S shutdown -P now"
  ssh_username         = "vagrant"
  ssh_password         = "${var.user-ssh-password}"
  ssh_timeout          = "25m"
  http_directory       = "subiquity/http"
  http_port_max        = 9200
  http_port_min        = 9001
  virtualbox_version_file   = ".vbox_version"
  vm_name              = "ubuntu-vanilla-server"
  headless             = "${var.headless_build}"
}


build {
  sources = ["source.virtualbox-iso.ubuntu-vanilla-server"]

  provisioner "shell" {
    execute_command = "echo 'vagrant' | {{ .Vars }} sudo -E -S sh '{{ .Path }}'"
    script          = "../scripts/post_install_ubuntu_2404_vagrant.sh"
  }

  post-processor "vagrant" {
    keep_input_artifact = false
    output              = "${var.build_artifact_location}{{ .BuildName }}-${local.timestamp}.box"
  }
}
