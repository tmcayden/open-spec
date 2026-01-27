# ==============================================================================
# Script: bootstrap.ps1 (PS 5.1+ Compatible)
# ==============================================================================

param(
    [string]$Root = ".",
    [switch]$Stealth
)

$Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

# Fix for Emojis in Windows PowerShell 5.1
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# --- 1. CONFIGURATION ---
# Robust core detection for Windows/Linux
if ($env:NUMBER_OF_PROCESSORS) {
    $logicalCores = [int]$env:NUMBER_OF_PROCESSORS
} else {
    $logicalCores = 2
}

# Manual Clamp for compatibility with older .NET versions
$rawJobs = [math]::Floor($logicalCores * 2)
$MaxConcurrentJobs = [math]::Max(2, [math]::Min($rawJobs, 40))

if (-not (Test-Path $Root)) {
    Write-Host "❌ Error: Path '$Root' not found." -ForegroundColor Red
    exit 1
}

$AbsRoot = (Resolve-Path $Root).Path
Write-Host "⚙️  Configuration: $logicalCores cores | Concurrency: $MaxConcurrentJobs" -ForegroundColor Gray
Write-Host "🚀 Starting Agent Bootstrap in: $AbsRoot" -ForegroundColor Cyan

# --- 2. WORKER BLOCK ---
$WorkerBlock = {
    param($TargetPath, $AbsRoot)
    try {
        Set-Location (Join-Path $AbsRoot $TargetPath)
        $gitIgnored = git ls-files -o -i --exclude-standard --directory | Where-Object { $_ -notlike "*/*" }
        $ignoreList = @("AGENTS.md", ".git")
        if ($gitIgnored) { $ignoreList += $gitIgnored }
        $ignoreStr = $ignoreList -join ", "

        # LIVE MODE:
        opencode run `
            -m "github-copilot/gpt-4.1" `
            --agent "build" `
            --command "bootstrap" `
            --message "Files to ignore reading: $ignoreStr" | Out-Null

        # Simulation MODE
        # Start-Sleep -Seconds (Get-Random -Minimum 1 -Maximum 3)
        # New-Item -Path "AGENTS.md" -ItemType File -Force | Out-Null
        return $TargetPath
    } catch {
        return "Error: $($_.Exception.Message)"
    }
}

# --- 3. MAPPING ---
Push-Location $AbsRoot
$pendingChildren = @{}
$parentMap = @{}
# Get all unique directories containing tracked files
$allDirs = git ls-files | ForEach-Object { Split-Path -Parent $_ } | Sort-Object -Unique

$pendingChildren["."] = 0
foreach ($dir in $allDirs) {
    if ([string]::IsNullOrWhiteSpace($dir) -or $dir -eq ".") { continue }
    if (-not $pendingChildren.ContainsKey($dir)) { $pendingChildren[$dir] = 0 }

    $parent = Split-Path -Parent $dir
    if ([string]::IsNullOrWhiteSpace($parent) -or $parent -eq "." -or $parent -eq "\") { $parent = "." }

    if (-not $pendingChildren.ContainsKey($parent)) { $pendingChildren[$parent] = 0 }
    $pendingChildren[$parent]++
    $parentMap[$dir] = $parent
}
$totalDirs = $pendingChildren.Count

# --- 4. ORCHESTRATION ---
$queue = New-Object System.Collections.Generic.List[string]
foreach ($d in $pendingChildren.Keys) {
    if ($d -ne "." -and $pendingChildren[$d] -eq 0) { $queue.Add($d) }
}

$runningJobs = @{}
$completedCount = 0

Write-Host "⚡ Processing subdirectories..." -ForegroundColor Green

while ($queue.Count -gt 0 -or $runningJobs.Count -gt 0) {
    while ($queue.Count -gt 0 -and $runningJobs.Count -lt $MaxConcurrentJobs) {
        $currentPath = $queue[0]
        $queue.RemoveAt(0)

        # Start-ThreadJob is part of PS 7, falling back to Start-Job if missing
        $job = Start-Job -ScriptBlock $WorkerBlock -ArgumentList $currentPath, $AbsRoot
        $runningJobs[$job.Id] = $currentPath
        Write-Host "   ▶️ Started: $currentPath" -ForegroundColor DarkGray
    }

    $finishedIds = @()
    foreach ($jobId in $runningJobs.Keys) {
        $job = Get-Job -Id $jobId
        if ($job.State -ne "Running") {
            $finishedPath = $runningJobs[$jobId]
            $completedCount++
            $percent = [math]::Floor(($completedCount / $totalDirs) * 100)

            Write-Host "✅ [$completedCount/$totalDirs] ($percent%) Processed: $finishedPath" -ForegroundColor Green

            $parent = $parentMap[$finishedPath]
            if ($parent -and $parent -ne ".") {
                $pendingChildren[$parent]--
                if ($pendingChildren[$parent] -eq 0) { $queue.Add($parent) }
            }
            $finishedIds += $jobId
            Remove-Job -Job $job -Force
        }
    }
    foreach ($id in $finishedIds) { $runningJobs.Remove($id) }
    Start-Sleep -Milliseconds 200
}

# --- 5. FINAL ROOT ---
if ($completedCount -lt $totalDirs) {
    Write-Host "🏁 Processing root directory..." -ForegroundColor Cyan
    & $WorkerBlock "." $AbsRoot | Out-Null
    $completedCount++
    Write-Host "✅ [$completedCount/$totalDirs] (100%) Processed: ." -ForegroundColor Green
}

# --- 6. SUMMARY ---
$Stopwatch.Stop()
Pop-Location
Write-Host "`nBOOTSTRAP SUMMARY" -ForegroundColor White
Write-Host "---------------------------------------------------"
Write-Host ("{0,-25} : {1}" -f "Total Directories", $totalDirs)
Write-Host ("{0,-25} : {1}" -f "Agents Generated", $completedCount)
Write-Host ("{0,-25} : {1:N2} seconds" -f "Execution Time", $Stopwatch.Elapsed.TotalSeconds)
Write-Host "---------------------------------------------------"
