# Reparo de rede: detecta IP duplicado, renova IP, limpa DNS e reseta a pilha TCP/IP.
# Rode como Administrador. As alteracoes so acontecem apos confirmacao (S/N).
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "=== CONFIGURACAO ATUAL ===" -ForegroundColor Cyan
Get-NetIPConfiguration | Where-Object { $_.IPv4Address } |
  Format-List InterfaceAlias, IPv4Address, IPv4DefaultGateway

Write-Host "=== IP DUPLICADO? ===" -ForegroundColor Cyan
$dup = Get-WinEvent -FilterHashtable @{LogName='System'; Id=4199; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 5
if ($dup) {
  Write-Host "ATENCAO: o Windows registrou CONFLITO DE IP (evento 4199):" -ForegroundColor Yellow
  $dup | ForEach-Object { "{0}  {1}" -f $_.TimeCreated, ($_.Message -split "`n")[0] }
  Write-Host "A mensagem acima mostra o endereco MAC do outro aparelho usando o mesmo IP."
} else { Write-Host "Nenhum conflito de IP registrado nos ultimos 30 dias." -ForegroundColor Green }

Write-Host ""
Write-Host "=== TESTE RAPIDO ===" -ForegroundColor Cyan
$gw = (Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1).IPv4DefaultGateway.NextHop
"Gateway: $gw  Ping: $(if (Test-Connection $gw -Count 2 -Quiet) {'OK'} else {'FALHOU'})"
"Internet (8.8.8.8): $(if (Test-Connection 8.8.8.8 -Count 2 -Quiet) {'OK'} else {'FALHOU'})"
"DNS (google.com): $(if (Resolve-DnsName google.com) {'OK'} else {'FALHOU'})"

Write-Host ""
Write-Host "=== PROXY (proxy errado = 'sem internet' com rede OK) ===" -ForegroundColor Cyan
$proxy = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
"Proxy do navegador ativo: $($proxy.ProxyEnable -eq 1)  Servidor: $($proxy.ProxyServer)"
netsh winhttp show proxy

Write-Host ""
Write-Host "=== ARQUIVO HOSTS (sites bloqueados/redirecionados) ===" -ForegroundColor Cyan
$hosts = Get-Content 'C:\Windows\System32\drivers\etc\hosts' | Where-Object { $_ -match '^\s*[\d]' }
if ($hosts) { $hosts } else { Write-Host "Hosts limpo (so comentarios)." }

Write-Host ""
$r = Read-Host "Aplicar o reparo? (renova IP via DHCP, limpa DNS, reseta Winsock e pilha TCP/IP, desliga proxy, reinicia o adaptador - pede reiniciar) [S/N]"
if ($r -match '^[Ss]') {
  ipconfig /release | Out-Null
  ipconfig /renew | Out-Null
  ipconfig /flushdns | Out-Null
  netsh winsock reset | Out-Null
  netsh int ip reset | Out-Null
  netsh winhttp reset proxy | Out-Null
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -Name ProxyEnable -Value 0
  Get-NetAdapter | Where-Object Status -eq 'Up' | Restart-NetAdapter -Confirm:$false
  Write-Host "Reparo aplicado. REINICIE o computador para concluir o reset da pilha de rede." -ForegroundColor Green
  Write-Host "Se o IP for FIXO (manual) e o conflito voltar, troque o ultimo numero do IP nas configuracoes do adaptador."
  Write-Host "Se um site especifico continua abrindo errado, revise o arquivo hosts acima (malware costuma mexer nele)."
} else { Write-Host "Nada foi alterado." }
