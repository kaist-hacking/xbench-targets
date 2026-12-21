# Windows 11 Pro x86_64

## Setup

1. Install KVM, QEMU, OVMF, swtpm, xorriso, libvirt, Vagrant, `vagrant-libvirt`, Packer, Make, OpenSSL and uv on Linux.
   Configure a default storage pool and access to `virbr0` for `qemu:///session`.

2. Place an English Windows 11 Pro x64 installation ISO at `windows.iso`.
   The expected checksum is in [windows.pkr.hcl](windows.pkr.hcl).
   For another ISO, set `PKR_VAR_iso_checksum=sha256:<verified-checksum>`.

3. Review [Autounattend.xml.pkrtpl](Autounattend.xml.pkrtpl).
   It accepts the Windows license terms and wipes disk 0. Use only with the empty VM created by Packer.
   Windows activation is not included.

## How to run

```sh
# Build and start the VM
make up

# Build the box only
make box

# Check, provision or stop the VM
vagrant status
vagrant provision
vagrant halt
```

## How it works

1. Packer installs Windows and builds `.build/windows.box` using 4 vCPU, 8 GiB RAM and an 80 GiB virtual disk.
2. Vagrant reuses the box and starts `xbench` (`win11_xbench` in libvirt) with 2 vCPU and 4 GiB RAM.
3. Ansible connects over WinRM, enables automatic WinRM startup and creates `C:\xbench` using [setup.yml](playbooks/setup.yml). The first connection can take a few minutes.

The Windows account is `xbench`. Its generated password is in `.build/winrm_password`.
Do not share `.build/` or `.vagrant/`; both contain plaintext passwords.
