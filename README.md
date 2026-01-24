# Open Code Framework

A spec-driven development workflow for **Open Code** that brings structure and consistency to feature implementation through slash commands.

## Table of Contents

- [Why This Exists](#why-this-exists)
- [How Spec Workflows Solve These Problems](#how-spec-workflows-solve-these-problems)
- [Installation](#installation)
- [Workflow](#workflow)
- [Commands Reference](#commands-reference)
  - [Argument Formats](#argument-formats)
- [Project Structure](#project-structure)

## Why This Exists

Open Code is powerful, but it has limitations that show up during complex work:

### The Context Problem

Open Code's output quality degrades as context fills up:

| Context Used | Quality   | Behavior                         |
|--------------|-----------|----------------------------------|
| 0-30%        | Peak      | Thorough, comprehensive analysis |
| 30-50%       | Good      | Confident, solid implementation  |
| 50-70%       | Degrading | "Efficiency mode" kicks in       |
| 70%+         | Poor      | Rushed, minimal, misses details  |

Large features implemented in a single session often start strong and end weak. The last 30% of the work gets the worst quality.

### The Consistency Problem

Without structure, Open Code makes different choices each time:
- File organization varies between features
- Naming conventions drift
- Testing approaches change
- Documentation quality fluctuates

### The Debugging Loop Problem

When Open Code hits an error, it often tries the same failing approach repeatedly, burning context without progress. The "maybe this time it will work" loop can consume an entire session.

## How Spec Workflows Solve These Problems

### Fresh Context Per Task

Instead of one long session, conservice-spec spawns **separate agents for each task**. Each agent starts with 100% fresh context, loaded with only what it needs:

```
Orchestrator (lean, ~15% context)
    ├── Spawns Agent 1 (Task A) → 100% fresh context
    ├── Spawns Agent 2 (Task B) → 100% fresh context
    └── Spawns Agent 3 (Task C) → 100% fresh context
```

Result: Every task gets Open Code's peak performance, not just the first one.

### Structured Planning with Goal-Backward Methodology

Traditional planning asks: "What should we build?"

Goal-backward planning asks: "What must be TRUE for the goal to be achieved?"

This produces **requirements** that tasks must satisfy, not just a list of work to do. Plans become prompts—they contain everything an agent needs to execute without interpretation.

### The 2-Attempt Rule

When an agent hits an error:
- **Attempt 1:** Try to fix it
- **Attempt 2:** Try an alternative approach
- **After 2 failures:** STOP and escalate to the user

No more infinite debugging loops. Failed approaches get documented with what was tried, what failed, and why.

### Parallel Execution with Sequence Graphs

Tasks are assigned to execution sequences based on dependencies:
- **Sequence 1:** Tasks with no dependencies (run in parallel)
- **Sequence 2:** Tasks depending on Sequence 1 (run in parallel after Sequence 1 completes)
- **Continue until done**

Independent work happens simultaneously. Dependent work waits appropriately.

### Single Source of Truth

`STATE.md` tracks:
- Current phase and status
- Completed tasks with timestamps
- Decisions made during execution
- Active blockers and their status

Resume a feature days later and know exactly where you left off.

## Workflow

### 1. Initialize Your Project

Run once per project to create codebase reference files:

```
/spec:new-project
```

This analyzes your codebase and creates:
- `.project/codebase/STACK.md` — Technology stack
- `.project/codebase/STRUCTURE.md` — Directory organization
- `.project/codebase/CONVENTIONS.md` — Code patterns and standards
- `.project/codebase/ARCHITECTURE.md` — System design overview

### 2. Create a Feature Spec

```
/spec:new-feature user-authentication
```

Open Code will ask clarifying questions, then create:
- `.project/features/TICKET-ID/ROADMAP.md` — High-level plan with phases  
- `.project/features/TICKET-ID/STATE.md` — Execution state tracker

Review the ROADMAP.md and adjust phases/goals as needed.

### 3. Plan a Phase

```
/spec:plan
```

Spawns a planner agent that creates a detailed `PLAN.md` with:
- Goal-backward must-haves (observable truths, required artifacts, key links)
- Dependency graph with sequence assignments
- Verification criteria for each task

### 4. Execute the Phase

```
/spec:execute-phase
```

The orchestrator:
1. Reads STATE.md to determine current position
2. Loads the phase plan
3. Spawns executor agents for each task (parallel within sequences)
4. Updates STATE.md as tasks complete
5. Reports results and offers next steps

Add `--commit` to auto-commit each completed task:
```
/spec:execute-phase --commit
```

### 5. Complete the Feature

After all phases pass:

```
/spec:complete-feature
```

Archives the feature and cleans up.

### 6. Check Progress Anytime

```
/spec:progress
```

Shows current feature status, completed phases, and next steps.

## Commands Reference

| Command                                  | Purpose                                             |
|------------------------------------------|-----------------------------------------------------|
| `/spec:new-project`                      | Initialize project context (run once per repo)      |
| `/spec:new-feature [name]`               | Create a new feature specification                  |
| `/spec:plan [feature:phase]`             | Generate detailed task plan for a phase             |
| `/spec:execute-phase [phase] [--commit]` | Execute all tasks in a phase                        |
| `/spec:progress`                         | Show current feature/phase status                   |
| `/spec:complete-feature [id]`            | Archive a completed feature                         |
| `/spec:refresh-project`                  | Update codebase reference files after major changes |

### Argument Formats

- Feature ID: `LAMS-988` (ticket ID)
- Phase number: `1`, `2`, `3`
- Combined: `LAMS-988:2` (feature LAMS-988, phase 2)

## Project Structure

After using spec-library, your project will have:

```
.project/
├── codebase/                    # Project context (created by new-project)
│   ├── STACK.md
│   ├── STRUCTURE.md
│   ├── CONVENTIONS.md
│   └── ARCHITECTURE.md
├── features/                    # Active features
│   └── TICKET-ID/
│       ├── ROADMAP.md           # High-level feature plan
│       ├── STATE.md             # Execution state (source of truth)
│       └── phases/
│           ├── phase-1/
│           │   └── PLAN.md      # Detailed task breakdown
│           └── phase-2/
│               └── PLAN.md
└── archive/                     # Completed features
    └── TICKET-ID/
        └── ...
```
