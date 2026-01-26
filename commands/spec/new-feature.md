---
description: Create a new feature specification with auto-numbered directory and ROADMAP.md
model: openrouter/deepseek/deepseek-r1-distill-llama-70b
temperature: 0.5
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

2. **Parse ticket ID and description from user arguments:**
   ```
   # Use bash argument parsing - $1 is first word, $2+ are remaining arguments
   if [ -z "$1" ]; then
       echo "Usage: /spec:new-feature TICKET-ID Description of feature"
       echo "Examples:"
       echo "  /spec:new-feature LAMS-988 Datapoints Tab Changes - Defining Datasets"
       echo "  /spec:new-feature KYA-860 Resolve Issues Where parameter w/TMDL should be 4a"
       echo "  /spec:new-feature #123 Fix login bug"
       echo ""
       echo "Supported ticket ID formats:"
       echo "  JIRA-style: LAMS-988, KYA-860, PROJ-245"
       echo "  GitHub-style: #123, owner/repo#456" 
       echo "  Generic: ABC-123, PROJECT-456"
       exit 1
   fi
   
   # Extract potential ticket ID from first argument
   POTENTIAL_TICKET="$1"
   DESCRIPTION="$2"
   
   # If user provided more than 2 args, capture the full description
   if [ $# -gt 2 ]; then
       shift 2  # Remove first two arguments
       DESCRIPTION="$DESCRIPTION $*"
   fi
   
   # Define ticket ID validation patterns
   JIRA_PATTERN='^[A-Z][A-Z0-9]{1,8}-[0-9]{1,6}$'
   GENERIC_PATTERN='^[A-Z]{2,10}-[0-9]{1,6}$'
   GITHUB_PATTERN='^#[0-9]{1,6}$'
   REPO_PATTERN='^[a-zA-Z0-9-_]+/[a-zA-Z0-9-_]+#[0-9]{1,6}$'
   
   # Validate ticket ID format
   if ! echo "$POTENTIAL_TICKET" | grep -qE "$JIRA_PATTERN|$GENERIC_PATTERN|$GITHUB_PATTERN|$REPO_PATTERN"; then
       echo "Invalid ticket ID format: $POTENTIAL_TICKET"
       echo "Expected formats: LAMS-988, KYA-860, #123, owner/repo#123"
       echo ""
       echo "Usage: /spec:new-feature TICKET-ID Description of feature"
       exit 1
   fi
   
   # Check if description is provided
   if [ -z "$DESCRIPTION" ]; then
       echo "Ticket ID detected: $POTENTIAL_TICKET"
       echo "But no description provided."
       echo ""
       echo "Please provide a description for the feature:"
       echo -n "Description: "
       read -r DESCRIPTION
       
       if [ -z "$DESCRIPTION" ]; then
           echo "Description is required."
           exit 1
       fi
   fi
   
   # Check if feature already exists
   if [ -d ".project/features/$POTENTIAL_TICKET" ]; then
       echo "Feature $POTENTIAL_TICKET already exists!"
       echo "Existing features:"
       ls -1 .project/features/ | sort
       exit 1
   fi
   
   # Set variables for rest of script
   NEXT="$POTENTIAL_TICKET"
   FEATURE_NAME="$DESCRIPTION"
   
   echo "Creating feature: $NEXT - $FEATURE_NAME"
   ```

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

`!`mkdir -p .project/features/$NEXT``

## Phase 4: Create ROADMAP.md

**Display stage banner:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► CREATING ROADMAP
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

**Read codebase context files** to understand the project, then create `.project/features/$NEXT/ROADMAP.md`:

```markdown
# Feature $NEXT: $FEATURE_NAME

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

Create `.project/features/$NEXT/STATE.md` to track feature execution progress:

```markdown
# Feature $NEXT: $FEATURE_NAME — State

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

- `.project/features/$NEXT/ROADMAP.md`
- `.project/features/$NEXT/STATE.md`

## Success Criteria

- [ ] Prerequisites verified (codebase reference files exist)
- [ ] Ticket ID and description parsed from user input
- [ ] Feature directory created at `.project/features/$NEXT/`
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

**Feature $NEXT: $FEATURE_NAME**

 Artifact   Location
 -------------------------------------------------
  Roadmap    `.project/features/$NEXT/ROADMAP.md`
  State      `.project/features/$NEXT/STATE.md`

**[N] phases**  Ready to implement ✓

───────────────────────────────────────────────────────────────

## ▶ Next Steps

**Phase 1: [Phase Name]** — [Goal from ROADMAP.md]

1. Review the ROADMAP.md and refine as needed
2. Run `/spec:execute-phase 1` to begin implementation

───────────────────────────────────────────────────────────────
```

Update completion report with actual values:
`!`sed -i "s/\$NEXT/$NEXT/g; s/\$FEATURE_NAME/$FEATURE_NAME/g" .project/features/$NEXT/ROADMAP.md .project/features/$NEXT/STATE.md``

Report to the user:
1. Ticket ID and directory location
2. Feature name/description
3. Summary of the planned approach
4. Key phases and major tasks
5. Any questions or areas needing clarification
6. Suggested next step
