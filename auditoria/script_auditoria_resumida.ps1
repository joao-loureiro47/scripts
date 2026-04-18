Write-Host "Auditoria de Segurança do Windows" -ForegroundColor Cyan
Write-Host ""

function Show-Result {
    param(
        [string]$Titulo,
        [bool]$Ok,
        [string]$DetalheOk,
        [string]$DetalheFalha
    )

    Write-Host "[$Titulo]" -ForegroundColor White
    if ($Ok) {
        Write-Host "  Estado: OK - $DetalheOk" -ForegroundColor Green
    } else {
        Write-Host "  Estado: ATENÇÃO - $DetalheFalha" -ForegroundColor Yellow
    }
    Write-Host ""
}

try {
    $wu = (New-Object -ComObject Microsoft.Update.AutoUpdate).Settings
    $autoUpdateEnabled = $wu.NotificationLevel -ne 1  # 1 = nunca verificar
    Show-Result -Titulo "Windows Update" `
        -Ok:$autoUpdateEnabled `
        -DetalheOk "Atualizações automáticas estão ativas ou a ser verificadas." `
        -DetalheFalha "Ativa as atualizações automáticas em Definições > Windows Update."
} catch {
    Write-Host "[Windows Update]" -ForegroundColor White
    Write-Host "  Não foi possível verificar o estado do Windows Update." -ForegroundColor Yellow
    Write-Host ""
}



try {
    $defender = Get-MpComputerStatus -ErrorAction Stop
    $realTime = $defender.RealTimeProtectionEnabled
    Show-Result -Titulo "Windows Defender" `
        -Ok:$realTime `
        -DetalheOk "Proteção em tempo real está ativa." `
        -DetalheFalha "Ativa o Windows Defender ou outro antivírus fiável. Verifica se não está desativado por políticas."
} catch {
    Write-Host "[Windows Defender]" -ForegroundColor White
    Write-Host "  Não foi possível obter o estado do Windows Defender (pode haver outro antivírus instalado)." -ForegroundColor Yellow
    Write-Host ""
}

try {
    $fw = Get-NetFirewallProfile
    $allOn = $fw | Where-Object { $_.Enabled -eq 'True' }
    $ok = ($allOn.Count -eq 3)
    Show-Result -Titulo "Firewall do Windows" `
        -Ok:$ok `
        -DetalheOk "Firewall ativa em Domínio, Privado e Público." `
        -DetalheFalha "Ativa a Firewall em todos os perfis em Painel de Controlo > Sistema e Segurança > Firewall do Windows."
} catch {
    Write-Host "[Firewall]" -ForegroundColor White
    Write-Host "  Não foi possível verificar o estado da Firewall." -ForegroundColor Yellow
    Write-Host ""
}


try {
    $osDrive = Get-BitLockerVolume -MountPoint "C:" -ErrorAction Stop
    $bitlockerOn = $osDrive.ProtectionStatus -eq "On"
    Show-Result -Titulo "BitLocker (Disco C:)" `
        -Ok:$bitlockerOn `
        -DetalheOk "Disco do sistema está encriptado com BitLocker." `
        -DetalheFalha "Considera ativar o BitLocker (se disponível) para proteger os dados em caso de roubo/perda."
} catch {
    Write-Host "[BitLocker]" -ForegroundColor White
    Write-Host "  BitLocker não disponível ou não foi possível verificar (edição do Windows pode não suportar)." -ForegroundColor Yellow
    Write-Host ""
}

try {
    $uac = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
    $uacEnabled = $uac.EnableLUA -eq 1
    Show-Result -Titulo "Controlo de Conta de Utilizador (UAC)" `
        -Ok:$uacEnabled `
        -DetalheOk "UAC está ativo (ajuda a impedir alterações não autorizadas)." `
        -DetalheFalha "Ativa o UAC em Painel de Controlo > Contas de Utilizador > Alterar definições de Controlo de Conta de Utilizador."
} catch {
    Write-Host "[UAC]" -ForegroundColor White
    Write-Host "  Não foi possível verificar o estado do UAC." -ForegroundColor Yellow
    Write-Host ""
}

$servicos = @(
    "WinDefend",   
    "wscsvc",     
    "MpsSvc"      
)

foreach ($s in $servicos) {
    try {
        $svc = Get-Service -Name $s -ErrorAction Stop
        $ok = $svc.Status -eq "Running"
        $nomeAmigavel = switch ($s) {
            "WinDefend" { "Serviço Windows Defender" }
            "wscsvc"    { "Centro de Segurança do Windows" }
            "MpsSvc"    { "Serviço de Firewall do Windows" }
        }
        Show-Result -Titulo $nomeAmigavel `
            -Ok:$ok `
            -DetalheOk "Serviço está em execução." `
            -DetalheFalha "Verifica se o serviço não está desativado em services.msc ou por políticas de grupo."
    } catch {
        Write-Host "[$s]" -ForegroundColor White
        Write-Host "  Não foi possível obter o estado do serviço." -ForegroundColor Yellow
        Write-Host ""
    }
}


try {
    $smb1 = Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -ErrorAction Stop
    $smb1Enabled = $smb1.State -eq "Eabled"
    Show-Result -Titulo "SMBv1" `
        -Ok:(!$smb1Enabled) `
        -DetalheOk "SMBv1 está desativado (recomendado por segurança)." `
        -DetalheFalha "Desativa o SMBv1 (protocolo antigo e inseguro) em 'Ativar ou desativar funcionalidades do Windows'."
} catch {
    Write-Host "[SMBv1]" -ForegroundColor White
    Write-Host "  Não foi possível verificar o estado do SMBv1." -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "Auditoria concluída." -ForegroundColor Cyan
Write-Host "Revê as entradas marcadas como 'ATENÇÃO' e aplica as melhorias nas definições do Windows." -ForegroundColor Cyan
