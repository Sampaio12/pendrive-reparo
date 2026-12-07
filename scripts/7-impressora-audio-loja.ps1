# Correcoes rapidas: impressora (spooler), audio, Microsoft Store e relogio.
# Rode como Administrador.
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "=== IMPRESSORA: reiniciando o spooler e limpando a fila ===" -ForegroundColor Cyan
Stop-Service spooler -Force
Get-ChildItem "C:\Windows\System32\spool\PRINTERS" -Force | Remove-Item -Force
Start-Service spooler
Write-Host "Fila limpa e spooler reiniciado."

Write-Host ""
Write-Host "=== AUDIO: reiniciando o servico de audio ===" -ForegroundColor Cyan
Restart-Service Audiosrv -Force
Write-Host "Servico de audio reiniciado. Se continuar sem som, confira o dispositivo padrao de saida."

Write-Host ""
Write-Host "=== RELOGIO: sincronizando a hora (hora errada quebra sites HTTPS e login) ===" -ForegroundColor Cyan
Set-Service w32time -StartupType Automatic
Start-Service w32time
w32tm /resync /force
Get-Date

Write-Host ""
$r = Read-Host "A Loja do Windows esta com problema? Resetar o cache dela (wsreset)? [S/N]"
if ($r -match '^[Ss]') { Start-Process wsreset.exe; Write-Host "wsreset iniciado - a Loja vai abrir sozinha ao terminar." }
Write-Host ""
Write-Host "Correcoes aplicadas." -ForegroundColor Green
