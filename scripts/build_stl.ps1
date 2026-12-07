# SPDX-License-Identifier: Apache-2.0
# Build every printable part from hardware/chipbot.scad into build/stl/.
# Run from PowerShell:  .\scripts\build_stl.ps1
# Needs openscad on PATH (winget install OpenSCAD.OpenSCAD).

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Out = Join-Path $Root "build\stl"
New-Item -ItemType Directory -Force -Path $Out | Out-Null

foreach ($p in @("wheel", "body_tube", "end_cap", "tail_collar", "tail_boom", "paddle_half")) {
    Write-Host "building $p.stl"
    & openscad -o (Join-Path $Out "$p.stl") -D "part=`"$p`"" (Join-Path $Root "hardware\chipbot.scad") 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "openscad failed on $p" }
}
Write-Host "done: $Out"
