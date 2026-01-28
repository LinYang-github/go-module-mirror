$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$ModCache = Join-Path $RepoRoot "pkg\mod"

Write-Host "Verifying mirror consistency..."
Write-Host "Using GOMODCACHE: $ModCache"

$env:GOMODCACHE = $ModCache

# Verify
go mod verify

Write-Host "Verification passed."
