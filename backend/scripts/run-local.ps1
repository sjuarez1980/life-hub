<#
.SYNOPSIS
  Starts the local PocketBase server for development.

.DESCRIPTION
  Runs backend/bin/pocketbase.exe (fetch it first with get-pocketbase.ps1):
    data       backend/pb_data        (gitignored; delete it to start over)
    migrations backend/pb_migrations  (applied automatically on start)
    hooks      backend/pb_hooks
  Auto-migrations are off: the schema changes only through hand-written
  migrations in git, never by editing collections in the Dashboard.

  Dashboard: http://127.0.0.1:8090/_/   API: http://127.0.0.1:8090/api/
  Stop the server with Ctrl+C.

.PARAMETER Http
  Address to listen on. Use 0.0.0.0:8090 to reach it from the Android
  emulator or a phone on your network.

.PARAMETER Dev
  Prints logs and SQL statements to the console.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File backend\scripts\run-local.ps1
#>
[CmdletBinding()]
param(
  [string]$Http = '127.0.0.1:8090',
  [switch]$Dev
)

$ErrorActionPreference = 'Stop'
$backend = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $backend 'bin\pocketbase.exe'
if (-not (Test-Path $exe)) {
  throw "PocketBase is not installed. Run backend\scripts\get-pocketbase.ps1 first."
}

$arguments = @(
  'serve',
  "--http=$Http",
  "--dir=$(Join-Path $backend 'pb_data')",
  "--migrationsDir=$(Join-Path $backend 'pb_migrations')",
  "--hooksDir=$(Join-Path $backend 'pb_hooks')",
  '--automigrate=false'
)
if ($Dev) { $arguments += '--dev' }

& $exe @arguments
exit $LASTEXITCODE
