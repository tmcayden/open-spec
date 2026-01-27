# Usage: .\bootstrap_agents.ps1 [root_directory]
param([string]$Root = ".")

# 1. Setup Root
if (-not (Test-Path $Root)) {
    Write-Error "Path '$Root' not found."
    exit 1
}

Push-Location $Root
Write-Host "Starting Agent Bootstrap..."

# 2. Get Directories & Sort Depth-First
# We capture the list first to avoid pipeline confusion
$allFiles = git ls-files
$dirs = $allFiles | ForEach-Object { Split-Path -Parent $_ } | Select-Object -Unique | Sort-Object -Descending

foreach ($dir in $dirs) {
    # Handle root directory case
    if ([string]::IsNullOrWhiteSpace($dir)) {
        $targetPath = "."
    } else {
        $targetPath = $dir
    }

    Write-Host "Processing: $targetPath"

    # 3. Enter Directory safely
    Push-Location $targetPath

    # 4. Dynamic Ignore Generation
    # We execute git and capture the array
    $rawIgnored = git ls-files -o -i --exclude-standard --directory

    # We filter using a simple loop to avoid 'Where-Object' syntax errors
    $localIgnored = @()
    if ($rawIgnored) {
        foreach ($item in $rawIgnored) {
            # Check if string contains a slash (meaning it is a subdirectory)
            if ($item -notlike "*/*") {
                $localIgnored += $item
            }
        }
    }

    # Build the list string
    $fullList = @("AGENTS.md", ".git") + $localIgnored
    $ignoreString = $fullList -join ", "

    # 5. Invoke OpenCode Agent
    opencode run `
        -m "github-copilot/gpt-4.1" `
        --agent "build" `
        --command "bootstrap" `
        --message "Files to ignore reading: $ignoreString" | Out-Null

    # Return to previous location
    Pop-Location
}

Write-Host "---------------------------------------------------"
Write-Host "Bootstrap complete."
