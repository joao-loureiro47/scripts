$Log = "Auditoria_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss').log"

Write-Output "Iniciando auditoria de segurança..." | Tee-Object -FilePath $Log
Write-Output "Data: $(Get-Date)" | Tee-Object -FilePath $Log -Append
Write-Output "Sistema: $((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-CimInstance Win32_OperatingSystem).OSArchitecture)" | Tee-Object -FilePath $Log -Append
Write-Output "----------------------------------------" | Tee-Object -FilePath $Log -Append

Write-Output "`n[1] Processos em execução (mais CPU)" | Tee-Object -FilePath $Log -Append
Get-Process | Sort-Object CPU -Descending | Select-Object -First 25 | Tee-Object -FilePath $Log -Append

Write-Output "`n[2] Processos em execução (mais memória)" | Tee-Object -FilePath $Log -Append
Get-Process | Sort-Object WS -Descending | Select-Object -First 25 | Tee-Object -FilePath $Log -Append

Write-Output "`n[3] Conexões de rede ativas" | Tee-Object -FilePath $Log -Append
Get-NetTCPConnection | Tee-Object -FilePath $Log -Append

Write-Output "`n[4] Serviços ativos" | Tee-Object -FilePath $Log -Append
Get-Service | Where-Object {$_.Status -eq 'Running'} | Tee-Object -FilePath $Log -Append

Write-Output "`n[5] Tarefas agendadas" | Tee-Object -FilePath $Log -Append
Get-ScheduledTask | Tee-Object -FilePath $Log -Append

Write-Output "`n[6] Usuários do sistema" | Tee-Object -FilePath $Log -Append
Get-LocalUser | Select-Object Name, Enabled | Tee-Object -FilePath $Log -Append

Write-Output "`n[7] Grupos com privilégios administrativos" | Tee-Object -FilePath $Log -Append
Get-LocalGroupMember Administrators | Tee-Object -FilePath $Log -Append

Write-Output "`n[8] Histórico de logins (últimos eventos de logon)" | Tee-Object -FilePath $Log -Append
Get-WinEvent -LogName Security | Where-Object {$_.Id -eq 4624} | Select-Object -First 20 | Tee-Object -FilePath $Log -Append

Write-Output "`n[9] Programas instalados recentemente" | Tee-Object -FilePath $Log -Append
Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* |
Select-Object DisplayName, InstallDate | Sort-Object InstallDate -Descending | Select-Object -First 20 | Tee-Object -FilePath $Log -Append

Write-Output "`n[10] Arquivos executáveis suspeitos em %TEMP%" | Tee-Object -FilePath $Log -Append
Get-ChildItem $env:TEMP -Recurse -ErrorAction SilentlyContinue | Where-Object {$_.Extension -match "exe|bat|ps1"} | Tee-Object -FilePath $Log -Append

Write-Output "`n[11] Estado do antivírus/Windows Defender" | Tee-Object -FilePath $Log -Append
Get-MpComputerStatus | Select-Object AMServiceEnabled, AntispywareEnabled, AntivirusEnabled, RealTimeProtectionEnabled | Tee-Object -FilePath $Log -Append

Write-Output "`nAuditoria concluída." | Tee-Object -FilePath $Log -Append
Write-Output "Arquivo gerado: $Log"