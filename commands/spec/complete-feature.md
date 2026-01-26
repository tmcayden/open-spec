---
description: Archive a completed feature after all phases pass. Moves feature directory to `.project/archive/`.
model: github-copilot/gpt-4.1
temperature: 0.1
---

Archive a completed feature after all phases pass. Verifies all phases are complete, then moves the feature directory to `.project/archive/`.

## Usage

```bash
/spec:complete-feature # Archive ALL 100% complete features
/spec:complete-feature LAMS-988 # Archive specific feature by ID
```

## Process

### Phase 1: Parse Arguments

**Argument Resolution:**

```bash
# Argument parsing using bash parameters
case $# in
    0)
        # No arguments - archive all completed features
        MODE="ALL"
        TARGET_ID=""
        ;;
    1)
        # One argument - archive specific feature
        MODE="SINGLE"
        TARGET_ID="$1"
        ;;
    *)
        # Too many arguments
        echo "Usage: /spec:complete-feature [FEATURE_ID]"
        echo "Examples:"
        echo "  /spec:complete-feature LAMS-988    # Archive specific feature"
        echo "  /spec:complete-feature             # Archive all completed features"
        exit 1
        ;;
esac
```

**Variables available:**
- `$MODE` - Set to "SINGLE" or "ALL" 
- `$TARGET_ID` - Target feature ID for single mode, empty for all mode

**Validate Base Structure:**

1. Verify `.project/features/` directory exists
2. If archiving all: scan for feature directories
3. If archiving single: verify target feature exists

If validation fails:

```
COMPLETE FEATURE: Cannot Archive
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

No features found to archive.
============================================================
```

### Phase 2: Scan for Completion Status

**For Single Feature Mode:**

**Step 1: Check STATE.md Phase Progress (fast path)**

1. Read `@.project/features/{target_id}/STATE.md`
2. Parse the Phase Progress table
3. Check if ALL phases show `✅ Complete` status
4. If any phase is not complete (`⬜ Pending`, `🔄 In Progress`, etc.), feature is incomplete

**Step 2: Verify with PLAN.md task counts (detailed check)**

1. Read all `@.project/features/{target_id}/phases/*/PLAN.md` files
2. Count total tasks: `- [ ] **[TASK-` and `- [x] **[TASK-` patterns
3. Count completed tasks: `- [x] **[TASK-` patterns
4. Calculate completion percentage

**For All Features Mode:**

1. List all directories in `.project/features/`
2. For each feature directory:
   - First check STATE.md Phase Progress table (fast path)
   - If all phases show `✅ Complete`, verify with PLAN.md scan
   - Calculate completion percentage
3. Filter to only 100% complete features

**Completion Detection:**

A feature is 100% complete when BOTH conditions are met:
- **STATE.md check**: All phases in Phase Progress table show `✅ Complete`
- **PLAN.md check**: Every task checkbox is marked `[x]` (no `[ ]` remain)

The dual-check ensures:
- STATE.md provides fast detection of incomplete features
- PLAN.md provides authoritative task-level verification

**STATE.md Phase Progress Table Format:**

The Phase Progress table uses these status indicators:

| Status | Meaning |
|--------|---------|
| `⬜ Pending` | Phase not started |
| `🔄 In Progress` | Phase currently executing |
| `✅ Complete` | Phase fully complete |
| `❌ Failed` | Phase failed, needs intervention |
| `⏸️ Blocked` | Phase blocked by dependency |

Example STATE.md Phase Progress table:

```markdown
| Phase | Status | Started | Completed |
|-------|--------|---------|-----------|
| Phase 1: Core | ✅ Complete | 2026-01-15 | 2026-01-15 |
| Phase 2: API | ✅ Complete | 2026-01-16 | 2026-01-17 |
| Phase 3: UI | ⬜ Pending | — | —
```

**Grep Patterns:**

Prefer `Grep` for portability (instead of shell `grep`). Example patterns:

**For incomplete tasks:**
- Path: `.project/features/TICKET-ID/phases/`
- Regex: `^\s*- \[ \] \*\*\[TASK-`

**For complete phases in STATE.md:**
- Path: `.project/features/TICKET-ID/STATE.md`
- Regex: `✅ Complete`

### Phase 3: Verify Before Archiving

**For 100% Complete Features:**

Proceed directly to archiving.

**For Incomplete Features (Single Mode Only):**

If user requests archiving a feature that is NOT 100% complete:

```
COMPLETE FEATURE: Confirmation Required
================================================================

Feature TICKET-ID is NOT fully complete.

Current Status:
  [########............] 40% Complete

  | Metric   | Count |
  |----------|-------|
  | Total    | 10    |
  | Complete | 4     |
  | Pending  | 6     |

Incomplete Tasks:
  - [ ] TASK-2.3  Implement validation
  - [ ] TASK-2.4  Add error handling
  - [ ] TASK-3.1  Build UI component
  - [ ] TASK-3.2  Add state management
  - [ ] TASK-3.3  Connect to API
  - [ ] TASK-3.4  Write integration tests

================================================================
WARNING: Archiving incomplete features may lose track of pending work.
================================================================

Reply  yes  to archive anyway, or  no  to cancel.
================================================================
```

**STOP and wait for user confirmation before proceeding.**

### Phase 4: Create Archive Directory

**Directory Structure:**

```
.project/
  features/          # Active features
    TICKET-ID-1/
    TICKET-ID-2/
  archive/           # Completed features (create if missing)
    TICKET-ID-1/
```

**Create Archive Directory:**

`!`mkdir -p .project/archive``

### Phase 5: Move Feature to Archive

**Move Command:**

For each feature being archived:

`!`mv .project/features/TICKET-ID .project/archive/TICKET-ID``

**Verify Move Success:**

After moving, verify:
1. Source directory no longer exists: `.project/features/TICKET-ID`
2. Target directory exists: `.project/archive/TICKET-ID`
3. All files transferred (check file count matches)

### Phase 6: Generate Report

**Single Feature Archive Output:**

```
FEATURE ARCHIVED
================================================================

Feature: TICKET-ID - [Feature Name]
Archived: YYYY-MM-DD HH:MM

================================================================
ARCHIVE SUMMARY
================================================================

| Metric          | Value                         |
|-----------------|-------------------------------|
| Feature ID      | 0001                          |
| Feature Name    | [Name from ROADMAP.md]        |
| Phases          | N                             |
| Total Tasks     | NN                            |
| Completion      | 100%                          |
| Previous Path   | .project/features/TICKET-ID/       |
| Archive Path    | .project/archive/TICKET-ID/        |

===============================================================

Feature TICKET-ID has been archived.
It will no longer appear in active feature lists.

To view archived features: ls .project/archive/
To restore: mv .project/archive/TICKET-ID .project/features/TICKET-ID

================================================================
```

**Multiple Features Archive Output:**

```
FEATURES ARCHIVED
================================================================

Archived: YYYY-MM-DD HH:MM
Features Processed: N

================================================================
ARCHIVED FEATURES
================================================================

| Feature | Name                    | Phases | Tasks | Status   |
|-----------|-------------------------|--------|-------|----------|
| LAMS-988   | User Authentication     | 4      | 16    | Archived |
| KYA-860    | API Rate Limiting       | 2      | 8     | Archived |
| PROJ-245   | Dashboard Widgets       | 3      | 12    | Archived |

================================================================
SUMMARY
================================================================

| Metric              | Value |
|---------------------|-------|
| Features Archived   | 3     |
| Total Phases        | 9     |
| Total Tasks         | 36    |
| Active Remaining    | 2     |

================================================================

Archived features moved to: .project/archive/
They will no longer appear in active feature lists.

To view archived features: ls .project/archive/
To restore a feature: mv .project/archive/TICKET-ID .project/features/TICKET-ID

================================================================
```

**No Features to Archive Output:**

```
COMPLETE FEATURE: Nothing to Archive
================================================================

No 100% complete features found.

Active Features:
| Feature | Name                | Progress |
|-----------|---------------------|----------|
| PROJ-123  | Payment Processing  | 75%      |
| API-456    | Email Notifications | 50%      |

Complete features before archiving, or specify a feature ID
to force-archive an incomplete feature:

  /spec:complete-feature PROJ-123

================================================================
```

## Error Handling

| Scenario | Output |
|----------|--------|
| No features directory | "No features found. Run `/spec:new-feature` first." |
| Feature ID not found | "Feature {NNNN} not found. Available: {list}" |
| Archive directory creation fails | "Failed to create archive directory. Check permissions." |
| Move operation fails | "Failed to move feature {TICKET-ID}. Error: {details}" |
| Feature already in archive | "Feature {TICKET-ID} is already archived." |

**Move Failure Recovery:**

If move fails mid-operation:

```
COMPLETE FEATURE: Archive Failed
================================================================

Error moving feature TICKET-ID to archive.

Error: [specific error message]

Current State:
  Source exists: Yes/No
  Target exists: Yes/No

Recovery Options:
A) Retry the archive operation
B) Manually move: mv .project/features/TICKET-ID .project/archive/TICKET-ID
C) Check file permissions and disk space

No changes have been made to other features.
================================================================
```

## Implementation Notes

**Efficient Completion Check:**

Use grep to quickly determine completion status:

Prefer tool-based counting for portability:

1. Use `Grep` to locate task lines:
   - Total tasks regex: `^\s*- \[[ x]\] \*\*\[TASK-`
   - Completed tasks regex: `^\s*- \[x\] \*\*\[TASK-`
2. Count matches from the Grep results.

(Only use shell pipelines like `grep | wc -l` when you specifically know a POSIX shell is available.)

**Feature Name Extraction:**

Extract feature name from ROADMAP.md:

`@.project/features/TICKET-ID/ROADMAP.md`

The first heading typically contains the feature name.

**Safe Move Operation:**

1. Verify source exists before moving
2. Create archive directory if needed
3. Perform move
4. Verify target exists after move
5. Report success or failure

## Critical Rules

1. **ALWAYS verify completion status** before archiving without confirmation
2. **NEVER archive incomplete features silently** - require explicit user confirmation
3. **ALWAYS create archive directory** if it doesn't exist
4. **VERIFY move success** - confirm source removed and target created
5. **PRESERVE all feature content** - move entire directory, not individual files
6. **REPORT clear summary** - user must know exactly what was archived
7. **PROVIDE restore instructions** - user should know how to undo if needed

## Integration with Other Commands

This command complements:
- `/spec:progress` - Check completion status before archiving
- `/spec:new-feature` - Creates features that will eventually be archived
- `/spec:execute-phase` - Completes phases toward 100%

Typical workflow:
1. `/spec:progress` - Verify feature is 100% complete
2. `/spec:complete-feature TICKET-ID` - Archive the completed feature
3. Continue working on remaining active features
