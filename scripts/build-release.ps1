<#
.SYNOPSIS
  Builds a release of The Life Hub: the web app inside a ready-to-copy
  Dockge stack, and the signed Android APK.

.DESCRIPTION
  1. Checks the tools and, for the APK, android/key.properties.
  2. Builds the web app with SERVER_URL=https://lifehub.<Domain>, with
     every file served by your own server (no Google CDN).
  3. Assembles build/stack/lifehub: Dockerfile, compose.yaml, .env.example,
     .dockerignore, pb_migrations, pb_hooks and pb_public (the web app).
     Copy its contents to /mnt/olympus/stacks/lifehub on the NAS.
  4. Builds the release APK with the same SERVER_URL and copies it to
     build/release/life-hub-<version>.apk, with its SHA-256.

  Nothing is uploaded anywhere; see docs/DEPLOYMENT.md for the next steps.

.PARAMETER Domain
  Your domain, e.g. example.com. The app will use https://lifehub.example.com.

.PARAMETER SkipApk
  Build only the web app and the stack.

.PARAMETER SkipWeb
  Build only the APK.

.PARAMETER DockerTest
  Also build the image locally with Docker, to catch problems before they
  reach the NAS.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\build-release.ps1 -Domain example.com
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$Domain,
  [switch]$SkipApk,
  [switch]$SkipWeb,
  [switch]$DockerTest
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

function Step($text) { Write-Host ''; Write-Host "==> $text" -ForegroundColor Cyan }

function Invoke-Checked {
  param([string]$File, [string[]]$Arguments)
  & $File @Arguments
  if ($LASTEXITCODE -ne 0) { throw "$File $($Arguments -join ' ') failed (exit $LASTEXITCODE)." }
}

# ---- Checks -----------------------------------------------------------------

$Domain = $Domain.Trim().TrimEnd('.').ToLowerInvariant()
if ($Domain -match '^(https?://)' -or $Domain -match '/' -or $Domain -notmatch '^[a-z0-9-]+(\.[a-z0-9-]+)+$') {
  throw "Give just the domain, like example.com (not '$Domain')."
}
if ($Domain.StartsWith('lifehub.')) {
  throw "Give the domain without 'lifehub.' (the script adds it): $($Domain.Substring(8))"
}
$serverUrl = "https://lifehub.$Domain"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'flutter is not on PATH.' }

$pubspec = Get-Content (Join-Path $root 'pubspec.yaml') -Raw
if ($pubspec -notmatch '(?m)^version:\s*(\S+)') { throw 'No version in pubspec.yaml.' }
$version = $Matches[1]

if (-not $SkipApk) {
  $keyProperties = Join-Path $root 'android\key.properties'
  if (-not (Test-Path $keyProperties)) {
    throw 'android/key.properties is missing, so the APK would be signed with the debug key. Set up release signing first (docs/DEPLOYMENT.md, "Android release signing"), or use -SkipApk.'
  }
  $storeLine = Select-String -Path $keyProperties -Pattern '^\s*storeFile\s*=\s*(.+)$' | Select-Object -First 1
  if (-not $storeLine) { throw 'android/key.properties has no storeFile.' }
  $storeFile = $storeLine.Matches[0].Groups[1].Value.Trim()
  if (-not (Test-Path $storeFile)) { throw "The keystore in android/key.properties was not found: $storeFile" }
  $fullStore = (Resolve-Path $storeFile).Path
  if ($fullStore.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
    throw "The keystore is inside the repository ($fullStore). Move it outside, e.g. to $env:USERPROFILE\keys\, and update storeFile."
  }
}

Write-Host "The Life Hub $version for $serverUrl"
Push-Location $root
try {
  # ---- Web app and stack ------------------------------------------------------

  if (-not $SkipWeb) {
    Step 'Building the web app'
    Invoke-Checked flutter @('build', 'web', '--release', '--no-web-resources-cdn', '--no-wasm-dry-run',
      "--dart-define=SERVER_URL=$serverUrl")

    Step 'Assembling build/stack/lifehub'
    $stack = Join-Path $root 'build\stack\lifehub'
    if (Test-Path $stack) { Remove-Item -Recurse -Force $stack }
    New-Item -ItemType Directory -Force $stack | Out-Null
    foreach ($file in 'Dockerfile', 'compose.yaml', '.env.example', '.dockerignore') {
      Copy-Item (Join-Path $root "backend\docker\$file") $stack
    }
    Copy-Item -Recurse (Join-Path $root 'backend\pb_migrations') (Join-Path $stack 'pb_migrations')
    Copy-Item -Recurse (Join-Path $root 'backend\pb_hooks') (Join-Path $stack 'pb_hooks')
    Copy-Item -Recurse (Join-Path $root 'build\web') (Join-Path $stack 'pb_public')
    Set-Content -Encoding ascii -Path (Join-Path $stack 'VERSION') -Value "$version $serverUrl"
    # A new image tag for every version, so deploying the stack in Dockge
    # builds the new image instead of reusing the old one.
    $tag = $version -replace '[^0-9A-Za-z_.-]', '-'
    $compose = Join-Path $stack 'compose.yaml'
    $text = [IO.File]::ReadAllText($compose)
    if ($text -notmatch 'image: lifehub-server:local') { throw 'compose.yaml has no "image: lifehub-server:local" line to tag.' }
    [IO.File]::WriteAllText($compose, $text.Replace('image: lifehub-server:local', "image: lifehub-server:$tag"))

    if ($DockerTest) {
      Step 'Test-building the image with Docker'
      Invoke-Checked docker @('build', '--tag', 'lifehub-server:test', $stack)
    }
  }

  # ---- Android ----------------------------------------------------------------

  if (-not $SkipApk) {
    Step 'Building the release APK'
    Invoke-Checked flutter @('build', 'apk', '--release', "--dart-define=SERVER_URL=$serverUrl")
    $release = Join-Path $root 'build\release'
    New-Item -ItemType Directory -Force $release | Out-Null
    $apk = Join-Path $release "life-hub-$version.apk"
    Copy-Item -Force (Join-Path $root 'build\app\outputs\flutter-apk\app-release.apk') $apk
    $sha = (Get-FileHash -Algorithm SHA256 $apk).Hash.ToLowerInvariant()
    Set-Content -Encoding ascii -Path "$apk.sha256" -Value "$sha  life-hub-$version.apk"
  }
}
finally {
  Pop-Location
}

# ---- Summary ------------------------------------------------------------------

Step 'Done'
if (-not $SkipWeb) {
  Write-Host "Stack:  $(Join-Path $root 'build\stack\lifehub')"
  Write-Host '        Copy its contents to /mnt/olympus/stacks/lifehub (keep the .env and pb_data already there),'
  Write-Host '        then deploy the stack in Dockge (docs/DEPLOYMENT.md, parts C, D and K).'
}
if (-not $SkipApk) {
  Write-Host "APK:    $apk"
  Write-Host "SHA256: $sha"
}

