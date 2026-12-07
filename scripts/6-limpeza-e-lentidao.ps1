# Lentidao: mostra os maiores consumidores de espaco, os programas que abrem
# com o Windows e limpa arquivos temporarios (com confirmacao).
# Rode como Administrador.
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "=== PROGRAMAS QUE INICIAM COM O WINDOWS (peso na inicializacao) ===" -ForegroundColor Cyan
Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, Location | Format-Table -AutoSize -Wrap
Write-Host "Dica: desative os desnecessarios em Gerenciador de Tarefas > Inicializar (nao apague nada aqui)."

Write-Host ""
Write-Host "=== MAIORES PASTAS DO DISCO C: ===" -ForegroundColor Cyan
Get-ChildItem C:\ -Directory | ForEach-Object {
  $s = (Get-ChildItem $_.FullName -Recurse -File | Measure-Object Length -Sum).Sum
  [pscustomobject]@{ Pasta = $_.FullName; GB = [math]::Round($s / 1GB, 2) }
} | Sort-Object GB -Descending | Select-Object -First 10 | Format-Table -AutoSize

Write-Host ""
$temp = @($env:TEMP, "C:\Windows\Temp", "C:\Windows\SoftwareDistribution\Download")
$antes = 0; foreach ($p in $temp) { $antes += (Get-ChildItem $p -Recurse -File | Measure-Object Length -Sum).Sum }
Write-Host ("Arquivos temporarios ocupam ~{0} GB." -f [math]::Round($antes / 1GB, 2))
$r = Read-Host "Limpar os temporarios agora? (programas abertos podem recriar alguns) [S/N]"
if ($r -match '^[Ss]') {
  foreach ($p in $temp) { Get-ChildItem $p -Recurse -Force | Remove-Item -Recurse -Force }
  Clear-RecycleBin -Force
  Write-Host "Limpeza concluida (lixeira esvaziada tambem)." -ForegroundColor Green
} else { Write-Host "Nada foi apagado." }

Write-Host ""
Write-Host "=== SAUDE RAPIDA ===" -ForegroundColor Cyan
$os = Get-CimInstance Win32_OperatingSystem
"Ligado ha: {0}" -f ((Get-Date) - $os.LastBootUpTime)
"RAM livre: {0} GB de {1} GB" -f [math]::Round($os.FreePhysicalMemory/1MB,1), [math]::Round($os.TotalVisibleMemorySize/1MB,1)
Get-PhysicalDisk | Select-Object FriendlyName, HealthStatus, MediaType | Format-Table -AutoSize
