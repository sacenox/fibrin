param(
    [string]$OutDir = "build"
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutPath = Join-Path $OutDir "fibrin.exe"

Write-Output "Building fibrin_native.main -> $OutPath"
& blood build fibrin_native.main --release -o $OutPath
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
