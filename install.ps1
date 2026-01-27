# Open Code Framework Installation Script for PowerShell
#
# This script will install open-code agents, commands, tools, and utils
# to either a project's .opencode/ folder or ~/.opencode/

param(
    [string]$Path = ""
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$StagingDir = $ScriptDir

function Show-Help {
    Write-Host "Open Code Framework Installation Script"
    Write-Host ""
    Write-Host "Installs open-code to ~/.opencode/ or to a project's .opencode/ directory."
    Write-Host ""
    Write-Host "Usage:"
    Write-Host "  .\install.ps1 [path]    # Install to project's .opencode/ (or ~/.opencode/ if no path)"
    Write-Host "  .\install.ps1 --help    # Show this help message"
    Write-Host ""
    Write-Host "Arguments:"
    Write-Host "  [path]             Optional path to a project directory."
    Write-Host "                     If provided, files are installed to <path>\.opencode\"
    Write-Host "                     If omitted, files are installed to ~/.opencode\"
}

function Install-ToDirectory {
    param([string]$TargetDir)

    Write-Host "Installing Open Code Framework to: $TargetDir"

    # Create target directories (including utils)
    New-Item -ItemType Directory -Force -Path "$TargetDir\commands" | Out-Null
    New-Item -ItemType Directory -Force -Path "$TargetDir\agents" | Out-Null
    New-Item -ItemType Directory -Force -Path "$TargetDir\tools" | Out-Null
    New-Item -ItemType Directory -Force -Path "$TargetDir\utils" | Out-Null

    # Copy commands
    if (Test-Path "$StagingDir\commands") {
        Get-ChildItem "$StagingDir\commands" | ForEach-Object {
            Copy-Item $_.FullName "$TargetDir\commands\" -Force -Recurse
        }
        Write-Host "  - Installed commands"
    }

    # Copy agents
    if (Test-Path "$StagingDir\agents") {
        Get-ChildItem "$StagingDir\agents" | ForEach-Object {
            Copy-Item $_.FullName "$TargetDir\agents\" -Force -Recurse
        }
        Write-Host "  - Installed agents"
    }

    # Copy tools
    if (Test-Path "$StagingDir\tools") {
        Get-ChildItem "$StagingDir\tools" | ForEach-Object {
            Copy-Item $_.FullName "$TargetDir\tools\" -Force -Recurse
        }
        Write-Host "  - Installed tools"
    }

    # Copy utils
    if (Test-Path "$StagingDir\utils") {
        Get-ChildItem "$StagingDir\utils" | ForEach-Object {
            Copy-Item $_.FullName "$TargetDir\utils\" -Force -Recurse
        }
        Write-Host "  - Installed utils"
    }

    Write-Host "Installation complete!"
}

# Handle help flag
if ($Path -eq "--help" -or $Path -eq "-h") {
    Show-Help
    exit 0
}

# Determine target directory
if ($Path -ne "") {
    $ProjectPath = $Path
    if (-not (Test-Path $ProjectPath -PathType Container)) {
        Write-Error "Error: Directory '$ProjectPath' does not exist"
        exit 1
    }
    $TargetDir = Join-Path $ProjectPath ".opencode"
    Install-ToDirectory $TargetDir
} else {
    $TargetDir = Join-Path $env:USERPROFILE ".opencode"
    Install-ToDirectory $TargetDir
}
