---
description: Show spec progress across phases and tasks under `.project/features/{TICKET-ID}/`. Use to see what s done, what s blocked, and the next actionable task.
model: github-copilot/gpt-4.1
temperature: 0.1
---

**Creates:**
- Terminal output showing feature progress across all phases
- Task completion counts and percentages
- Next actionable task identification

**After this command:** Run `/spec:execute-task` with the highlighted next task to continue implementation.

## Execution Context

Files and command outputs available during execution:
- `@.project/features/{TICKET-ID}/phases/*/PLAN.md` — Phase plans with task entries
- `@.project/features/{TICKET-ID}/STATE.md` — Feature state (if exists)
- `!`ls .project/features/` — List feature directories
- `!`ls .project/features/{TICKET-ID}/phases/phase-*/PLAN.md` — Find plan files

## Process

## Phase 1: Locate

**Locate feature directory:**

```bash
# Argument parsing using bash parameters
case $# in
    0)
        # No arguments - auto-detect latest feature
        TARGET_FEATURE=$(ls -1 .project/features/ 2>/dev/null | sort -r | head -1)
        if [ -z "$TARGET_FEATURE" ]; then
            echo "No features found. Create one first with /spec:new-feature"
            exit 1
        fi
        ;;
    1)
        # One argument - use provided feature ID
        TARGET_FEATURE="$1"
        ;;
    *)
        # Too many arguments
        echo "Usage: /spec:progress [FEATURE_ID]"
        echo "Examples:"
        echo "  /spec:progress LAMS-988    # Show progress for LAMS-988"
        echo "  /spec:progress            # Show progress for latest feature"
        exit 1
        ;;
esac

TARGET_PATH=".project/features/$TARGET_FEATURE"
```

**Validation:**
1. Verify `.project/features/` directory exists
2. Verify target feature directory exists
3. Verify `phases/` subdirectory exists

If any validation fails:
```text
PROGRESS: Cannot Display
============================================================
Error: [specific missing item]
Required structure:
.project/
  features/
    TICKET-ID/
      ROADMAP.md
      phases/
        phase-N/
          PLAN.md
Run `/spec:new-feature` to create a feature specification.
============================================================
```

Exit.

## Phase 2: Scan

**Scan all phases:**

Find all `PLAN.md` files: `.project/features/*/phases/*/PLAN.md`

**Discovery Process:**
1. List all `phase-*` directories under the feature
2. Sort numerically (phase-1, phase-2, phase-3, ...)
3. Read each `@.project/features/{TICKET-ID}/phases/phase-*/PLAN.md` file

**Extract Phase Metadata:**

For each phase PLAN.md, extract:
- Phase number and name (from `# Phase N: [Name]`)
- Status line (from `> Status: [status]`)

## Phase 3: Parse

**Parse tasks:**

Scan each `@.project/features/{TICKET-ID}/phases/phase-*/PLAN.md` for task entries:
```text
- [ ] **[TASK-N.X]** [Title] → Pending
- [x] **[TASK-N.X]** [Title] → Complete
```

Also detect:
- `Blocked by:` field for blocked status
- `Estimate:` field for sizing (S/M/L)

**Task States:**

| Checkbox | Blocked By | Status |
|----------|------------|--------|
| `[ ]` | None | Pending |
| `[ ]` | Has incomplete blockers | Blocked |
| `[x]` | Any | Complete |

**Task Counting Patterns:**

Use Grep for portability:
- Completed tasks regex: `^\s*- \[x\] \*\*\[TASK-`
- Pending tasks regex: `^\s*- \[ \] \*\*\[TASK-`

Count matches from the Grep results (rather than shell `grep -c`).

## Phase 4: Calculate

**Calculate progress:**

**Metrics to Compute:**

| Metric | Calculation |
|--------|-------------|
| Total Tasks | Count all task entries |
| Completed | Count `[x]` checkboxes |
| Pending | Count `[ ]` with no blockers |
| Blocked | Count `[ ]` with incomplete blockers |
| Progress % | (Completed / Total) * 100 |

**Phase-Level Metrics:**

For each phase:
- Task count
- Completion count
- Phase status (Not Started / In Progress / Complete)

## Phase 5: Report

**Present status report:**

```text
SPEC PROGRESS
============================================================
Feature: TICKET-ID - [Feature Name]
Updated: YYYY-MM-DD HH:MM
============================================================

OVERALL PROGRESS
============================================================
[##########..........] 50% Complete

| Metric   | Count |
|------------|-------|
| Total     | 20    |
| Complete  | 10    |
| Pending   | 6     |
| Blocked   | 4     |
============================================================

PHASE BREAKDOWN
============================================================

PHASE 1: [Phase Name] [COMPLETE]
------------------------------------------------------------------
[x] TASK-1.1 Create user model
[x] TASK-1.2 Add repository interface
[x] TASK-1.3 Implement repository
[x] TASK-1.4 Write unit tests

PHASE 2: [Phase Name] [IN PROGRESS]
------------------------------------------------------------------
[x] TASK-2.1 Create API controller
[x] TASK-2.2 Add endpoint routing
[ ] TASK-2.3 Implement validation <- NEXT
[ ] TASK-2.4 Add error handling [blocked by 2.3]

PHASE 3: [Phase Name] [NOT STARTED]
------------------------------------------------------------------
[ ] TASK-3.1 Build UI component [blocked by 2.4]
[ ] TASK-3.2 Add state management [blocked by 3.1]
[ ] TASK-3.3 Connect to API [blocked by 3.2]
[ ] TASK-3.4 Write integration tests [blocked by 3.3]

============================================================

NEXT ACTION
============================================================
Next Task: TASK-2.3 - Implement validation
Run: /spec:execute-task TASK-2.3
============================================================
```

**Progress Bar Generation:**

Use ASCII progress bar with 20 segments:
```text
0% [....................]
25% [#####...............]
50% [##########..........]
75% [###############.....]
100% [####################]
```

**Status Badges:**

| Status | Badge |
|--------|-------|
| Complete | `[COMPLETE]` |
| In Progress | `[IN PROGRESS]` |
| Not Started | `[NOT STARTED]` |
| Blocked | `[BLOCKED]` |

**Task Line Format:**
```text
Complete: [x] TASK-N.X [Title]
Pending: [ ] TASK-N.X [Title] <- NEXT (if first unblocked)
Blocked: [ ] TASK-N.X [Title] [blocked by N.Y]
```

## Phase 6: Route

**Determine next action:**

**Next Task Detection:**

Find first unblocked pending task:
1. Scan phases in order (phase-1, phase-2, ...)
2. In each phase, find first `- [ ] **[TASK-`
3. Check if task has `Blocked by:` field
4. If blocked, check if blockers are complete
5. First unblocked pending task is NEXT

**Route based on status:**

| Condition | Meaning | Action |
|-----------|---------|--------|
| Pending tasks exist | Work to do | Show next task with `/spec:execute-task` |
| All tasks complete | Phase done | Celebrate and suggest review |
| All blocked | Dependency issue | Highlight blockers |

**Route A: Tasks pending**
```text
---
## ▶ Next Up

**TASK-N.X: [Task Title]** — [task description]

`/spec:execute-task TASK-N.X`
---
```

**Route B: All complete**
```text
---
## 🎉 All Tasks Complete

All {N} tasks finished! Feature implementation finished. Ready for review and deployment.
---
```

**Route C: All blocked**
```text
---
## ⚠ All Tasks Blocked

No executable tasks available. Review blockers and resolve dependencies.
---
```

## Phase 7: Edge Cases

**Handle edge cases:**

| Scenario | Output |
|----------|--------|
| No features directory | No features found. Run `/spec:new-feature` first. |
| Feature not found | Feature {TICKET-ID} not found. Available: {list} |
| No phases directory | Feature {TICKET-ID} has no phases. Run `/spec:plan` first. |
| No PLAN.md files | No plan files found. Run `/spec:plan {TICKET-ID}` to create them. |
| All tasks complete | Show 100% with celebration message |

## Phase 8: Compact Output

**For quick status checks, support a compact view:**
```text
PROGRESS: TICKET-ID - [Feature Name]
================================
Phase 1: [####] 4/4 COMPLETE
Phase 2: [##..] 2/4 IN PROGRESS <- Current Phase
Phase 3: [....] 0/4 NOT STARTED
================================
Total: 50% (10/20 tasks)
Next: TASK-2.3
```

## Success Criteria

- [ ] Feature directory located and validated
- [ ] All phases scanned with accurate task counts
- [ ] Progress percentage calculated correctly
- [ ] Blocked tasks clearly identified with blockers shown
- [ ] Next actionable task highlighted with `<- NEXT`
- [ ] Visual progress bar reflects completion percentage
- [ ] Smart routing to appropriate next command
- [ ] Clear error messages for missing structure
