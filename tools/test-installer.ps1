param([ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version = '0.1.0')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$setup = Join-Path $root "release/K630W-Remap-Setup-$Version-x64.exe"
$target = Join-Path $root '.tools/installer-test/app'
$appId = '{852C7781-EDEB-47A9-85CB-2921C2FEC5CD}_is1'
$uninstallKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$appId"
if (Test-Path $uninstallKey) { throw 'An installed copy already exists. Refusing to overwrite its uninstall registration during test.' }
foreach ($entry in @(@{Name='profiles.ini'; Value='profile-preservation-sentinel'}, @{Name='settings.ini'; Value='settings-preservation-sentinel'})) {
    $sentinel = Join-Path $target $entry.Name
    if (Test-Path $sentinel) {
        if ((Get-Content -LiteralPath $sentinel -Raw) -ne $entry.Value) { throw "Test folder contains non-test user data: $sentinel" }
        Remove-Item -LiteralPath $sentinel
    }
}
function Install-TestCopy {
    $log = Join-Path $root '.tools/installer-test/setup.log'
    $arguments = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /NOICONS /TASKS="" /DIR="' + $target + '" /LOG="' + $log + '"'
    $p = Start-Process $setup -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
    if ($p.ExitCode -ne 0) { throw "Install failed: $($p.ExitCode)" }
}
New-Item -ItemType Directory -Force (Split-Path $target -Parent) | Out-Null
try {
    Install-TestCopy
    foreach ($file in @('K630W Remap.exe','Lib/AutoHotInterception.dll','Lib/x64/interception.dll','driver/install-interception.exe','driver/Manage-Driver.ps1','licenses/AutoHotkey.txt','unins000.exe')) {
        if (!(Test-Path (Join-Path $target $file))) { throw "Missing payload: $file" }
    }
    if ((Test-Path "$target/profiles.ini") -or (Test-Path "$target/settings.ini")) { throw 'User-specific configuration leaked into installer.' }
    if (!(Test-Path $uninstallKey)) { throw 'Uninstaller registration missing.' }
    if ((Get-FileHash "$target/K630W Remap.exe").Hash -ne (Get-FileHash "$root/dist/K630W Remap.exe").Hash) { throw 'Application payload hash mismatch.' }
    Write-Output 'PASS clean per-user install, payload hashes, no bundled user config, uninstall registration'
    $out = Join-Path $root '.tools/installer-test/smoke.stdout'
    $err = Join-Path $root '.tools/installer-test/smoke.stderr'
    $p = Start-Process "$target/K630W Remap.exe" -ArgumentList '/smoke' -WindowStyle Hidden -PassThru -Wait -RedirectStandardOutput $out -RedirectStandardError $err
    if ($p.ExitCode -ne 0 -or [string](Get-Content $out -Raw) -notmatch 'PASS executable smoke') { throw 'Installed application smoke failed.' }
    Write-Output 'PASS installed executable smoke'
    [IO.File]::WriteAllText("$target/profiles.ini", 'profile-preservation-sentinel')
    [IO.File]::WriteAllText("$target/settings.ini", 'settings-preservation-sentinel')
    Install-TestCopy
    if ((Get-Content "$target/profiles.ini" -Raw) -ne 'profile-preservation-sentinel' -or (Get-Content "$target/settings.ini" -Raw) -ne 'settings-preservation-sentinel') { throw 'Upgrade overwrote user config.' }
    Write-Output 'PASS upgrade preserves profiles and keyboard settings'
} finally {
    $uninstaller = Join-Path $target 'unins000.exe'
    if (Test-Path $uninstaller) {
        $p = Start-Process $uninstaller -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -WindowStyle Hidden -PassThru -Wait
        if ($p.ExitCode -ne 0) { throw "Uninstall failed: $($p.ExitCode)" }
    }
}
if ((Test-Path "$target/K630W Remap.exe") -or (Test-Path $uninstallKey)) { throw 'Uninstall left installed app or registration.' }
if ((Get-Content "$target/profiles.ini" -Raw) -ne 'profile-preservation-sentinel' -or (Get-Content "$target/settings.ini" -Raw) -ne 'settings-preservation-sentinel') { throw 'Uninstall removed user settings.' }
Write-Output 'PASS uninstall removes application and keeps user settings'
