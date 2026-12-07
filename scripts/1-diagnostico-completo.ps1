# Diagnostico completo da maquina - gera relatorio em ..\relatorios\
# Rode como Administrador.
$ErrorActionPreference = 'SilentlyContinue'
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmm'
$dir = Join-Path (Split-Path $PSScriptRoot -Parent) "relatorios\diagnostico-$stamp"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
function Save($name, $block) { & $block | Out-File -Encoding utf8 (Join-Path $dir $name) }

Save '01-sistema.txt' {
  Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsBuildNumber, CsManufacturer, CsModel, CsTotalPhysicalMemory, BiosReleaseDate
  "Processador:"; Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, MaxClockSpeed
}
Save '02-disco.txt' {
  Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, @{n='TamanhoGB';e={[math]::Round($_.Size/1GB)}}
  Get-Volume | Select-Object DriveLetter, FileSystemLabel, FileSystem, @{n='LivreGB';e={[math]::Round($_.SizeRemaining/1GB)}}, @{n='TotalGB';e={[math]::Round($_.Size/1GB)}}, HealthStatus
}
Save '03-memoria-processos.txt' {
  $os = Get-CimInstance Win32_OperatingSystem
  "Memoria total (GB): {0}  Livre (GB): {1}" -f [math]::Round($os.TotalVisibleMemorySize/1MB,1), [math]::Round($os.FreePhysicalMemory/1MB,1)
  "Top 10 processos por memoria:"; Get-Process | Sort-Object WS -Descending | Select-Object -First 10 Name, @{n='MB';e={[math]::Round($_.WS/1MB)}}, CPU
}
Save '04-rede.txt' {
  Get-NetIPConfiguration | Format-List InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
  Get-NetAdapter | Select-Object Name, Status, LinkSpeed, MacAddress
}
Save '05-erros-criticos-7dias.txt' {
  Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2; StartTime=(Get-Date).AddDays(-7)} -MaxEvents 60 |
    Select-Object TimeCreated, Id, ProviderName, Message | Format-List
}
Save '06-tela-azul.txt' {
  "Minidumps (caixa-preta das telas azuis):"
  Get-ChildItem 'C:\Windows\Minidump' | Select-Object Name, LastWriteTime, Length
  "Eventos BugCheck (1001) / Kernel-Power (41):"
  Get-WinEvent -FilterHashtable @{LogName='System'; Id=1001,41; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 20 |
    Select-Object TimeCreated, Id, Message | Format-List
}
Save '07-hardware-e-drivers.txt' {
  "Erros de hardware (WHEA - CPU/RAM/PCIe):"
  Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-WHEA-Logger'; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 15 |
    Select-Object TimeCreated, Id, Message | Format-List
  "Resultado do ultimo Diagnostico de Memoria do Windows:"
  Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-MemoryDiagnostics-Results'; StartTime=(Get-Date).AddDays(-90)} -MaxEvents 3 |
    Select-Object TimeCreated, Message | Format-List
  "Dispositivos com erro (driver faltando/quebrado):"
  Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -ne 0 } |
    Select-Object Name, ConfigManagerErrorCode
  "Erros de disco (Ntfs/disk, ultimos 30 dias):"
  Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='disk','Ntfs'; Level=1,2,3; StartTime=(Get-Date).AddDays(-30)} -MaxEvents 15 |
    Select-Object TimeCreated, Id, ProviderName, Message | Format-List
}
Save '08-seguranca-e-update.txt' {
  "Windows Defender:"
  Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated, QuickScanEndTime
  "Ultimas ameacas detectadas:"
  Get-MpThreatDetection | Select-Object -First 10 InitialDetectionTime, ThreatName, ActionSuccess
  "Windows Update - ultimas instalacoes:"
  Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10 HotFixID, Description, InstalledOn
  "Reinicializacao pendente (update travado): {0}" -f (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending')
}
Save '09-inicializacao.txt' {
  "Programas que abrem com o Windows:"
  Get-CimInstance Win32_StartupCommand | Select-Object Name, Location
  "Servicos automaticos parados (possivel problema):"
  Get-Service | Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' } | Select-Object Name, DisplayName, Status
  "Ultima inicializacao: {0}" -f (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
}
Write-Host ""
Write-Host "Diagnostico concluido. Relatorio em: $dir" -ForegroundColor Green
Write-Host "Proximo passo: rode o script especifico do problema (2-tela-azul, 3-rede, 4-sistema)."
