param([ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version = '0.1.0')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$compiler = Join-Path $root '.tools/inno/ISCC.exe'
if (!(Test-Path $compiler)) { throw 'Run tools/setup-installer.ps1 first.' }
Copy-Item 'README.md' 'dist/README.md' -Force
& $compiler "/DAppVersion=$Version" 'installer/K630W.iss'
if ($LASTEXITCODE -ne 0) { throw "Installer compile failed: $LASTEXITCODE" }
$setup = Join-Path $root "release/K630W-Remap-Setup-$Version-x64.exe"
$hash = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText((Join-Path $root 'release/SHA256SUMS.txt'), "$hash  $([IO.Path]::GetFileName($setup))`n", (New-Object Text.UTF8Encoding($false)))
Get-Item $setup | Select-Object FullName,Length
