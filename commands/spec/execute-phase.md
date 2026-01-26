---
description: Execute all tasks in a feature phase using sequence-based parallel execution
model: github-copilot/gpt-4.1
temperature: 0.1
permission:
  task:
    phase-executor: allow
---

Execute all tasks in a feature phase using sequence-based parallel execution.

**State-driven execution:** Read STATE.md to determine current position instead of scanning task files. STATE.md is the single source of truth for progress, decisions, and blockers.

Orchestrator stays lean: read state, load plan, spawn subagents per sequence, update state, collect results. Each subagent loads fresh context and handles its own task execution.

Context budget: ~15% orchestrator, 100% fresh per subagent.

## Execution Context

Files and command outputs available during execution:
- `@CLAUDE.md` — Project-wide context
- `@.project/features/{TICKET-ID}/STATE.md` — Feature state (primary - determines current position)
- `@.project/codebase/STACK.md` — Technology stack (only if needed)
- `@.project/features/{TICKET-ID}/phases/phase-{N}/PLAN.md` — Phase plan to execute

## Execution Process

### 1. Read Feature State

**STATE.md is the source of truth.** Read it first to determine current position:

!`ls ./.project/features/*/STATE.md | sort -r`

Read the latest STATE.md for the target or latest feature:
!`cat .project/features/{TICKET-ID}/STATE.md`

**Extract from STATE.md:**

| Field | Location in STATE.md |
|-------|---------------------|
| Current Phase | `Phase` field in Current Status table |
| Phase Status | Phase Progress table |
| Last Completed Task | `Last completed` in Current Status |
| Blockers | Blockers & Issues table |
| Decisions | Decisions Log table |

**If STATE.md shows phase already complete:** Skip to next incomplete phase or report feature complete.

### 2. Resolve Target Feature and Phase

The user may provide: `$ARGUMENTS`

**Parse feature ID and phase:**
- Format: `TICKET-ID:N` (e.g., `LAMS-988:1`, `KYA-860:2`)
- If only phase number provided: auto-detect latest feature
- If no arguments: use latest feature and current phase from STATE.md

**Argument parsing logic:**
```bash
# Use bash argument parsing
case $# in
    0)
        # No arguments - auto-detect latest feature and current phase
        FEATURE_ID=$(ls -1 .project/features/ 2>/dev/null | sort -r | head -1)
        if [ -z "$FEATURE_ID" ]; then
            echo "No features found. Create one first with /spec:new-feature"
            exit 1
        fi
        # Read current phase from STATE.md
        if [ -f ".project/features/$FEATURE_ID/STATE.md" ]; then
            PHASE_NUM=$(grep "Phase:" ".project/features/$FEATURE_ID/STATE.md" | grep -oE '[0-9]+')
        else
            PHASE_NUM="1"
        fi
        ;;
    1)
        # One argument - check if TICKET-ID:PHASE format or just PHASE
        if echo "$1" | grep -q ":"; then
            # TICKET-ID:PHASE format
            FEATURE_ID="${1%%:*}"
            PHASE_NUM="${1##*:}"
        else
            # Just phase number - auto-detect latest feature
            FEATURE_ID=$(ls -1 .project/features/ 2>/dev/null | sort -r | head -1)
            PHASE_NUM="$1"
        fi
        ;;
    *)
        # Too many arguments
        echo "Usage: /spec:execute-phase [TICKET-ID:]PHASE_NUMBER"
        echo "Examples:"
        echo "  /spec:execute-phase LAMS-988:1  # Feature LAMS-988, phase 1"
        echo "  /spec:execute-phase 1           # Latest feature, phase 1"
        echo "  /spec:execute-phase             # Latest feature, current phase"
        exit 1
        ;;
esac

# Validate feature exists
if [ ! -d ".project/features/$FEATURE_ID" ]; then
    echo "Feature $FEATURE_ID not found!"
    echo "Available features:"
    ls -1 .project/features/ | sort
    exit 1
fi

# Validate phase format
if ! echo "$PHASE_NUM" | grep -qE '^[0-9]+$'; then
    echo "Invalid phase number: $PHASE_NUM"
    echo "Expected format: TICKET-ID:N or N"
    exit 1
fi
```

**Use parsed variables:**
- `$FEATURE_ID` for feature directory
- `$PHASE_NUM` for phase number

**Argument parsing:**
```
IF argument matches "NNNN:N" pattern (e.g., "0001:2"):
    feature_id = NNNN (the 4-digit part)
    phase_num = N (the number after colon)

ELSE IF argument is a single number (e.g., "2"):
    feature_id = from STATE.md or highest numbered feature
    phase_num = the provided number

ELSE IF argument is empty:
    feature_id = from STATE.md current feature
    phase_num = from STATE.md current phase (or first incomplete)
```

**Flag parsing:**
```
IF arguments contain "--commit":
    commit_enabled = true
ELSE:
    commit_enabled = false
```

**STATE.md tells you exactly where to resume.** No scanning needed.

**If you don't find a STATE.md:** loop through each feature and confirm with the user which feature we should execute. If you know the phase number but not the feature number, loop through each feature and confirm with the user which feature we should execute the provided phase for.

### 3. Load Phase Plan

Read the plan file for the target phase:

`@.project/features/{TICKET-ID}/phases/phase-{N}/PLAN.md`

**Extract from PLAN.md:**

| Field | Source |
|-------|--------|
| Tasks | Task sections with `### Task N:` headers |
| Sequence assignments | `sequence:` in task definition or inferred from dependencies |
| Files | `Files:` line per task |
| Verification | `Verify:` line per task |

**Tasks should have pre-assigned sequences** in the plan. If not, compute sequences from dependencies.

### 4. Group by Sequence

**Prefer pre-assigned sequences from PLAN.md.** If tasks have `sequence: N` in their definition, use those.

**Otherwise, compute from dependencies:**
- **Sequence 1:** Tasks with no blockers
- **Sequence 2:** Tasks depending only on Sequence 1
- Continue until all assigned

Report sequence structure to user before execution.

### 5. Execute Sequences

For each sequence in order:
1. Spawn `@phase-executor` for each task in sequence (parallel agent calls)
2. Wait for completion (agent calls block)
3. **Update STATE.md** with completed tasks
4. Proceed to next sequence

### 6. Update STATE.md

After each sequence completes, update the feature's STATE.md:

```markdown
## Current Status

| Field | Value |
|-------|-------|
| **Phase** | Phase {N}: {Name} |
| **Status** | In Progress |
| **Last completed** | TASK-{N}.{X} — {task name} |
| **Blocker** | None |

## Phase Progress

| Phase | Status | Started | Completed |
|-------|--------|---------|-----------|
| Phase 1: Implement | ✅ Complete | 2026-01-15 | 2026-01-15 |
| Phase 2: Test | 🔄 In Progress | 2026-01-20 | — |
| Phase 3: Polish | ⬜ Pending | — | — |

## Task Progress (Phase {N})

| Task | Status | Sequence | Duration |
|------|--------|----------|----------|
| TASK-{N}.1 | ✅ | 1 | 2.3 min |
| TASK-{N}.2 | ✅ | 1 | 1.8 min |
| TASK-{N}.3 | 🔄 | 2 | — |
```

**Track performance metrics:**
- Task start/end timestamps
- Duration per task
- Cumulative phase time

### 7. Mark Phase Complete

When all tasks in phase complete:

1. Update STATE.md phase status to `✅ Complete`
2. Record completion timestamp
3. Commit STATE.md with phase metadata

### 8. Offer Next Steps

Route based on execution status (see below).

## Sequence-Based Parallel Execution

**Before spawning, read file contents.** Context must be gathered before spawning agents:

- `@.project/features/{TICKET-ID}/phases/phase-{N}/PLAN.md` — Phase plan
- `@.project/features/{TICKET-ID}/STATE.md` — Feature state
- `@.project/codebase/STACK.md` — Technology stack

**Spawn all tasks in a sequence with parallel `@phase-executor` calls:**

@phase-executor

**Task:** TASK-{N}.1 — {task title from PLAN.md}

**Commit enabled:** {commit_enabled}

**Plan:**
{plan_content}

**State:**
{state_content}

**Stack:**
{stack_content}

**Instructions:**
- Execute this specific task from the phase plan
- Use the Write tool to modify files as specified
- Use the Read tool to understand existing code
- Follow project conventions from STACK.md and CONVENTIONS.md
- Report any blockers immediately
- Log all decisions in the format:
```
## Decision: {brief description}
{explanation if needed}
```

**On completion:**
- Report: `TASK-{N}.1 complete: {summary}`
- If blocked: Report: `TASK-{N}.1 blocked by: {reason}`
- If failed: Report: `TASK-{N}.1 failed: {error}`

---

@phase-executor

**Task:** TASK-{N}.2 — {task title from PLAN.md}

**Commit enabled:** {commit_enabled}

**Plan:**
{plan_content}

**State:**
{state_content}

**Stack:**
{stack_content}

**Instructions:**
- Execute this specific task from the phase plan
- Use the Write tool to modify files as specified
- Use the Read tool to understand existing code
- Follow project conventions from STACK.md and CONVENTIONS.md
- Report any blockers immediately
- Log all decisions in the format:
```
## Decision: {brief description}
{explanation if needed}
```

**On completion:**
- Report: `TASK-{N}.2 complete: {summary}`
- If blocked: Report: `TASK-{N}.2 blocked by: {reason}`
- If failed: Report: `TASK-{N}.2 failed: {error}`

---

@phase-executor

**Task:** TASK-{N}.3 — {task title from PLAN.md}

**Commit enabled:** {commit_enabled}

**Plan:**
{plan_content}

**State:**
{state_content}

**Stack:**
{stack_content}

**Instructions:**
- Execute this specific task from the phase plan
- Use the Write tool to modify files as specified
- Use the Read tool to understand existing code
- Follow project conventions from STACK.md and CONVENTIONS.md
- Report any blockers immediately
- Log all decisions in the format:
```
## Decision: {brief description}
{explanation if needed}
```

**On completion:**
- Report: `TASK-{N}.3 complete: {summary}`
- If blocked: Report: `TASK-{N}.3 blocked by: {reason}`
- If failed: Report: `TASK-{N}.3 failed: {error}`

All agents in a sequence run in parallel. Each agent invocation blocks until completion.

**No polling.** No background agents. No loops checking status.

## Phase-Executor Prompt Format

When delegating to `@phase-executor` subagent for a task, use this format:

@phase-executor

**Task:** TASK-{N}.X — {Task Title}

**Commit enabled:** {Yes/No}

**Phase Context:**
- Feature: {TICKET-ID}
- Phase: {N} - {Phase Name}
- Plan file: .project/features/{TICKET-ID}/phases/phase-{N}/PLAN.md
- State file: .project/features/{TICKET-ID}/STATE.md

**Task Description:**
[Full description from PLAN.md's task section]

**Target Files:**
[List of files from task's "Files:" field in PLAN.md]

**Context:**
- Stack: [From STACK.md if needed]
- Conventions: [From CONVENTIONS.md if creating new files or functions]
- Decisions: [Relevant decisions from STATE.md Decisions Log]

**Acceptance Criteria:**
- [ ] Code compiles/builds without errors
- [ ] Follows project conventions
- [ ] Files created/modified as specified
- [ ] Verification steps pass

**Constraints:**
- Stay within scope of this specific task
- Do not modify files outside the specified list unless necessary
- Report any blockers before proceeding
- Log decisions in structured format for STATE.md update

**On completion:** Report task status (complete/blocked/failed)

## Handle Failures

When a task fails:
1. **Log the failure** in STATE.md Blockers & Issues table
2. **Do NOT retry automatically** (follow 2-attempt rule)
3. **Check dependent tasks** - mark them as blocked in STATE.md
4. **Continue with independent tasks** in remaining sequences
5. **Report at end** with failure summary

**Update STATE.md on failure:**
```markdown
## Blockers & Issues

| Issue | Status | Resolution |
|-------|--------|------------|
| TASK-1.3 build error: CS0246 | 🔴 Active | Awaiting manual fix |

## Task Progress (Phase {N})

| Task | Status | Sequence | Duration |
|------|--------|----------|----------|
| TASK-{N}.1 | ✅ | 1 | 2.3 min |
| TASK-{N}.2 | ✅ | 1 | 1.8 min |
| TASK-{N}.3 | ❌ Failed | 2 | — |
| TASK-{N}.4 | ⏸️ Blocked | 3 | — |
```

**Failure tracking table:**

| Task ID | Error | Blocked Tasks | Status |
|---------|-------|---------------|--------|
| TASK-1.3 | Build error: CS0246 | TASK-1.4, TASK-1.5 | Needs manual fix |

## Route Based on Status

Output this markdown directly (not as a code block). Route based on status:

| Status | Route |
|--------|-------|
| `gaps_found` | Route C (gap closure) |
| `partial_complete` | Route D (recovery options) |
| `passed` + more phases | Route A (next phase) |
| `passed` + last phase | Route B (feature complete) |

---

**Route A: Phase complete, more phases remain**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► PHASE {N} COMPLETE ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Feature {TICKET-ID} - Phase {N}: {Name}**

{X} tasks executed
All tasks verified ✓

───────────────────────────────────────────────────────────────

## ▶ Next Up

**Phase {N+1}: {Name}** — {Description from ROADMAP}

/spec:execute-phase {N+1} — execute next phase

<sub>/clear first → fresh context window</sub>

───────────────────────────────────────────────────────────────
```

---

**Route B: Phase complete, feature finished**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► FEATURE COMPLETE 🎉
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Feature {TICKET-ID}: {Feature Name}**

{N} phases completed
All phase goals verified ✓

───────────────────────────────────────────────────────────────

## ▶ Next Up

**Complete feature** — final validation and cleanup

/spec:complete-feature {TICKET-ID}

<sub>/clear first → fresh context window</sub>

───────────────────────────────────────────────────────────────
```

---

**Route C: Gaps found — need additional work**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► PHASE {N} GAPS FOUND ⚠
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Phase {N}: {Name}**

Score: {X}/{Y} tasks complete
Report: .project/features/{TICKET-ID}/STATE.md

### What's Missing

{List incomplete/blocked tasks from STATE.md}

───────────────────────────────────────────────────────────────

## ▶ Next Up

**Execute gaps** — complete remaining tasks

/spec:execute-phase {N} --gaps-only

<sub>/clear first → fresh context window</sub>

───────────────────────────────────────────────────────────────
```

---

**Route D: Failure encountered — recovery options**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► EXECUTION PAUSED ⚠
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Failed Task:** [TASK-N.X] [Title]

**Error:**
{Error message}

**Impact:**
- Blocked tasks: {list}
- Remaining independent tasks: {list}

───────────────────────────────────────────────────────────────

## Options

A) **Fix manually** - Address the error, then run `/spec:execute-phase` again
B) **Skip and continue** - Mark as known issue, execute remaining independent tasks
C) **Abort phase** - Stop execution, review STATE.md for status

**Progress so far:** {X} of {Y} tasks complete

───────────────────────────────────────────────────────────────
```

## Handle Discoveries During Execution

1. **Auto-fix bugs** - Fix immediately, document in task completion
2. **Auto-add critical** - Security/correctness gaps, add and document
3. **Auto-fix blockers** - Can't proceed without fix, do it and document
4. **Ask about architectural** - Major structural changes, stop and ask user

Only rule 4 requires user intervention.

## Commit Guidelines

**Commits are only created when `--commit` flag is passed.**

When commit is enabled:

**Per-Task Commits:**

After each task completes:
1. Stage only files modified by that task
2. Commit with format: `{type}({phase}-{task}): {task-name}`
3. Types: feat, fix, test, refactor, perf, chore
4. Record commit hash in STATE.md

**Phase Completion Commit:**

After all tasks in phase complete:
1. Stage: STATE.md, PLAN.md (if updated)
2. Commit with format: `docs({phase}): complete {phase-name} phase`

**NEVER use:**
- `git add .`
- `git add -A`
- Broad directory staging

**Always stage files individually.**

When commit is NOT enabled:
- Do NOT stage any files
- Do NOT create any commits
- Task validation and STATE.md updates still occur
- User is responsible for committing changes manually

## Error Handling Reference

| Scenario | Action |
|----------|--------|
| STATE.md not found | "Feature STATE.md not found. Run `/spec:new-feature` first." |
| PLAN.md not found | "Phase {N} not planned. Run `/spec:plan {feature_id}` first." |
| Phase already complete | "Phase {N} is already complete. Try `/spec:execute-phase {N+1}` for next phase." |
| All phases complete | "All phases complete for feature {TICKET-ID}. Run `/spec:complete-feature`." |
| Agent not available | Fall back to generic Task execution |
| Build fails after task | Mark task failed in STATE.md, continue with independent tasks |
| Circular dependency | Report: "Circular dependency detected: TASK-X -> TASK-Y -> TASK-X" |
| Task has unknown blocker | Report: "Unknown blocking task {ID}. Check PLAN.md for typos." |

## Success Criteria

- [ ] All incomplete tasks in phase executed
- [ ] Each task marked complete in STATE.md Task Progress table
- [ ] Phase status updated in STATE.md Phase Progress table
- [ ] Performance metrics recorded (duration per task)
- [ ] Decisions logged in STATE.md Decisions Log
- [ ] Files committed per commit rules (if --commit flag passed)
- [ ] User informed of next steps

## Critical Rules

1. **ALWAYS read STATE.md first** - It's the source of truth for current position
2. **NEVER run tasks out of dependency order** - Respect sequence assignments and "Blocked by" constraints
3. **ALWAYS update STATE.md after each sequence** - Keep progress, decisions, and blockers current
4. **ALWAYS use sequence-based execution** - Group independent tasks for parallelism
5. **NEVER retry failed tasks more than once** - Escalate to user
6. **ALWAYS report blocked tasks** - Transparency prevents wasted effort
7. **PREFER `phase-executor` subagent** - Better context isolation per task
8. **LOG decisions** - Any choices made during execution go in STATE.md Decisions Log

Begin execution now. Start by reading STATE.md to determine current position.
