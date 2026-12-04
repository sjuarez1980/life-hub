<#
.SYNOPSIS
  Runs the integration tests on an Android device or emulator against the
  local PocketBase server.

.DESCRIPTION
  Reads the superuser for throwaway test accounts from backend/.env.local
  (gitignored; see backend/README.md) and passes it to the test build with
  --dart-define. The local server must be running
  (backend\scripts\run-local.ps1).

  The emulator reaches your PC as 10.0.2.2, so the default server address is
  http://10.0.2.2:8090. For a real phone, start the server with
  -Http 0.0.0.0:8090 and pass -ServerUrl http://<your PC's LAN IP>:8090.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\run-integration-tests.ps1
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\run-integration-tests.ps1 -Device emulator-5554
#>
[CmdletBinding()]
param(
  [string]$Device = '',
  [string]$ServerUrl = 'http://10.0.2.2:8090',
  [string]$EnvFile = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $EnvFile) { $EnvFile = Join-Path $root 'backend\.env.local' }
if (-not (Test-Path $EnvFile)) {
  throw "Missing $EnvFile. Copy backend\.env.example to backend\.env.local and fill in a local superuser."
}

$settings = @{}
foreach ($line in Get-Content $EnvFile) {
  if ($line -match '^\s*([A-Z_]+)=(.*)$') { $settings[$Matches[1]] = $Matches[2] }
}
foreach ($key in 'PB_SUPERUSER_EMAIL', 'PB_SUPERUSER_PASSWORD') {
  if (-not $settings[$key]) { throw "$key is empty in $EnvFile." }
}

$arguments = @(
  'test', 'integration_test',
  "--dart-define=PB_URL=$ServerUrl",
  "--dart-define=PB_SUPERUSER_EMAIL=$($settings['PB_SUPERUSER_EMAIL'])",
  "--dart-define=PB_SUPERUSER_PASSWORD=$($settings['PB_SUPERUSER_PASSWORD'])"
)
if ($Device) { $arguments += @('-d', $Device) }

# Android 17+ asks before an app may reach the local network (the PC), and a
# test can't tap that dialog. Keep granting the permission with adb while the
# test app is installed and running.
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\sdk' }
$adb = Join-Path $sdk 'platform-tools\adb.exe'
$granter = $null
if (Test-Path $adb) {
  $granter = Start-Job -ArgumentList $adb, $Device -ScriptBlock {
    param($adb, $device)
    $target = if ($device) { @('-s', $device) } else { @() }
    while ($true) {
      & $adb @target shell pm grant com.juarezcloud.lifehub android.permission.ACCESS_LOCAL_NETWORK 2>$null | Out-Null
      Start-Sleep -Milliseconds 500
    }
  }
}
else {
  Write-Warning "adb not found at $adb; grant 'local network' access by hand if the test waits."
}

Push-Location $root
try {
  & flutter @arguments
  exit $LASTEXITCODE
}
finally {
  Pop-Location
  if ($granter) { Stop-Job $granter; Remove-Job $granter }
}
