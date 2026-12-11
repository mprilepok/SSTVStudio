# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 OM1PU
#
# Builds both release packages into artifacts\:
#   SstvStudio-<version>-win-x64-portable.zip   unpack and run; data stays in the "data" folder beside the exe
#   SstvStudio-<version>-win-x64-setup.exe      Inno Setup installer; data in %APPDATA%\SstvStudio
# Both contain the same self-contained build, so no .NET runtime is needed on the target PC.
# The version comes from <Version> in src\SstvStudio\SstvStudio.csproj.
#
#   powershell -ExecutionPolicy Bypass -File installer\package.ps1 [-SkipTests]

param([switch]$SkipTests)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$project = Join-Path $root 'src\SstvStudio\SstvStudio.csproj'
$version = ([xml](Get-Content $project -Raw)).Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1
if (-not $version) { throw "No <Version> in $project" }

$artifacts = Join-Path $root 'artifacts'
$publish = Join-Path $artifacts 'publish'
$name = "SstvStudio-$version-win-x64"
Write-Host "SSTV Studio $version" -ForegroundColor Cyan

if (-not $SkipTests) {
    dotnet test (Join-Path $root 'tests\SstvStudio.Tests') -c Release
    if ($LASTEXITCODE -ne 0) { throw 'Tests failed; nothing was packaged.' }
}

if (Test-Path $publish) { Remove-Item $publish -Recurse -Force }
# Single-file keeps the folder tidy; the native Skia/HarfBuzz/ANGLE DLLs stay beside the exe rather than being
# extracted to %TEMP% at start-up. Embedded symbols give line numbers in errors.log. No ReadyToRun: it adds
# ~45 MB, and the splash screen already covers the JIT start-up time.
dotnet publish $project -c Release -r win-x64 --self-contained `
    -p:PublishSingleFile=true -p:DebugType=embedded -o $publish
if ($LASTEXITCODE -ne 0) { throw 'dotnet publish failed.' }
Remove-Item (Join-Path $publish '*.pdb') # native SkiaSharp/HarfBuzz symbols, ~100 MB; ours are embedded

# Portable ZIP: one top-level folder holding the build plus the marker that switches on portable mode.
$staging = Join-Path $artifacts 'portable'
$folder = Join-Path $staging $name
if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
New-Item -ItemType Directory $folder | Out-Null
Copy-Item (Join-Path $publish '*') $folder -Recurse
Copy-Item (Join-Path $PSScriptRoot 'portable.txt') $folder
$zip = Join-Path $artifacts "$name-portable.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($folder, $zip, [IO.Compression.CompressionLevel]::Optimal, $true)
Remove-Item $staging -Recurse -Force
Write-Host "Portable: $zip" -ForegroundColor Green

# Installer, if Inno Setup 6 is installed (winget install JRSoftware.InnoSetup).
$iscc = @(
    (Get-Command iscc.exe -ErrorAction SilentlyContinue | ForEach-Object Source),
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($iscc) {
    & $iscc "/DAppVersion=$version" "/DSourceDir=$publish" "/DOutputDir=$artifacts" (Join-Path $PSScriptRoot 'SstvStudio.iss')
    if ($LASTEXITCODE -ne 0) { throw 'Inno Setup failed.' }
    Write-Host "Installer: $(Join-Path $artifacts "$name-setup.exe")" -ForegroundColor Green
} else {
    Write-Warning 'Inno Setup 6 not found, so no installer was built. Install it with: winget install JRSoftware.InnoSetup'
}
