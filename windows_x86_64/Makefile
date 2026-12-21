.PHONY: up box
.DELETE_ON_ERROR:

up: .venv/.ready .build/windows.box .build/OVMF_VARS.fd
	vagrant up --provider=libvirt

box: .build/windows.box

.venv/.ready: Makefile
	test -x .venv/bin/python || uv venv --python 3.12
	uv pip install --python .venv/bin/python ansible-core==2.21.2 pywinrm==0.5.0
	.venv/bin/ansible-galaxy collection install ansible.windows:3.7.0 -p .venv/collections
	touch $@

.build/winrm_password:
	test ! -f .build/windows.box || { echo 'Restore the matching .build/winrm_password' >&2; exit 1; }
	install -d -m 700 .build
	umask 077 && { printf 'Xb7'; openssl rand -hex 24; } > $@

.build/windows.box: | .build/winrm_password
	test -f windows.iso || { echo 'Place the Windows 11 x64 ISO at windows.iso' >&2; exit 1; }
	install -d -m 700 .build/tmp
	packer init windows.pkr.hcl
	umask 077 && TMPDIR="$(CURDIR)/.build/tmp" PACKER_CACHE_DIR="$(CURDIR)/.build/cache" packer build windows.pkr.hcl

.build/OVMF_VARS.fd: | .build/windows.box
	cp /usr/share/OVMF/OVMF_VARS_4M.ms.fd $@
