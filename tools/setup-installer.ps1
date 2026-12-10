$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$innoRoot = Join-Path $root '.tools/inno'
if (Test-Path "$innoRoot/ISCC.exe") { Write-Output "$innoRoot/ISCC.exe"; exit 0 }
$metadata = & gh api repos/jrsoftware/issrc/releases/tags/is-7_1_1 | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Cannot fetch official Inno Setup release metadata.' }
$asset = $metadata.assets | Where-Object name -EQ 'innosetup-7.1.1-x64.exe' | Select-Object -First 1
if (!$asset -or !$asset.digest) { throw 'Official installer or SHA256 digest missing.' }
$download = Join-Path $root '.tools/innosetup-7.1.1-x64.exe'
Invoke-WebRequest -UseBasicParsing $asset.browser_download_url -OutFile $download
$expected = $asset.digest -replace '^sha256:', ''
if ((Get-FileHash $download -Algorithm SHA256).Hash -ne $expected) { throw 'Compiler installer SHA256 mismatch.' }
$signature = Get-AuthenticodeSignature $download
if ($signature.Status -ne 'Valid') { throw "Invalid compiler installer signature: $($signature.Status)" }
$arguments = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /CURRENTUSER /NOICONS /DIR="' + $innoRoot + '"'
$p = Start-Process $download -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
if ($p.ExitCode -ne 0 -or !(Test-Path "$innoRoot/ISCC.exe")) { throw "Compiler setup failed: $($p.ExitCode)" }
Write-Output "Inno Setup 7.1.1 ready: $innoRoot/ISCC.exe"
