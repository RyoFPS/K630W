param([ValidateSet('install','uninstall')][string]$Action = 'install')
$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -Action ' + $Action
    $p = Start-Process powershell.exe -ArgumentList $arguments -Verb RunAs -WindowStyle Hidden -PassThru -Wait
    exit $p.ExitCode
}
$installer = Join-Path $PSScriptRoot 'install-interception.exe'
$log = Join-Path $PSScriptRoot ($Action + '.log')
& $installer "/$Action" 2>&1 | Tee-Object -FilePath $log
Write-Output 'Restart Windows diperlukan. Restart tidak dilakukan otomatis.'
exit $LASTEXITCODE
