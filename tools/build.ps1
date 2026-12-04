$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$lib = Join-Path $root 'src/Lib'
New-Item -ItemType Directory -Force $lib, "$lib/x64", "$lib/x86", 'dist', 'dist/driver', 'dist/licenses' | Out-Null
Copy-Item 'README.md' 'dist/README.md' -Force
Copy-Item '.tools/ahi/AHK v2/Lib/AutoHotInterception.ahk', '.tools/ahi/AHK v2/Lib/CLR.ahk' $lib -Force
Copy-Item '.tools/ahi/Common/Lib/AutoHotInterception.dll' $lib -Force
Copy-Item '.tools/interception/Interception/library/x64/interception.dll' "$lib/x64" -Force
Copy-Item '.tools/interception/Interception/library/x86/interception.dll' "$lib/x86" -Force
Copy-Item '.tools/interception/Interception/command line installer/install-interception.exe' 'dist/driver' -Force
Copy-Item '.tools/interception/Interception/licenses/non-commercial-usage/LGPL 3.0.txt' 'dist/licenses/Interception-LGPL.txt' -Force
Get-ChildItem '.tools/ahi' -Recurse -File | Where-Object Name -Match '^LICENSE' | Select-Object -First 1 | Copy-Item -Destination 'dist/licenses/AutoHotInterception.txt' -Force
Get-ChildItem '.tools/ahk' -File | Where-Object Name -Match '^license' | Select-Object -First 1 | Copy-Item -Destination 'dist/licenses/AutoHotkey.txt' -Force
Push-Location src
try {
    $compiler = Join-Path $root '.tools/compiler/Ahk2Exe.exe'
    $base = Join-Path $root '.tools/ahk/AutoHotkey64.exe'
    $out = Join-Path $root 'dist/K630W Remap.exe'
    $process = Start-Process -FilePath $compiler -ArgumentList @('/in', 'Main.ahk', '/out', ('"' + $out + '"'), '/base', ('"' + $base + '"'), '/compress', '0', '/silent', 'verbose') -PassThru -Wait -WindowStyle Hidden
    if ($process.ExitCode -ne 0) { throw "Compiler failed: $($process.ExitCode)" }
    Get-Item $out | Select-Object FullName,Length
} finally { Pop-Location }
