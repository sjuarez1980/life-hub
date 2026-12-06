<#
.SYNOPSIS
  Checks a deployed Life Hub server from the outside. Changes nothing.

.DESCRIPTION
  - The web app loads (/ and a typed address like /weekly), with its
    database files.
  - The API health endpoint answers.
  - Anonymous requests see no planner data: listing tasks, notes, events,
    settings and users returns no records, and creating a user is refused.
  - Live updates (realtime) stream through the proxy.
  - For https addresses: plain http redirects to https, and HSTS is on.
  - With -ExpectAdminBlocked (run from OUTSIDE your home network, e.g. on
    phone data): the admin screen /_/ is refused.

  Prints one line per check and exits with 1 if any check failed.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl https://lifehub.example.com

.EXAMPLE
  # The container directly, on the home network:
  powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl http://192.168.1.20:8090
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$BaseUrl,
  [switch]$ExpectAdminBlocked,
  [int]$TimeoutSeconds = 15
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$BaseUrl = $BaseUrl.TrimEnd('/')
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds($TimeoutSeconds)
$client.DefaultRequestHeaders.UserAgent.ParseAdd('life-hub-smoke-test/1.0')

$script:failures = 0

function Report([bool]$ok, [string]$name, [string]$detail = '') {
  if ($ok) {
    Write-Host ('  PASS  ' + $name) -ForegroundColor Green
  }
  else {
    $script:failures++
    Write-Host ('  FAIL  ' + $name + $(if ($detail) { " - $detail" } else { '' })) -ForegroundColor Red
  }
}

function Send([string]$method, [string]$url, [string]$json = $null) {
  $request = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::new($method), $url)
  if ($json) {
    $request.Content = New-Object System.Net.Http.StringContent($json, [Text.Encoding]::UTF8, 'application/json')
  }
  $response = $client.SendAsync($request).GetAwaiter().GetResult()
  $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
  [pscustomobject]@{ Status = [int]$response.StatusCode; Body = $body; Response = $response }
}

function Check([string]$name, [scriptblock]$test) {
  try {
    $result = & $test
    if ($result -is [string]) { Report $false $name $result } else { Report $true $name }
  }
  catch {
    Report $false $name $_.Exception.GetBaseException().Message
  }
}

Write-Host "Smoke test: $BaseUrl"

# ---- The web app ----------------------------------------------------------------

Check 'web app loads at /' {
  $r = Send 'GET' "$BaseUrl/"
  if ($r.Status -ne 200) { return "status $($r.Status)" }
  if ($r.Body -notmatch '<title>The Life Hub</title>') { return 'not the Life Hub page' }
}

Check 'typed addresses fall back to the app (/weekly)' {
  $r = Send 'GET' "$BaseUrl/weekly"
  if ($r.Status -ne 200 -or $r.Body -notmatch 'The Life Hub') { return "status $($r.Status)" }
}

Check 'the app files are served (main.dart.js, sqlite3.wasm)' {
  foreach ($file in 'main.dart.js', 'sqlite3.wasm', 'drift_worker.js') {
    $r = Send 'GET' "$BaseUrl/$file"
    if ($r.Status -ne 200) { return "$file status $($r.Status)" }
  }
  $wasm = Send 'GET' "$BaseUrl/sqlite3.wasm"
  $type = $wasm.Response.Content.Headers.ContentType
  if ("$type" -notmatch 'application/wasm') { return "sqlite3.wasm is served as '$type'" }
}

# ---- The API --------------------------------------------------------------------

Check 'API health endpoint answers' {
  $r = Send 'GET' "$BaseUrl/api/health"
  if ($r.Status -ne 200) { return "status $($r.Status)" }
  if ($r.Body -notmatch '"code":\s*200') { return $r.Body }
}

foreach ($collection in 'tasks', 'notes', 'events', 'user_settings', 'users') {
  Check "anonymous list of $collection returns nothing" {
    $r = Send 'GET' "$BaseUrl/api/collections/$collection/records?perPage=1"
    # An owner-only rule gives anonymous visitors an empty list (200) or a
    # refusal; either is fine, any record is not.
    if ($r.Status -ge 500) { return "status $($r.Status)" }
    if ($r.Status -eq 200) {
      $json = $r.Body | ConvertFrom-Json
      if ($json.totalItems -ne 0 -or @($json.items).Count -ne 0) { return "$($json.totalItems) record(s) visible!" }
    }
  }
}

Check 'anonymous sign-up is refused' {
  $email = "smoke-$([guid]::NewGuid().ToString('N').Substring(0, 12))@invalid.example"
  $payload = @{ email = $email; password = 'smoke-test-password-1'; passwordConfirm = 'smoke-test-password-1' } | ConvertTo-Json
  $r = Send 'POST' "$BaseUrl/api/collections/users/records" $payload
  if ($r.Status -lt 400) { return "an account was created ($email) - turn sign-up off and delete it!" }
}

Check 'live updates stream through the proxy (realtime)' {
  $request = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Get, "$BaseUrl/api/realtime")
  $response = $client.SendAsync($request, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
  try {
    if ([int]$response.StatusCode -ne 200) { return "status $([int]$response.StatusCode)" }
    $stream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
    $buffer = New-Object byte[] 2048
    $read = $stream.ReadAsync($buffer, 0, $buffer.Length)
    if (-not $read.Wait([TimeSpan]::FromSeconds(8))) {
      return 'no event within 8 s: the proxy is buffering (turn proxy_buffering off)'
    }
    $text = [Text.Encoding]::UTF8.GetString($buffer, 0, $read.Result)
    if ($text -notmatch 'PB_CONNECT') { return "unexpected first event: $text" }
  }
  finally {
    $response.Dispose()
  }
}

# ---- HTTPS and the proxy ----------------------------------------------------------

if ($BaseUrl.StartsWith('https://')) {
  Check 'plain http redirects to https (Force SSL)' {
    $http = 'http://' + $BaseUrl.Substring(8)
    $r = Send 'GET' "$http/"
    if ($r.Status -lt 300 -or $r.Status -ge 400) { return "status $($r.Status)" }
    $location = "$($r.Response.Headers.Location)"
    if (-not $location.StartsWith('https://')) { return "redirects to '$location'" }
  }

  Check 'HSTS header is sent' {
    $r = Send 'GET' "$BaseUrl/api/health"
    if (-not $r.Response.Headers.Contains('Strict-Transport-Security')) { return 'no Strict-Transport-Security header' }
  }
}
else {
  Write-Host '  SKIP  https checks (not an https address)' -ForegroundColor Yellow
}

if ($ExpectAdminBlocked) {
  Check 'the admin screen /_/ is refused from here' {
    $r = Send 'GET' "$BaseUrl/_/"
    if ($r.Status -ne 403) { return "status $($r.Status) (expected 403)" }
  }
  Check 'superuser sign-in is refused from here' {
    $r = Send 'POST' "$BaseUrl/api/collections/_superusers/auth-with-password" '{"identity":"x","password":"y"}'
    if ($r.Status -ne 403) { return "status $($r.Status) (expected 403)" }
  }
}

$client.Dispose()
Write-Host ''
if ($script:failures -gt 0) {
  Write-Host "$script:failures check(s) failed." -ForegroundColor Red
  exit 1
}
Write-Host 'All checks passed.' -ForegroundColor Green
