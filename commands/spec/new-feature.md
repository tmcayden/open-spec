---
description: Create a new feature specification with auto-numbered directory and ROADMAP.md
---

Create a new feature specification directory with a comprehensive ROADMAP.md that guides implementation.

**Creates:**
- `.project/features/NNNN/ROADMAP.md` — feature implementation plan
- `.project/features/NNNN/STATE.md` — feature execution state and progress tracking

**Prerequisites:** Run `/spec:new-project` first to create codebase reference files.

**After this command:** Review the ROADMAP.md and run `/spec:execute-phase 1` to begin implementation.

## Execution Context

### Stage 1 (Minimal)

- Project CLAUDE.md: @CLAUDE.md
- Existing features: No features directory yet


### Stage 2 (Load Only When Writing ROADMAP.md)

- Technology Stack: @.project/codebase/STACK.md
- Project Structure: @.project/codebase/STRUCTURE.md
- Code Conventions: @.project/codebase/CONVENTIONS.md
- Architecture Overview: @.project/codebase/ARCHITECTURE.md

## Process

## Phase 1: Prerequisites Check

**MANDATORY FIRST STEP — Execute these checks before ANY user interaction:**

1. **Verify `.project/codebase/` exists:**
   `!`[ ! -d .project/codebase ] && echo "ERROR: Please run /spec:new-project first to create codebase reference files." && exit 1``

2. **Determine the next feature number:**
   `!`LAST=$(ls -1 .project/features 2>/dev/null | grep -E '^[0-9]{4}$' | sort -n | tail -1); if [ -z "$LAST" ]; then NEXT="0001"; else NEXT=$(printf "%04d" $((10#$LAST + 1))); fi; echo "Next feature number: $NEXT"``

**If prerequisites fail:** Inform the user: "Please run `/spec:new-project` first to create codebase reference files." Stop execution.

## Phase 2: Gather Requirements

**Display stage banner:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► GATHERING REQUIREMENTS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

The user has provided: `$ARGUMENTS`

**If the argument is vague or missing, ask clarifying questions:**
- What problem does this feature solve?
- Who are the target users?
- What are the key acceptance criteria?

**Follow the thread:**

Based on what they said, ask follow-up questions that dig into their response. Keep following threads until you have:
- Clear understanding of the problem
- Defined scope boundaries
- Key acceptance criteria
- Known constraints or dependencies

## Phase 3: Create Feature Directory

`!`mkdir -p .project/features/NNNN``

## Phase 4: Create ROADMAP.md

**Display stage banner:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► CREATING ROADMAP
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

**Read codebase context files** to understand the project, then create `.project/features/NNNN/ROADMAP.md`:

```markdown
# Feature NNNN: [Feature Name]

> Created: YYYY-MM-DD
> Status: Draft

## Overview

[Clear, concise description of the feature - what it does and why it matters]

## Problem Statement

[What problem does this solve? Why is it needed?]

## User Stories

- As a [user type], I want to [action] so that [benefit]
- ...

---

## Codebase Context

### Technology Stack
[Summarize relevant technologies from STACK.md that apply to this feature]

### Relevant Directories
[List directories from STRUCTURE.md where changes will likely occur]

### Conventions to Follow
[Key conventions from CONVENTIONS.md that apply to this implementation]

---

## Implementation Plan

Prefer **2-3 phases** total. More implementation phases can be added but only if the scope of the work would require it. For example, if multiple new endpoints, logic components or the like are required, this is probably a good indication that more than 1 implementation phase is necessary. Phases should always build after completion.

### Phase 1: Implement
[Describe the smallest end-to-end slice: core behavior + wiring]

**Success Criteria:**
- Criterion 1
- Criterion 2

### Phase 2: Test/Validate
[Tests to validate the implementation as well as validate there was no regression]

**Success Criteria:**
- Criterion 1
- Criterion 2

### Phase 3: Polish (Optional)
[Only include if needed: edge cases, UX, perf, additional tests]

**Success Criteria:**
- Criterion 1
- Criterion 2

---

## Files to Create/Modify

| File | Action | Purpose |
|------|--------|---------|
| `path/to/file` | Create | Description |
| `path/to/existing` | Modify | Description |

---

## Testing Strategy

### Unit Tests
- Test case 1
- Test case 2

### Integration Tests
- Test scenario 1

### Manual Testing
- Verification step 1

---

## Dependencies

### Prerequisites
- [What must exist before this feature can be built?]

### External Dependencies
- [Any new packages, services, or APIs needed?]

### Blocking/Blocked By
- Blocks: [Features that depend on this]
- Blocked by: [Features this depends on]

---

## Open Questions

- Question 1?
- Question 2?

---

## Notes

[Additional context, considerations, or references]

---

## Changelog

| Date | Change |
|------|--------|
| YYYY-MM-DD | Initial draft created |
```

## Phase 5: Create STATE.md

Create `.project/features/NNNN/STATE.md` to track feature execution progress:

```markdown
# Feature NNNN: [Feature Name] — State

> Last updated: YYYY-MM-DD

## Current Status

| Field | Value |
|-------|-------|
| **Phase** | Not Started |
| **Status** | Draft |
| **Blocker** | None |

## Phase Progress

| Phase | Status | Started | Completed |
|-------|--------|---------|-----------|
| Phase 1: Implement | ⬜ Pending | — | — |
| Phase 2: Test/Validate | ⬜ Pending | — | — |
| Phase 3: Polish | ⬜ Pending | — | — |

## Decisions Log

| Date | Decision | Rationale |
|------|----------|-----------|
| YYYY-MM-DD | Initial feature specification created | — |

## Blockers & Issues

| Issue | Status | Resolution |
|-------|--------|------------|
| None | — | — |

## Notes

[Execution notes, context for future sessions, or observations]

---
*Updated by `/spec:execute-phase` during implementation*
```

## Phase 6: Done

## Output

- `.project/features/NNNN/ROADMAP.md`
- `.project/features/NNNN/STATE.md`

## Success Criteria

- [ ] Prerequisites verified (codebase reference files exist)
- [ ] Feature number determined (auto-incremented)
- [ ] Feature directory created at `.project/features/NNNN/`
- [ ] ROADMAP.md populated with comprehensive but realistic plan
- [ ] STATE.md initialized for progress tracking
- [ ] All placeholder sections filled with actual analysis
- [ ] Tasks broken into small, actionable items
- [ ] File paths reference actual project structure

## Completion Report

Present completion with next steps:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► FEATURE CREATED ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Feature NNNN: [Feature Name]**

 Artifact   Location
-------------------------------------------------
 Roadmap    `.project/features/NNNN/ROADMAP.md`
 State      `.project/features/NNNN/STATE.md`

**[N] phases**  Ready to implement ✓

───────────────────────────────────────────────────────────────

## ▶ Next Steps

**Phase 1: [Phase Name]** — [Goal from ROADMAP.md]

1. Review the ROADMAP.md and refine as needed
2. Run `/spec:execute-phase 1` to begin implementation

───────────────────────────────────────────────────────────────
```

Report to the user:
1. Feature ID and directory location
2. Summary of the planned approach
3. Key phases and major tasks
4. Any questions or areas needing clarification
5. Suggested next step
