# Repara o Windows Update: cria ponto de restauracao, reseta os componentes
# (SoftwareDistribution e catroot2 sao renomeados, nao apagados) e reinicia os servicos.
# Rode como Administrador.
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "Criando ponto de restauracao..." -ForegroundColor Cyan
Enable-ComputerRestore -Drive "C:\" | Out-Null
Checkpoint-Computer -Description "Antes do reparo do Windows Update (Kit NEXUS)" -RestorePointType MODIFY_SETTINGS

$r = Read-Host "Resetar os componentes do Windows Update agora? [S/N]"
if ($r -notmatch '^[Ss]') { Write-Host "Nada foi alterado."; exit }

Stop-Service wuauserv, bits, cryptsvc, msiserver -Force
Rename-Item "C:\Windows\SoftwareDistribution" "SoftwareDistribution.bak" -Force
Rename-Item "C:\Windows\System32\catroot2" "catroot2.bak" -Force
Start-Service cryptsvc, bits, wuauserv
Write-Host ""
Write-Host "Componentes resetados. Abra Configuracoes > Windows Update e clique em" -ForegroundColor Green
Write-Host "'Verificar atualizacoes'. As pastas .bak guardam o historico antigo por seguranca."
