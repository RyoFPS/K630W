$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$deps = Join-Path $root '.tools'
New-Item -ItemType Directory -Force $deps | Out-Null
foreach ($item in @(
    @{Repo='evilC/AutoHotInterception'; Tag='v0.9.2'; Asset='AutoHotInterception.zip'; Folder='ahi'},
    @{Repo='oblitum/Interception'; Tag='v1.0.1'; Asset='Interception.zip'; Folder='interception'},
    @{Repo='AutoHotkey/AutoHotkey'; Tag='v2.0.33'; Asset='AutoHotkey_2.0.33.zip'; Folder='ahk'},
    @{Repo='AutoHotkey/Ahk2Exe'; Tag='Ahk2Exe1.1.37.02a2'; Asset='Ahk2Exe1.1.37.02a2.zip'; Folder='compiler'}
)) {
    $zip = Join-Path $deps $item.Asset
    if (!(Test-Path $zip)) { Invoke-WebRequest -UseBasicParsing "https://github.com/$($item.Repo)/releases/download/$($item.Tag)/$($item.Asset)" -OutFile $zip }
    Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $deps $item.Folder) -Force
    Write-Output "$($item.Repo) $($item.Tag) $($item.Asset)"
}
