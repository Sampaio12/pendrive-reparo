# Analise de tela azul (BSOD): minidumps, eventos criticos e drivers recentes.
# Rode como Administrador.
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "=== MINIDUMPS (ultimas telas azuis) ===" -ForegroundColor Cyan
$dumps = Get-ChildItem 'C:\Windows\Minidump' | Sort-Object LastWriteTime -Descending
if ($dumps) { $dumps | Select-Object -First 10 Name, LastWriteTime | Format-Table -AutoSize }
else { Write-Host "Nenhum minidump encontrado (ou sem permissao - rode como Administrador)." }

Write-Host "=== CODIGOS DAS ULTIMAS TELAS AZUIS (BugCheck) ===" -ForegroundColor Cyan
Get-WinEvent -FilterHashtable @{LogName='System'; Id=1001; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 10 |
  ForEach-Object { "{0}  ->  {1}" -f $_.TimeCreated, ($_.Message -split "`n")[0] }
Write-Host ""
Write-Host "Codigos comuns: 0x1A/0x3B/0x50 = memoria RAM ou driver | 0x124 = hardware/CPU | 0x7A/0x77 = disco | 0xD1/0xA = driver | 0xEF/0xF4 = disco ou sistema corrompido"
Write-Host ""
Write-Host "=== DESLIGAMENTOS INESPERADOS (Kernel-Power 41) ===" -ForegroundColor Cyan
Get-WinEvent -FilterHashtable @{LogName='System'; Id=41; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 5 |
  Select-Object TimeCreated | Format-Table -AutoSize
Write-Host "=== DRIVERS INSTALADOS/ATUALIZADOS NOS ULTIMOS 30 DIAS ===" -ForegroundColor Cyan
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-UserPnp'; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 15 |
  ForEach-Object { "{0}  {1}" -f $_.TimeCreated, ($_.Message -split "`n")[0] }
Write-Host ""
Write-Host "Conclusao pratica: se a tela azul comecou depois de um driver novo, reverta esse driver."
Write-Host "Se os codigos variam muito, suspeite de RAM (rode o MemTest86 do pen drive) ou de disco (rode o 4-reparar-sistema.bat)."
