<#
.SYNOPSIS
    Depth-first traversal of a git repo to generate AGENTS.md context files.
.DESCRIPTION
    1. Scans for all subdirectories.
    2. Filters out directories ignored by .gitignore using `git check-ignore`.
    3. Sorts directories by depth (deepest folders first).
    4. Navigates into each folder and runs the `opencode` agent.
#>
param(
    [string]$RootDir = "."
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -Path $RootDir)) {
    Write-Error "Directory $RootDir does not exist."
    exit 1
}

$AbsRoot = Resolve-Path -Path $RootDir
Set-Location -Path $AbsRoot
Write-Host "🚀 Starting Agent Bootstrap process in: $AbsRoot" -ForegroundColor Cyan
Write-Host "---------------------------------------------------" -ForegroundColor DarkGray

Write-Host "🔍 Mapping directory structure..." -ForegroundColor Yellow

$AllDirs = Get-ChildItem -Path . -Recurse -Directory -Force | Where-Object {
    $_.FullName -notmatch [regex]::Escape([IO.Path]::DirectorySeparatorChar + ".git")
}

$ValidDirs = @()

foreach ($dir in $AllDirs) {
    $RelPath = $dir.FullName.Substring($AbsRoot.Path.Length + 1)

    $GitPath = $RelPath -replace '\\', '/'

    git check-ignore -q $GitPath
    if ($LASTEXITCODE -ne 0) {
        $ValidDirs += $dir
    }
}

$SortedDirs = $ValidDirs | Sort-Object {$_.FullName.Length} -Descending

foreach ($dirObj in $SortedDirs) {
    $CurrentPath = $dirObj.FullName

    try {
        $RelPath = $CurrentPath.Substring($AbsRoot.Path.Length + 1)
    } catch {
        $RelPath = "."
    }

    Write-Host "📂 Processing: $RelPath" -ForegroundColor Green

    Push-Location -Path $CurrentPath

    $LocalItems = Get-ChildItem -Path . -Name
    $GitIgnoredItems = @()

    if ($LocalItems) {
        $GitIgnoredItems = git check-ignore $LocalItems 2>$null
    }

    $IgnoreSet = New-Object System.Collections.Generic.HashSet[string] ([StringComparer]::OrdinalIgnoreCase)

    $IgnoreSet.Add("AGENTS.md") | Out-Null
    $IgnoreSet.Add(".git") | Out-Null
    $IgnoreSet.Add("node_modules") | Out-Null

    if ($GitIgnoredItems) {
        foreach ($item in $GitIgnoredItems) {
            $IgnoreSet.Add($item) | Out-Null
        }
    }

    $IgnoreList = ($IgnoreSet -join ", ")

    try {
        New-Item -Path "AGENTS.md" -ItemType File -Force | Out-Null
        Write-Host "   [Mock] Created AGENTS.md (Ignored: $IgnoreList)" -ForegroundColor DarkGray
    }
    catch {
        Write-Warning "Failed to run opencode in $RelPath"
        Write-Warning $_.Exception.Message
    }

    Pop-Location
}

Write-Host "---------------------------------------------------" -ForegroundColor DarkGray
Write-Host "✅ Bootstrap complete. Breadcrumbs laid." -ForegroundColor Cyan
