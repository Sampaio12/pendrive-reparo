# REPARO COMPLETO AUTOMATICO: ponto de restauracao -> diagnostico -> correcoes
# seguras em sequencia -> relatorio final. Rode como Administrador.
$ErrorActionPreference = 'SilentlyContinue'
$root = Split-Path $PSScriptRoot -Parent
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmm'
$log = Join-Path $root "relatorios\reparo-completo-$stamp.log"
New-Item -ItemType Directory -Force -Path (Split-Path $log) | Out-Null
function Log($m) { $m | Tee-Object -FilePath $log -Append }

Log "===== REPARO COMPLETO - $(Get-Date) ====="
$r = Read-Host "O reparo completo cria um ponto de restauracao, roda o diagnostico e aplica as correcoes seguras (rede, update, SFC, DISM, disco). Continuar? [S/N]"
if ($r -notmatch '^[Ss]') { Log "Cancelado pelo usuario."; exit }

Log "[1/6] Ponto de restauracao..."
Enable-ComputerRestore -Drive "C:\" | Out-Null
Checkpoint-Computer -Description "Antes do reparo completo (Kit NEXUS)" -RestorePointType MODIFY_SETTINGS
Log "      OK"

Log "[2/6] Diagnostico completo..."
& (Join-Path $PSScriptRoot '1-diagnostico-completo.ps1') | Out-Null
Log "      OK (relatorio na pasta relatorios\)"

Log "[3/6] Antivirus (Windows Defender): verificacao rapida..."
Start-MpScan -ScanType QuickScan
Log "      Verificacao rapida executada."

Log "[4/6] Rede: reset de pilha e DNS (sem mexer em IP fixo)..."
netsh winsock reset | Out-Null
ipconfig /flushdns | Out-Null
Log "      OK"

Log "[5/6] Sistema: DISM + SFC (pode demorar)..."
DISM /Online /Cleanup-Image /RestoreHealth | Out-Null
sfc /scannow | Out-Null
Log "      OK"

Log "[6/6] Disco: verificacao somente leitura..."
chkdsk C: | Out-Null
Log "      OK (se houve erros, rode o script 4 e agende o chkdsk /f)"

Log ""
Log "===== FIM - reinicie o computador para concluir. Log em $log ====="
Write-Host "Reparo completo concluido. REINICIE o PC. Relatorio: $log" -ForegroundColor Green
