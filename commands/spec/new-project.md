---
description: Initialize project context by analyzing the codebase and generating reference documentation
model: openrouter/google/gemini-2.5-flash
temperature: 0.1
---

Analyze the codebase and create structured reference files for agents.

## Creates

- `.project/codebase/STACK.md` — technology stack analysis
- `.project/codebase/STRUCTURE.md` — project directory layout
- `.project/codebase/CONVENTIONS.md` — code patterns and standards
- `.project/codebase/ARCHITECTURE.md` — system architecture overview

## Execution Context

Gather project information using these commands:

- Project files: !`find . -type f \( -name "*.json" -o -name "*.md" -o -name "*.csproj" -o -name "*.sln" -o -name "tsconfig*" -o -name "*.config.*" \) 2>/dev/null | head -50`
- Package configuration: !`cat package.json 2>/dev/null || echo "No package.json found"`
- Git remote: !`git remote -v 2>/dev/null | head -2`

## Process

### Phase 1: Setup

**MANDATORY FIRST STEP — Execute these checks before ANY user interaction:**

1. **Abort if project already initialized:**

   `!`[ -d .project/codebase ] && echo "ERROR: Project already initialized. Codebase reference files exist." && exit 1``

2. **Create the reference directory structure:**

   `!`mkdir -p .project/codebase``

### Phase 2: Delegate to Surveyor

Call the `new-project-surveyor` sub-command to handle `STACK.md` generation and analyze the project's technology stack. Verify that the output file `.project/codebase/STACK.md` exists and is populated before proceeding.

```yaml
- Call `/spec/new-project-surveyor`.
- Validate `.project/codebase/STACK.md` file completeness.
```

### Phase 3: Delegate to Cartographer

Call the `new-project-cartographer` sub-command to handle `STRUCTURE.md` generation and analyze the directory layout. Verify that the output file `.project/codebase/STRUCTURE.md` exists and is populated before proceeding.

```yaml
- Call `/spec/new-project-cartographer`.
- Validate `.project/codebase/STRUCTURE.md` file completeness.
```

### Phase 4: Delegate to Stylist

Call the `/spec/new-project-stylist` sub-command to handle `CONVENTIONS.md` generation and analyze code conventions. Verify that the output file `.project/codebase/CONVENTIONS.md` exists and is populated before proceeding.

```yaml
- Call `new-project-stylist`.
- Validate `.project/codebase/CONVENTIONS.md` file completeness.
```

### Phase 5: Delegate to Architect

Call the `new-project-architect` sub-command to handle `ARCHITECTURE.md` generation and analyze the system's architecture. Verify that the output file `.project/codebase/ARCHITECTURE.md` exists and is populated before proceeding.

```yaml
- Call `/spec/new-project-architect`.
- Validate `.project/codebase/ARCHITECTURE.md` file completeness.
```

### Phase 6: Completion

Verify all files created successfully. Report completion to the user with:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► PROJECT INITIALIZED ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

 Artifact        Location
--------------------------------------------------
 Stack           `.project/codebase/STACK.md`
 Structure       `.project/codebase/STRUCTURE.md`
 Conventions     `.project/codebase/CONVENTIONS.md`
 Architecture    `.project/codebase/ARCHITECTURE.md`

───────────────────────────────────────────────────────────────

## ▶ Next Steps

1. Review generated files and refine as needed
2. Run `/spec:new-feature [description]` to create a feature specification

───────────────────────────────────────────────────────────────
```

## Success Criteria

- [ ] `.project/codebase/` directory created
- [ ] STACK.md captures all detected technologies with versions
- [ ] STRUCTURE.md maps directory layout with descriptions
- [ ] CONVENTIONS.md documents observed patterns
- [ ] ARCHITECTURE.md explains system design (if applicable)
- [ ] All placeholder sections filled with actual analysis
- [ ] File paths reference actual project structure

## After This Command

Run `/spec:new-feature [name]` to create feature specifications.
