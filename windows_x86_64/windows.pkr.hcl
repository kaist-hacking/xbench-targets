packer {
  required_plugins {
    qemu = {
      source  = "github.com/hashicorp/qemu"
      version = "= 1.1.4"
    }
    vagrant = {
      source  = "github.com/hashicorp/vagrant"
      version = "= 1.1.6"
    }
  }
}

variable "iso_checksum" {
  default = "sha256:d141f6030fed50f75e2b03e1eb2e53646c4b21e5386047cb860af5223f102a32"
}

locals {
  password = trimspace(file(".build/winrm_password"))
}

source "qemu" "windows" {
  iso_url           = "${path.cwd}/windows.iso"
  iso_checksum      = var.iso_checksum
  output_directory  = ".build/qemu"
  accelerator       = "kvm"
  machine_type      = "q35"
  cpu_model         = "host"
  cpus              = 4
  memory            = 8192
  disk_size         = "80G"
  disk_interface    = "ide"
  net_device        = "e1000e"
  efi_firmware_code = "/usr/share/OVMF/OVMF_CODE_4M.ms.fd"
  efi_firmware_vars = "/usr/share/OVMF/OVMF_VARS_4M.ms.fd"
  efi_drop_efivars  = true
  vtpm              = true
  headless          = true
  boot_wait         = "1s"
  boot_command      = [for i in range(12) : "<spacebar><wait>"]
  qemuargs = [
    ["-netdev", "user,id=user.0,restrict=on,hostfwd=tcp:127.0.0.1:{{ .SSHHostPort }}-:5986"]
  ]
  cd_label = "XBENCH"
  cd_content = {
    "Autounattend.xml" = templatefile("Autounattend.xml.pkrtpl", { password = local.password })
    "setup.ps1"        = file("setup.ps1")
  }

  communicator     = "winrm"
  winrm_username   = "xbench"
  winrm_password   = local.password
  winrm_timeout    = "60m"
  winrm_use_ssl    = true
  winrm_use_ntlm   = true
  winrm_insecure   = true
  shutdown_command = "shutdown /s /t 5 /f /d p:4:1"
  shutdown_timeout = "20m"
}

build {
  sources = ["source.qemu.windows"]
  post-processor "vagrant" {
    output = ".build/windows.box"
  }
}
