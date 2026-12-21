$ErrorActionPreference = 'Stop'
$winlogon = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
Set-ItemProperty $winlogon AutoAdminLogon '0'
Remove-ItemProperty $winlogon DefaultPassword -ErrorAction SilentlyContinue

Enable-PSRemoting -Force -SkipNetworkProfileCheck

# Packer connects over the QEMU host's loopback port during the build.
$cert = New-SelfSignedCertificate -DnsName $env:COMPUTERNAME -CertStoreLocation Cert:\LocalMachine\My
New-Item WSMan:\localhost\Listener -Transport HTTPS -Address * -CertificateThumbprint $cert.Thumbprint -Force
New-NetFirewallRule -Name PackerWinRM -DisplayName 'Packer WinRM' -LocalPort 5986 -Protocol TCP -RemoteAddress 10.0.2.2 -Action Allow
