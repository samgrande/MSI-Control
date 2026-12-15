#Requires -Version 5.1
<#
.SYNOPSIS
    Build the MControlCenter Windows UI preview and package it with windeployqt.

.DESCRIPTION
    The Windows build has no msi-ec/D-Bus backend: it is a layout and
    interaction preview. Hardware controls stay disabled and the status chip
    reports "EC OFFLINE".

.PARAMETER QtDir
    Qt installation directory, e.g. C:\Qt\6.8.0\msvc2022_64.
    Defaults to $env:QT_DIR.

.PARAMETER BuildDir
    CMake build directory, relative to the repository root.

.PARAMETER Generator
    CMake generator. "Ninja" (default) or "Visual Studio 17 2022".

.EXAMPLE
    .\packaging\windows\build.ps1 -QtDir C:\Qt\6.8.0\msvc2022_64
#>
param(
    [string]$QtDir = $env:QT_DIR,
    [string]$BuildDir = "build-windows",
    [string]$Generator = "Ninja",
    [string]$Config = "Release"
)

$ErrorActionPreference = "Stop"

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

if (-not $QtDir) {
    throw "Pass -QtDir C:\Qt\<version>\<kit> or set QT_DIR."
}
if (-not (Test-Path (Join-Path $QtDir "bin\windeployqt.exe"))) {
    throw "windeployqt.exe not found in $QtDir\bin"
}

$BuildPath = Join-Path $Root $BuildDir
$Version = (Select-String -Path (Join-Path $Root "MControlCenter-src\CMakeLists.txt") `
        -Pattern 'project\(MControlCenter VERSION ([0-9.]+)' |
        Select-Object -First 1).Matches.Groups[1].Value
if (-not $Version) { $Version = "0.0.0" }

Write-Host "==> Configuring ($Generator, $Config)"
cmake -S (Join-Path $Root "MControlCenter-src") -B $BuildPath `
      -G $Generator `
      -DCMAKE_BUILD_TYPE=$Config `
      -DCMAKE_PREFIX_PATH=$QtDir `
      -DMCC_UI_PREVIEW=ON
if ($LASTEXITCODE -ne 0) { throw "CMake configure failed" }

Write-Host "==> Building"
cmake --build $BuildPath --config $Config --parallel
if ($LASTEXITCODE -ne 0) { throw "Build failed" }

$Exe = Join-Path $BuildPath "mcontrolcenter.exe"
if (-not (Test-Path $Exe)) {
    $Exe = Join-Path $BuildPath "$Config\mcontrolcenter.exe"
}
if (-not (Test-Path $Exe)) { throw "mcontrolcenter.exe was not produced" }

$Dist = Join-Path $Root "dist\MControlCenter-$Version-windows-x64"
if (Test-Path $Dist) { Remove-Item -Recurse -Force $Dist }
New-Item -ItemType Directory -Path $Dist | Out-Null

Copy-Item $Exe (Join-Path $Dist "mcontrolcenter.exe")

Write-Host "==> Deploying Qt runtime"
& (Join-Path $QtDir "bin\windeployqt.exe") `
    --release `
    --qmldir (Join-Path $Root "MControlCenter-src\src\qml") `
    (Join-Path $Dist "mcontrolcenter.exe")
if ($LASTEXITCODE -ne 0) { throw "windeployqt failed" }

$Readme = @"
MControlCenter $Version - Windows UI preview
============================================

This build runs the Qt Quick interface only. The msi-ec hardware backend and
D-Bus helper are Linux-only, so EC status is reported as offline and hardware
controls are disabled.

Run mcontrolcenter.exe. For hardware control, install the Linux version.
"@
$Readme | Set-Content -Path (Join-Path $Dist "README.txt") -Encoding UTF8

$Zip = "$Dist.zip"
if (Test-Path $Zip) { Remove-Item -Force $Zip }
Compress-Archive -Path $Dist -DestinationPath $Zip
Write-Host "Created $Zip"
