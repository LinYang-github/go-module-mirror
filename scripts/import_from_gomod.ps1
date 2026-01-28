param (
    [Parameter(Mandatory=$true)]
    [string]$Path
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Path)) {
    Write-Error "File '$Path' not found."
    exit 1
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AddDepScript = Join-Path $ScriptDir "add_dep.ps1"
$BuildMirrorScript = Join-Path $ScriptDir "build_mirror.ps1"

Write-Host "=== Importing dependencies from $Path ==="

# Get JSON content
try {
    # output of go command might need encoding handling depending on system locale, 
    # but usually Out-String captures it fine for ConvertFrom-Json
    $JsonContent = go mod edit -json "$Path" | Out-String
    $ModData = $JsonContent | ConvertFrom-Json
} catch {
    Write-Error "Failed to parse go.mod: $_"
    exit 1
}

if ($null -eq $ModData.Require) {
    Write-Host "No dependencies found to import."
    exit 0
}

$Count = $ModData.Require.Count
Write-Host "Found $Count dependencies to import."

foreach ($Dep in $ModData.Require) {
    $Pkg = $Dep.Path
    $Ver = $Dep.Version
    
    Write-Host "------------------------------------------------"
    Write-Host "Importing: $Pkg $Ver"
    
    & $AddDepScript -Package $Pkg -Version $Ver
}

Write-Host "================================================"
Write-Host "Import complete!"
Write-Host "Running final consistency check..."

& $BuildMirrorScript
