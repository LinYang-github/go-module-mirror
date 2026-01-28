$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$ModCache = Join-Path $RepoRoot "pkg\mod"

Write-Host "Using GOMODCACHE: $ModCache"

# Set environment variable specifically for the go process
$env:GOMODCACHE = $ModCache

# Download all dependencies
Write-Host "Downloading modules..."
go mod download -x

Write-Host "Mirror build complete."
