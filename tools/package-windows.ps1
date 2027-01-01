#!/usr/bin/env pwsh
# Run after `flutter build windows --release` in app_flutter.
# Packages UpgradeAll-windows-<arch>.exe (Inno Setup LZMA2 ultra installer)
# and UpgradeAll-windows-<arch>.exe.sha256 in dist/.
param(
  [ValidateSet('x86_64', 'arm64')]
  [string]$Arch
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

if (-not $Arch) {
  if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
    $Arch = 'arm64'
  } else {
    $Arch = 'x86_64'
  }
}

$FlutterArch = if ($Arch -eq 'arm64') { 'arm64' } else { 'x64' }
$VcArch = if ($Arch -eq 'arm64') { 'arm64' } else { 'x64' }
$ArchAllowed = if ($Arch -eq 'arm64') { 'arm64' } else { 'x64compatible' }
$ArchInstallMode = if ($Arch -eq 'arm64') { 'arm64' } else { 'x64compatible' }

$BundleDir = Join-Path $Root "app_flutter\build\windows\$FlutterArch\runner\Release"
$RequiredFiles = @(
  'upgradeall.exe',
  'api_proxy.dll',
  'getter-cli.exe',
  'flutter_windows.dll',
  'data\icudtl.dat',
  'data\app.so'
)
foreach ($rel in $RequiredFiles) {
  $full = Join-Path $BundleDir $rel
  if (-not (Test-Path $full) -or (Get-Item $full).Length -eq 0) {
    throw "Missing or empty Flutter Windows release file: $full"
  }
}
if (-not (Test-Path (Join-Path $BundleDir 'data\flutter_assets'))) {
  throw "Missing flutter_assets directory in $BundleDir"
}

# Read version from app_flutter/pubspec.yaml
$PubspecLine = (Select-String -Path (Join-Path $Root 'app_flutter\pubspec.yaml') -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value.Trim()
$AppVersion = ($PubspecLine -split '\+')[0]

# Stage bundle and include MSVC C/C++ runtime DLLs matching the target arch
$StageDir = Join-Path ([System.IO.Path]::GetTempPath()) ("upgradeall-win-stage-" + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $StageDir -Force | Out-Null
try {
  Copy-Item -Path (Join-Path $BundleDir '*') -Destination $StageDir -Recurse -Force

  $VsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  if (Test-Path $VsWhere) {
    $VsPath = & $VsWhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
    if (-not $VsPath) {
      $VsPath = & $VsWhere -latest -products * -property installationPath 2>$null
    }
    if ($VsPath) {
      $RedistRoot = Join-Path $VsPath 'VC\Redist\MSVC'
      if (Test-Path $RedistRoot) {
        $CrtDirs = Get-ChildItem -Path $RedistRoot -Directory -ErrorAction SilentlyContinue |
          ForEach-Object { Join-Path $_.FullName "$VcArch\Microsoft.VC*.CRT" } |
          ForEach-Object { Get-Item $_ -ErrorAction SilentlyContinue } |
          Sort-Object FullName -Descending
        if ($CrtDirs) {
          foreach ($dll in @('vcruntime140.dll', 'vcruntime140_1.dll', 'msvcp140.dll')) {
            $src = Join-Path $CrtDirs[0].FullName $dll
            if (Test-Path $src) {
              Copy-Item -Path $src -Destination $StageDir -Force
            }
          }
        }
      }
    }
  }

  $DistDir = Join-Path $Root 'dist'
  New-Item -ItemType Directory -Path $DistDir -Force | Out-Null

  $Iscc = Get-Command iscc.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1
  if (-not $Iscc) {
    foreach ($candidate in @(
      "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
      "${env:ProgramFiles}\Inno Setup 6\ISCC.exe",
      "${env:LOCALAPPDATA}\Programs\Inno Setup 6\ISCC.exe"
    )) {
      if (Test-Path $candidate) { $Iscc = $candidate; break }
    }
  }
  if (-not $Iscc) {
    throw 'Inno Setup compiler (ISCC.exe) not found. Install Inno Setup 6 first.'
  }

  $OutputBase = "UpgradeAll-windows-$Arch"
  $IssPath = Join-Path $PSScriptRoot 'upgradeall.iss'

  & $Iscc `
    "/DAppVersion=$AppVersion" `
    "/DArch=$Arch" `
    "/DBundleDir=$StageDir" `
    "/DOutputDir=$DistDir" `
    "/DOutputBaseFilename=$OutputBase" `
    "/DArchAllowed=$ArchAllowed" `
    "/DArchInstallMode=$ArchInstallMode" `
    $IssPath
  if ($LASTEXITCODE -ne 0) {
    throw "ISCC.exe failed with exit code $LASTEXITCODE"
  }

  $ExePath = Join-Path $DistDir "$OutputBase.exe"
  if (-not (Test-Path $ExePath) -or (Get-Item $ExePath).Length -eq 0) {
    throw "Expected installer not found: $ExePath"
  }

  $Hash = (Get-FileHash -Path $ExePath -Algorithm SHA256).Hash.ToLowerInvariant()
  [System.IO.File]::WriteAllText("$ExePath.sha256", "$Hash  $OutputBase.exe`n", [System.Text.Encoding]::ASCII)
  Write-Host "Built $ExePath ($([Math]::Round((Get-Item $ExePath).Length / 1MB, 2)) MiB) sha256=$Hash"
} finally {
  Remove-Item -Path $StageDir -Recurse -Force -ErrorAction SilentlyContinue
}
