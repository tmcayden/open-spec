#!/bin/bash
# Open Code Framework Installation Script
#
# This script will install open-code agents, commands, tools, and utils
# to either a project's .opencode/ folder or ~/.opencode/

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAGING_DIR="$SCRIPT_DIR"

show_help() {
    echo "Open Code Framework Installation Script"
    echo ""
    echo "Installs open-code to ~/.opencode/ or to a project's .opencode/ directory."
    echo ""
    echo "Usage:"
    echo "  ./install.sh [path]    # Install to project's .opencode/ (or ~/.opencode/ if no path)"
    echo "  ./install.sh --help    # Show this help message"
    echo ""
    echo "Arguments:"
    echo "  [path]             Optional path to a project directory."
    echo "                     If provided, files are installed to <path>/.opencode/"
    echo "                     If omitted, files are installed to ~/.opencode/"
}

install_to_directory() {
    local target_dir="$1"

    echo "Installing Open Code Framework to: $target_dir"

    # Added 'utils' to the directory creation list
    mkdir -p "$target_dir"/{commands,agents,tools,utils}

    if [ -d "$STAGING_DIR/commands" ]; then
        cp -r "$STAGING_DIR/commands"/* "$target_dir/commands/" 2>/dev/null || true
        echo "  - Installed commands"
    fi

    if [ -d "$STAGING_DIR/agents" ]; then
        cp -r "$STAGING_DIR/agents"/* "$target_dir/agents/" 2>/dev/null || true
        echo "  - Installed agents"
    fi

    if [ -d "$STAGING_DIR/tools" ]; then
        cp -r "$STAGING_DIR/tools"/* "$target_dir/tools/" 2>/dev/null || true
        echo "  - Installed tools"
    fi

    if [ -d "$STAGING_DIR/utils" ]; then
        cp -r "$STAGING_DIR/utils"/* "$target_dir/utils/" 2>/dev/null || true
        echo "  - Installed utils"
    fi

    echo "Installation complete!"
}

if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    show_help
    exit 0
fi

if [ -n "$1" ]; then
    PROJECT_PATH="$1"
    if [ ! -d "$PROJECT_PATH" ]; then
        echo "Error: Directory '$PROJECT_PATH' does not exist"
        exit 1
    fi
    TARGET_DIR="$PROJECT_PATH/.opencode"
    install_to_directory "$TARGET_DIR"
else
    TARGET_DIR="$HOME/.opencode"
    install_to_directory "$TARGET_DIR"
fi
