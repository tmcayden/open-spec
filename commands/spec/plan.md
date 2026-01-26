---
description: Break down a feature's ROADMAP.md phases into detailed PLAN.md files by spawning planner agents
subtask: true
model: openrouter/deepseek/deepseek-r1-distill-llama-70b
temperature: 0.1
permission:
  task:
    phase-planner: allow
---

Transform high-level phases from a feature's ROADMAP.md into detailed, executable PLAN.md files.

**Orchestrator role:** Parse arguments, validate feature, extract phases from ROADMAP.md, spawn one planner agent per phase, collect results, present summary.

**Why subagents:** Planning burns context fast. Each phase gets a fresh planner agent with full context budget. Orchestrator maintains state between agents.

**One agent per phase:** The planner agent creates ONE PLAN.md. This command spawns N planner agents for N phases.

## Arguments

- `feature-id` — Feature ID (ticket ID like "LAMS-988", "KYA-860"), auto-detects latest if not provided
- `--force` — Overwrite existing PLAN.md files
- `--phase N` — Plan only phase N (skip others)

## Execution Context

Files and command outputs available during execution:
- `@.project/codebase/STACK.md` — Technology stack
- `@.project/codebase/STRUCTURE.md` — Project structure
- `@.project/codebase/CONVENTIONS.md` — Code conventions
- `!`ls .project/codebase/` — Verify codebase reference files exist
- `!`ls -1 .project/features/ | sort -r | head -1` — Detect latest feature (by modification time)
- `!`ls .project/features/{FEATURE_ID}/ROADMAP.md` — Validate feature ROADMAP exists

## Process

## Phase 1: Validate Environment

`!`ls .project/codebase/ 2>/dev/null`

**If `.project/codebase/` not found:** Error - "Run `/spec:new-project` first to create codebase reference files."

**If `.project/features/` not found:** Error - "Run `/spec:new-feature` first to create a feature specification."

## Phase 2: Parse Arguments

**Argument parsing logic:**
```bash
# Initialize variables
FEATURE_ID=""
FORCE_FLAG=""
PHASE_FLAG=""

# Parse arguments using bash parameter processing
while [[ $# -gt 0 ]]; do
    case $1 in
        --force)
            FORCE_FLAG="--force"
            shift
            ;;
        --phase)
            if [[ $# -lt 2 ]]; then
                echo "Error: --phase requires a number"
                exit 1
            fi
            PHASE_FLAG="--phase $2"
            shift 2
            ;;
        -*)
            echo "Error: Unknown option $1"
            echo "Usage: /spec:plan [FEATURE_ID] [--force] [--phase N]"
            exit 1
            ;;
        *)
            if [[ -z "$FEATURE_ID" ]]; then
                FEATURE_ID="$1"
            else
                echo "Error: Multiple feature IDs provided"
                exit 1
            fi
            shift
            ;;
    esac
done

# If no feature ID provided, detect latest
if [[ -z "$FEATURE_ID" ]]; then
    FEATURE_ID=$(ls -1 .project/features/ 2>/dev/null | sort -r | head -1)
    if [[ -z "$FEATURE_ID" ]]; then
        echo "No features found. Create one first with /spec:new-feature"
        exit 1
    fi
fi
```

**Variables available:**
- `$FEATURE_ID` - Target feature identifier
- `$FORCE_FLAG` - Set to "--force" if present, empty otherwise  
- `$PHASE_FLAG` - Set to "--phase N" if present, empty otherwise

## Phase 3: Validate Feature

`!`ls .project/features/{FEATURE_ID}/ROADMAP.md 2>/dev/null``

**If not found:** Error with available features list.

**If found:** Read ROADMAP.md to extract feature name and phases.

### Phase 4: Extract Phases from ROADMAP.md

Read the target feature's ROADMAP.md.

**Phase detection patterns:**
- `### Phase 1: [Name]`
- `### Phase 2: [Name]`
- `## Phase N - [Name]`
- `## Step N: [Name]`

**For each phase, extract:**

| Field | Source |
|-------|--------|
| Phase Number | Numeric identifier (1, 2, 3...) |
| Phase Name | Title after colon/dash |
| Description | Content under phase heading |
| Mentioned Files | File paths referenced |
| Dependencies | Other phases this depends on |

Store phases in memory for orchestration loop.

## Phase 5: Check Existing Plans

`!`ls .project/features/{FEATURE_ID}/phases/phase-*/PLAN.md 2>/dev/null``

**If plans exist AND `--force` NOT set:**
- Display: `Existing plans found. Use --force to regenerate.`
- List existing plan files
- Offer: 1) Add missing phases only, 2) Force regenerate all, 3) Abort

## Phase 6: Create Directory Structure

`!`mkdir -p .project/features/{FEATURE_ID}/phases/phase-{N}``

## Phase 7: Read Context Files

Read and store context for the phase-planner subagent:
- `@.project/codebase/STACK.md`
- `@.project/codebase/STRUCTURE.md`
- `@.project/codebase/CONVENTIONS.md`
- `@.project/features/{FEATURE_ID}/ROADMAP.md`
- `@.project/features/{FEATURE_ID}/STATE.md`

### Phase 8: Planning Loop

For each phase (or single phase if `--phase N` specified):

**Display Progress Banner:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 PLANNING ► PHASE {N}: {Phase Name}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

◆ Spawning planner agent...
```

**Build Planner Prompt:**

```markdown
<planning_context>

**Feature:** {feature_id} - {feature_name}
**Phase:** {phase_number} - {phase_name}

**Phase Description:**
{phase_description_from_roadmap}

**Technology Stack:**
{stack_content}

**Project Structure:**
{structure_content}

**Code Conventions:**
{conventions_content}

**Full Roadmap (for dependency awareness):**
{roadmap_content}

**Feature State (if exists):**
{state_content}

</planning_context>

<output_requirements>
Write PLAN.md to: .project/features/{feature_id}/phases/phase-{N}/PLAN.md

The plan must be an executable prompt with:
- Objective (what and why)
- Must-haves (goal-backward methodology)
- 2-3 tasks max (each 15-30 min Claude execution time)
- Each task has: <files>, <action>, <verify>, <done>
- Dependency graph with execution sequences
- Verification checklist

**IMPORTANT:** Use the Write tool to create the PLAN.md file. Do not just output the content.
</output_requirements>

<constraints>
- Plan for ONE phase only
- Stay under 50% context budget when executed
- Tasks must be specific enough for Claude to implement without clarification
- Use exact file paths from project structure
</constraints>
```

**Spawn Planner Agent:**

Use the Task tool to invoke the phase-planner subagent:

```
@phase-planner

<planning_context>

**Feature:** {feature_id} - {feature_name}
**Phase:** {phase_number} - {phase_name}

**Phase Description:**
{phase_description_from_roadmap}

**Technology Stack:**
{stack_content}

**Project Structure:**
{structure_content}

**Code Conventions:**
{conventions_content}

**Full Roadmap (for dependency awareness):**
{roadmap_content}

**Feature State (if exists):**
{state_content}

</planning_context>

<output_requirements>
Write PLAN.md to: .project/features/{feature_id}/phases/phase-{N}/PLAN.md

The plan must be an executable prompt with:
- Objective (what and why)
- Must-haves (goal-backward methodology)
- 2-3 tasks max (each 15-30 min Claude execution time)
- Each task has: <files>, <action>, <verify>, <done>
- Dependency graph with execution sequences
- Verification checklist

**IMPORTANT:** Use the Write tool to create the PLAN.md file. Do not just output the content.
</output_requirements>

<constraints>
- Plan for ONE phase only
- Stay under 50% context budget when executed
- Tasks must be specific enough for Claude to implement without clarification
- Use exact file paths from project structure
</constraints>
```

**Handle Planner Return:**

**On success:**
- Display: `Phase {N} planned. PLAN.md created.`
- Store result for summary

**On error:**
- Display error details
- Offer: 1) Retry with more context, 2) Skip phase, 3) Abort

### Phase 9: Present Final Status

After all phases planned, display summary:

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 PLANNING COMPLETE ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Feature:** {TICKET-ID} - {Feature Name}
**Phases Planned:** {N}

| Phase | Name | Tasks | Status |
|-------|------|-------|--------|
| 1 | {Name} | {N} | ✓ Planned |
| 2 | {Name} | {N} | ✓ Planned |
| 3 | {Name} | {N} | ✓ Planned |

**Files Created:**
- .project/features/{TICKET-ID}/phases/phase-1/PLAN.md
- .project/features/{TICKET-ID}/phases/phase-2/PLAN.md
- .project/features/{TICKET-ID}/phases/phase-3/PLAN.md

───────────────────────────────────────────────────────────────

## ▶ Next Up

**Execute Phase 1** — run the first plan

/spec:execute-phase {TICKET-ID}:1

<sub>/clear first → fresh context window</sub>

───────────────────────────────────────────────────────────────

**Also available:**
- `@.project/features/{TICKET-ID}/phases/phase-1/PLAN.md` — review plan
- `/spec:plan {TICKET-ID} --phase 2` — re-plan specific phase
- `/spec:plan {TICKET-ID} --force` — regenerate all plans

───────────────────────────────────────────────────────────────

## Error Handling

| Scenario | Action |
|----------|--------|
| `.project/codebase/` missing | "Run `/spec:new-project` first to create codebase reference files." |
| `.project/features/` missing | "Run `/spec:new-feature` first to create a feature specification." |
| Feature ID not found | "Feature {arg} not found. Available: {list}. Use `/spec:plan` without argument for latest." |
| ROADMAP.md missing | "Feature {TICKET-ID} has no ROADMAP.md. Create one with `/spec:new-feature`." |
| No phases detected | "Could not detect phases in ROADMAP.md. Ensure phases follow `### Phase N: Name` format." |
| Plans exist (no --force) | "Plans already exist. Use `--force` to regenerate or `--phase N` for specific phase." |
| Planner agent fails | Log error, offer retry/skip/abort options |

## Success Criteria

- [ ] `.project/codebase/` validated
- [ ] `.project/features/` validated
- [ ] Feature ID resolved (argument or auto-detect)
- [ ] ROADMAP.md found and parsed
- [ ] Phases extracted from roadmap
- [ ] Phase directories created
- [ ] phase-planner subagent invoked for each phase
- [ ] PLAN.md created for each phase
- [ ] User sees progress between agent spawns
- [ ] Summary displayed with next steps
