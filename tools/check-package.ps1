$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root '.tools/diagnose.stdout'
$err = Join-Path $root '.tools/diagnose.stderr'
$p = Start-Process (Join-Path $root 'dist/K630W Remap.exe') -ArgumentList '/diagnose' -PassThru -Wait -WindowStyle Hidden -RedirectStandardOutput $out -RedirectStandardError $err
Get-Content $out, $err
if ($p.ExitCode -ne 0 -or (Get-Content $out -Raw) -notmatch 'PASS DLL load') { throw 'DLL diagnostic failed' }
Get-ChildItem (Join-Path $root 'dist/Lib') -Recurse -File | Select-Object Name,Length
