#Requires -Version 5.1
<#
.SYNOPSIS
    Build the MSI Control Windows UI preview and package it with windeployqt.

.DESCRIPTION
    The Windows build has no msi-ec/D-Bus backend: it is a layout and
    interaction preview. Hardware controls stay disabled and the status chip
    reports "EC OFFLINE".

.PARAMETER QtDir
    Qt installation directory, e.g. C:\Qt\6.8.0\msvc2022_64.
    Defaults to $env:QT_DIR, then $env:QT_ROOT_DIR (set by install-qt-action).

.PARAMETER BuildDir
    CMake build directory, relative to the repository root.

.PARAMETER Generator
    CMake generator. "Ninja" (default) or "Visual Studio 17 2022".

.EXAMPLE
    .\packaging\windows\build.ps1 -QtDir C:\Qt\6.8.0\msvc2022_64
#>
param(
    [string]$QtDir = "",
    [string]$BuildDir = "build-windows",
    [string]$Generator = "Ninja",
    [string]$Config = "Release"
)

$ErrorActionPreference = "Stop"

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

if (-not $QtDir) {
    if ($env:QT_DIR) { $QtDir = $env:QT_DIR }
    elseif ($env:QT_ROOT_DIR) { $QtDir = $env:QT_ROOT_DIR }
}
if (-not $QtDir) {
    throw "Pass -QtDir C:\Qt\<version>\<kit>, set QT_DIR, or set QT_ROOT_DIR."
}
if (-not (Test-Path (Join-Path $QtDir "bin\windeployqt.exe"))) {
    throw "windeployqt.exe not found in $QtDir\bin"
}

$BuildPath = Join-Path $Root $BuildDir
$Version = (Select-String -Path (Join-Path $Root "msi-control-src\CMakeLists.txt") `
        -Pattern 'project\(MSIControl VERSION ([0-9.]+)' |
        Select-Object -First 1).Matches.Groups[1].Value
if (-not $Version) { $Version = "0.0.0" }

Write-Host "==> Configuring ($Generator, $Config)"
cmake -S (Join-Path $Root "msi-control-src") -B $BuildPath `
      -G $Generator `
      "-DCMAKE_BUILD_TYPE=$Config" `
      "-DCMAKE_PREFIX_PATH=$QtDir" `
      -DMCC_UI_PREVIEW=ON
if ($LASTEXITCODE -ne 0) { throw "CMake configure failed" }

Write-Host "==> Building"
cmake --build "$BuildPath" --config $Config --parallel
if ($LASTEXITCODE -ne 0) { throw "Build failed" }

$Exe = Join-Path $BuildPath "msi-control.exe"
if (-not (Test-Path $Exe)) {
    $Exe = Join-Path $BuildPath "$Config\msi-control.exe"
}
if (-not (Test-Path $Exe)) { throw "msi-control.exe was not produced" }

$DistName = "MSI-Control-$Version-windows-x64-ui-preview"
$Dist = Join-Path $Root "dist\$DistName"
if (Test-Path $Dist) { Remove-Item -Recurse -Force $Dist }
New-Item -ItemType Directory -Path $Dist | Out-Null

Copy-Item $Exe (Join-Path $Dist "msi-control.exe")

Write-Host "==> Deploying Qt runtime"
& (Join-Path $QtDir "bin\windeployqt.exe") `
    --release `
    --compiler-runtime `
    --qmldir (Join-Path $Root "msi-control-src\src\qml") `
    (Join-Path $Dist "msi-control.exe")
if ($LASTEXITCODE -ne 0) { throw "windeployqt failed" }

$Readme = @"
MSI Control $Version - Windows UI preview
============================================

This build runs the Qt Quick interface only. The msi-ec hardware backend and
D-Bus helper are Linux-only, so EC status is reported as offline and hardware
controls are disabled.

Run msi-control.exe. For hardware control, install the Linux version.
"@
$Readme | Set-Content -Path (Join-Path $Dist "README.txt") -Encoding UTF8

$Zip = Join-Path $Root "dist\$DistName.zip"
if (Test-Path $Zip) { Remove-Item -Force $Zip }
Compress-Archive -Path $Dist -DestinationPath $Zip
Write-Host "Created $Zip"
