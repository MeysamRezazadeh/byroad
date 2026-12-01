# Builds dist/byroad-<version>.zip from the extension folder, ready for the Chrome Web Store.
# Run from anywhere:  ./tools/pack.ps1

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$ext = Join-Path $root 'extension'
$version = (Get-Content (Join-Path $ext 'manifest.json') -Raw | ConvertFrom-Json).version
$dist = Join-Path $root 'dist'
$zip = Join-Path $dist "byroad-$version.zip"

New-Item -ItemType Directory -Force $dist | Out-Null
if (Test-Path $zip) { Remove-Item $zip -Force -Confirm:$false }

# Windows' own tar (built into Windows 10+) writes forward-slash paths, which the Web Store
# expects. Use it explicitly so Git Bash's tar on PATH can't take its place.
$tar = Join-Path $env:SystemRoot 'System32\tar.exe'
if (-not (Test-Path $tar)) { $tar = 'tar' }

Push-Location $ext
try { & $tar -a -c -f $zip * } finally { Pop-Location }
if ($LASTEXITCODE -ne 0) { throw "tar failed with exit code $LASTEXITCODE" }

Write-Host "Created $zip"
& $tar -t -f $zip
