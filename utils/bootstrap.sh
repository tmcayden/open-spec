#!/bin/bash

# Usage: ./bootstrap_agents.sh [root_directory]
ROOT_DIR="${1:-.}"

# Ensure root exists and jump into it
cd "$ROOT_DIR" 2>/dev/null || { echo "Error: $ROOT_DIR not found."; exit 1; }
echo "🚀 Starting Agent Bootstrap in: $(pwd)"

# 1. Get Directories & Sort by Depth
# - git ls-files: Lists only tracked files (automatically respects gitignore).
# - xargs dirname: Converts file paths to folder paths.
# - sort -u: Removes duplicates.
# - sort -r: Reverse sort naturally processes deepest paths first (e.g., 'a/b' comes before 'a').
git ls-files | xargs -n 1 dirname | sort -u | sort -r | while read -r dir; do

    echo "📂 Processing: $dir"

    # 2. Process inside a Subshell (Parent script stays in Root)
    # The ( ... ) syntax creates a sub-process so 'cd' doesn't affect the main loop.
    (
        cd "$dir" || exit

        # --- Dynamic Ignore Generation ---
        # List ignored files (-o -i) and ignored directories (--directory) in CURRENT folder only.
        IGNORED_FILES=$(git ls-files -o -i --exclude-standard --directory | grep -E "^[^/]+/?$" | tr '\n' ',')

        # Combine with defaults
        FINAL_IGNORES="AGENTS.md, .git"
        [ -n "$IGNORED_FILES" ] && FINAL_IGNORES="$FINAL_IGNORES, $IGNORED_FILES"

        # Clean trailing commas
        FINAL_IGNORES="${FINAL_IGNORES%,}"

        # --- INVOKE OPENCODE ---
        # Pipe to /dev/null to suppress agent chatter, remove if debugging
        opencode run \
            -m 'github-copilot/gpt-4.1' \
            --agent 'build' \
            --command 'bootstrap' \
            --message "Files to ignore reading: $FINAL_IGNORES" > /dev/null 2>&1
    )
done

echo "---------------------------------------------------"
echo "✅ Bootstrap complete."
