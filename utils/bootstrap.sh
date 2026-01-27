#!/bin/bash

# ==============================================================================
# Script: bootstrap.sh
# ==============================================================================

START_TIME=$(date +%s)
ROOT="${1:-.}"
STEALTH=false
for arg in "$@"; do [[ "$arg" == "--stealth" || "$arg" == "-Stealth" ]] && STEALTH=true; done

# --- 1. CONFIGURATION ---
if [[ "$OSTYPE" == "darwin"* ]]; then LOGICAL_CORES=$(sysctl -n hw.ncpu); else LOGICAL_CORES=$(nproc 2>/dev/null || echo 2); fi
MAX_CONCURRENT_JOBS=$(( LOGICAL_CORES * 2 ))
[[ $MAX_CONCURRENT_JOBS -lt 2 ]] && MAX_CONCURRENT_JOBS=2

[ ! -d "$ROOT" ] && { echo -e "\033[31m❌ Error: Path '$ROOT' not found.\033[0m"; exit 1; }
ABS_ROOT=$(cd "$ROOT" && pwd)

echo -e "\033[90m⚙️  Configuration: $LOGICAL_CORES cores | Concurrency: $MAX_CONCURRENT_JOBS\033[0m"
echo -e "\033[36m🚀 Starting Agent Bootstrap in: $ABS_ROOT\033[0m"

# --- 2. AGENT EXECUTION LOGIC ---
run_agent() {
    local ignore_str="$1"

    # --- MODE A: REAL AGENT ---
    opencode run \
      -m "github-copilot/gpt-4.1" \
      --agent "build" \
      --command "bootstrap" \
      --message "Files to ignore reading: $ignore_str" > /dev/null 2>&1

    # --- MODE B: SIMULATION (Comment out A and uncomment B to test) ---
    # sleep $(( (RANDOM % 2) + 1 ))
    # touch "AGENTS.md"
}

# --- 3. THE WORKER WRAPPER ---
worker_task() {
    local rel_path="$1"
    cd "$ABS_ROOT/$rel_path" || return

    # Calculate ignore list
    local git_ignored=$(git ls-files -o -i --exclude-standard --directory | grep -v '/' | tr '\n' ',' | sed 's/,$//')
    local ignore_str="AGENTS.md, .git${git_ignored:+, $git_ignored}"

    run_agent "$ignore_str"
}
export -f worker_task
export -f run_agent
export ABS_ROOT # Ensure worker sees the root path

# --- 4. MAPPING ---
cd "$ABS_ROOT" || exit
declare -A pendingChildren parentMap
all_dirs=$(git ls-files | xargs -I {} dirname {} | sort -u)

pendingChildren["."]=0
while read -r dir; do
    [[ -z "$dir" || "$dir" == "." ]] && continue
    [[ -z ${pendingChildren[$dir]} ]] && pendingChildren[$dir]=0
    parent=$(dirname "$dir")
    [[ "$parent" == "." || "$parent" == "/" ]] && parent="."
    [[ -z ${pendingChildren[$parent]} ]] && pendingChildren[$parent]=0
    ((pendingChildren[$parent]++))
    parentMap["$dir"]="$parent"
done <<< "$all_dirs"

TOTAL_DIRS=${#pendingChildren[@]}

# --- 5. PARALLEL ORCHESTRATION (Subdirectories Only) ---
queue=()
for d in "${!pendingChildren[@]}"; do
    [[ "$d" != "." && ${pendingChildren[$d]} -eq 0 ]] && queue+=("$d")
done

running_jobs=0
completed_count=0
declare -A job_pids

echo -e "\033[32m⚡ Processing subdirectories...\033[0m"

while [[ ${#queue[@]} -gt 0 || $running_jobs -gt 0 ]]; do
    while [[ ${#queue[@]} -gt 0 && $running_jobs -lt $MAX_CONCURRENT_JOBS ]]; do
        current_path="${queue[0]}"
        queue=("${queue[@]:1}")
        (worker_task "$current_path") &
        pid=$!
        job_pids[$pid]="$current_path"
        ((running_jobs++))
        echo -e "\033[90m   ▶️ Started: $current_path\033[0m"
    done

    for pid in "${!job_pids[@]}"; do
        if ! kill -0 "$pid" 2>/dev/null; then
            finished_path="${job_pids[$pid]}"
            unset "job_pids[$pid]"
            ((running_jobs--))
            ((completed_count++))

            percent=$(( completed_count * 100 / TOTAL_DIRS ))
            echo -e "\033[32m✅ [$completed_count/$TOTAL_DIRS] ($percent%) Processed: $finished_path\033[0m"

            parent="${parentMap[$finished_path]}"
            if [[ -n "$parent" && "$parent" != "." ]]; then
                ((pendingChildren[$parent]--))
                [[ ${pendingChildren[$parent]} -eq 0 ]] && queue+=("$parent")
            fi
        fi
    done
    sleep 0.1
done

# --- 6. FINAL ROOT PROCESSING (Serial) ---
if [[ $completed_count -lt $TOTAL_DIRS ]]; then
    echo -e "\033[36m🏁 Processing root directory...\033[0m"
    worker_task "."
    ((completed_count++))
    echo -e "\033[32m✅ [$completed_count/$TOTAL_DIRS] (100%) Processed: .\033[0m"
fi

# --- 7. SUMMARY TABLE ---
END_TIME=$(date +%s)
DURATION=$(( END_TIME - START_TIME ))

echo -e "\n\033[1mBOOTSTRAP SUMMARY\033[0m"
echo "---------------------------------------------------"
printf "%-25s : %s\n" "Total Directories" "$TOTAL_DIRS"
printf "%-25s : %s\n" "Agents Generated" "$completed_count"
printf "%-25s : %s seconds\n" "Execution Time" "$DURATION"
echo "---------------------------------------------------"
echo -e "\033[32m✅ All agents generated successfully.\033[0m"
