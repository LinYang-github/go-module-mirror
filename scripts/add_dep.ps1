param (
    [Parameter(Mandatory=$true)]
    [string]$Package,
    
    [string]$Version = "latest"
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$ModCache = Join-Path $RepoRoot "pkg\mod"
$BuildScript = Join-Path $ScriptDir "build_mirror.ps1"

Write-Host "Adding dependency: $Package @ $Version"
Write-Host "Using GOMODCACHE: $ModCache"

$env:GOMODCACHE = $ModCache

# Add dependency
go get "$Package@$Version"

# Tidy up
go mod tidy

# Ensure cache consistency
Write-Host "Running build_mirror.ps1..."
& $BuildScript

Write-Host "Dependency added successfully. Check go.mod and pkg/mod/."
