<#
.SYNOPSIS
  Downloads the pinned PocketBase release for Windows into backend/bin/.

.DESCRIPTION
  Fetches pocketbase_<version>_windows_amd64.zip and checksums.txt from the
  official GitHub releases page, checks the SHA-256 checksum, and unpacks
  pocketbase.exe into backend/bin/ (gitignored). Does nothing if that version
  is already there, unless -Force is given.

  Keep $Version in step with PB_VERSION in backend/docker/Dockerfile
  (a backend test checks this).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File backend\scripts\get-pocketbase.ps1
#>
[CmdletBinding()]
param(
  [string]$Version = '0.40.6',
  [switch]$Force
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue' # much faster downloads in PowerShell 5.1
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$backend = Split-Path -Parent $PSScriptRoot
$binDir = Join-Path $backend 'bin'
$exe = Join-Path $binDir 'pocketbase.exe'

if ((Test-Path $exe) -and -not $Force) {
  $installed = (& $exe --version) -join ' '
  if ($installed -match [regex]::Escape($Version)) {
    Write-Host "PocketBase $Version is already in $binDir."
    return
  }
  Write-Host "Found '$installed'; replacing it with $Version."
}

$zipName = "pocketbase_${Version}_windows_amd64.zip"
$baseUrl = "https://github.com/pocketbase/pocketbase/releases/download/v$Version"
$work = Join-Path ([IO.Path]::GetTempPath()) ("pocketbase-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null

try {
  $zip = Join-Path $work $zipName
  $sums = Join-Path $work 'checksums.txt'
  Write-Host "Downloading $zipName ..."
  Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/$zipName" -OutFile $zip
  Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/checksums.txt" -OutFile $sums

  $line = Get-Content $sums | Where-Object { $_ -match "\s$([regex]::Escape($zipName))$" }
  if (-not $line) { throw "checksums.txt has no entry for $zipName." }
  $expected = ($line -split '\s+')[0].ToLowerInvariant()
  $actual = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLowerInvariant()
  if ($expected -ne $actual) {
    throw "Checksum mismatch for $zipName (expected $expected, got $actual)."
  }
  Write-Host 'Checksum OK.'

  $unpacked = Join-Path $work 'unpacked'
  Expand-Archive -Path $zip -DestinationPath $unpacked
  New-Item -ItemType Directory -Force -Path $binDir | Out-Null
  Copy-Item (Join-Path $unpacked 'pocketbase.exe') $exe -Force
  Write-Host "Installed: $((& $exe --version) -join ' ') -> $exe"
}
finally {
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
