$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
foreach ($test in @('tests/socd.test.ahk', 'tests/settings.test.ahk', 'tests/number.test.ahk', 'tests/viewer.test.ahk')) {
    $stdout = Join-Path $root '.tools/test.stdout'
    $stderr = Join-Path $root '.tools/test.stderr'
    $p = Start-Process '.tools/ahk/AutoHotkey64.exe' -ArgumentList '/ErrorStdOut', $test -PassThru -Wait -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    Get-Content $stdout, $stderr
    if ($p.ExitCode -ne 0) { throw "Failed: $test" }
}
$out = Join-Path $root '.tools/smoke.stdout'
$err = Join-Path $root '.tools/smoke.stderr'
$exe = Join-Path $root 'dist/K630W Remap.exe'
$p = Start-Process $exe -ArgumentList '/smoke' -PassThru -Wait -WindowStyle Hidden -RedirectStandardOutput $out -RedirectStandardError $err
Get-Content $out, $err
if ($p.ExitCode -ne 0 -or (Get-Content $out -Raw) -notmatch 'PASS executable smoke') { throw 'EXE smoke failed' }
Get-FileHash $exe -Algorithm SHA256 | Select-Object Hash,Path
Get-Content 'dist/driver/install.log' -ErrorAction SilentlyContinue
Get-Item "$env:windir/System32/drivers/keyboard.sys" -ErrorAction SilentlyContinue | Select-Object FullName,Length
Get-PnpDevice -Class Keyboard -PresentOnly | Select-Object Status,FriendlyName,InstanceId
