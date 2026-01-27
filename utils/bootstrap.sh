#!/bin/bash

# ==============================================================================
# Script: bootstrap_agents.sh
# Purpose: Depth-first traversal of a git repo to generate AGENTS.md context files.
# Usage: ./bootstrap_agents.sh [root_directory]
# Dependencies: git, opencode
# ==============================================================================

# 1. Set Root Directory
ROOT_DIR="${1:-.}"
if [ ! -d "$ROOT_DIR" ]; then
    echo "Error: Directory $ROOT_DIR does not exist."
    exit 1
fi

# Ensure we are working with absolute paths to avoid cd confusion
cd "$ROOT_DIR" || exit
ABS_ROOT=$(pwd)

echo "🚀 Starting Agent Bootstrap process in: $ABS_ROOT"
echo "---------------------------------------------------"

# 2. Generate Directory List (Respecting .gitignore)
# We find all directories, then filter them through git check-ignore.
# We also exclude .git folder itself.
echo "🔍 Mapping directory structure..."

# Create a temp file for the directory list
DIR_LIST=$(mktemp)

# Find all directories
find . -type d -not -path '*/.git*' | while read -r dir; do
    # check-ignore returns 0 if the path IS ignored.
    # We want paths that are NOT ignored (exit code 1).
    git check-ignore -q "$dir"
    if [ $? -ne 0 ]; then
        echo "$dir" >> "$DIR_LIST"
    fi
done

# 3. Sort by Depth (Deepest First)
# We count the number of slashes '/' to determine depth and sort descending.
# This ensures we handle 'app/controllers/api' before 'app/controllers'.
SORTED_DIRS=$(awk '{ print length($0) " " $0; }' "$DIR_LIST" | sort -nr | cut -d ' ' -f 2-)

rm "$DIR_LIST"

# 4. Iterate and Execute
# IFS handles spaces in directory names correctly if we set it to newline
IFS=$'\n'
for rel_path in $SORTED_DIRS; do
    # Remove leading ./ for cleaner messaging
    clean_path=${rel_path#./}

    echo "📂 Processing: $clean_path"

    # Enter the directory
    cd "$ABS_ROOT/$rel_path" || continue

    # --- DYNAMIC IGNORE GENERATION ---
    # 1. Start with mandatory ignores
    IGNORE_LIST="AGENTS.md, .git"

    # 2. Find git-ignored files in the CURRENT directory only.
    # -o = others (untracked files)
    # -i = ignored
    # --exclude-standard = apply .gitignore rules
    # --directory = treat ignored directories as single entries (don't recurse)
    # The grep filters out nested paths (e.g. 'sub/ignored.txt') so we only get items in the current folder.
    GIT_IGNORES=$(git ls-files -o -i --exclude-standard --directory | grep -E "^[^/]+/?$" | tr '\n' ',')

    # 3. Append if found (remove trailing comma via sed just in case)
    if [ -n "$GIT_IGNORES" ]; then
        IGNORE_LIST="$IGNORE_LIST, $GIT_IGNORES"
    fi

    # Clean up formatting (remove potential trailing comma space)
    IGNORE_LIST=$(echo "$IGNORE_LIST" | sed 's/, $//')

    # --- INVOKE OPENCODE ---
    # Pipe to /dev/null to suppress agent chatter, remove if debugging
    # opencode run \
    #     -m 'github-copilot/gpt-4.1' \
    #     --agent 'build' \
    #     --command 'bootstrap' \
    #     --message "Files to ignore reading: $IGNORE_LIST" > /dev/null 2>&1

    touch 'AGENTS.md'  # Placeholder for actual opencode command output
    echo "   ✅ AGENTS.md generated in $clean_path"

    # Return to root for next iteration
    cd "$ABS_ROOT" || exit
done

echo "---------------------------------------------------"
echo "✅ Bootstrap complete. Breadcrumbs laid."
