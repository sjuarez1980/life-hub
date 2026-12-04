<#
.SYNOPSIS
  Puts the two files the web app's local database needs into web/.

.DESCRIPTION
  - web/sqlite3.wasm: SQLite compiled to WebAssembly, downloaded from the
    sqlite3.dart release that matches the sqlite3 package in pubspec.yaml,
    and checked against a pinned SHA-256.
  - web/drift_worker.js: the database worker, compiled from
    web/drift_worker.dart with `dart compile js`.

  Both files are committed, so `flutter build web` works without running
  this. Run it again after upgrading the drift or sqlite3 packages (and
  update $Sqlite3Version and $Sqlite3WasmSha256 below to match).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\build-web-assets.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Sqlite3Version = '3.9.2'
$Sqlite3WasmSha256 = 'e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9'

$root = Split-Path -Parent $PSScriptRoot
$web = Join-Path $root 'web'
$wasm = Join-Path $web 'sqlite3.wasm'

function Get-Sha256($path) { (Get-FileHash -Algorithm SHA256 $path).Hash.ToLowerInvariant() }

if ((Test-Path $wasm) -and (Get-Sha256 $wasm) -eq $Sqlite3WasmSha256) {
  Write-Host "sqlite3.wasm $Sqlite3Version is already in place."
}
else {
  $url = "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-$Sqlite3Version/sqlite3.wasm"
  $tmp = Join-Path ([IO.Path]::GetTempPath()) "sqlite3-$([guid]::NewGuid()).wasm"
  Write-Host "Downloading $url"
  Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp
  $actual = Get-Sha256 $tmp
  if ($actual -ne $Sqlite3WasmSha256) {
    Remove-Item $tmp
    throw "sqlite3.wasm checksum mismatch: expected $Sqlite3WasmSha256, got $actual."
  }
  Move-Item -Force $tmp $wasm
  Write-Host 'sqlite3.wasm downloaded and verified.'
}

Push-Location $root
try {
  & dart compile js -O4 -o web/drift_worker.js web/drift_worker.dart
  if ($LASTEXITCODE -ne 0) { throw 'Compiling the drift worker failed.' }
  # dart compile js also writes source maps and a deps file; the app
  # doesn't need them.
  Remove-Item -ErrorAction SilentlyContinue web/drift_worker.js.map, web/drift_worker.js.deps
}
finally {
  Pop-Location
}
Write-Host 'Web database files are ready in web/.'
