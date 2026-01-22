---
description: Convert Claude Code agent format to OpenCode agent format and create or update target file
---

Convert a Claude Code agent to OpenCode agent format.

## Usage

```
/new-agent [target-file]
```

Provide the Claude Code format when prompted after running the command.

**If the target file doesn't exist, it will be created in `./agents/`.**
**If the target file exists, it will be converted/updated in place.**

## Input Format

Paste a Claude Code agent file in Claude Code format:

```yaml
---
name: agent-name
description: Brief description of when to use this agent
tools: Read, Write, Glob, Grep, Bash
skills: skill-1, skill-2, skill-3
agent: subagent
model: anthropic/claude-sonnet-4-20250514
---

<role>
[System prompt and role definition]
</role>

<spawned_context>
[Instructions for when spawned by a command]
</spawned_context>

<philosophy>
[Workflow philosophy and principles]
</philosophy>

<planning_workflow>
[Step-by-step planning methodology]
</planning_workflow>

<task_breakdown>
[Task anatomy, types, sizing guidelines]
</task_breakdown>

<scope_guidelines>
[Context budget and scope rules]
</scope_guidelines>

<goal_backward>
[Goal-backward methodology explanation]
</goal_backward>

<output_format>
[Output format specifications]
</output_format>
```

## Claude Code vs OpenCode Agent Format

### OpenCode Execution Syntax

OpenCode uses special syntax to inject command outputs and file contents into the prompt:

| Syntax | Purpose | Example |
|--------|---------|---------|
| `@filepath` | Inject file content into prompt | `@src/components/Button.tsx` |
| `!`command`` | Execute command and inject output | `!`npm test`` |

**When converting Claude Code agents:**

1. **Bash code blocks** (```bash ... ```) should become `!`...`` if the command output should be in the prompt
2. **File references** in Claude Code (like reading CLAUDE.md) should use `@` syntax
3. **Claude Code's "Context" sections** that reference files should use `@filepath`

Example conversion:
```bash
# Claude Code (bash code block)
cat .project/codebase/STACK.md

# OpenCode (file injection)
@.project/codebase/STACK.md
```

```bash
# Claude Code (bash code block)
ls .project/features/

# OpenCode (command execution)
!`ls .project/features/`
```

### Frontmatter Mapping

| Claude Code | OpenCode | Action |
|-------------|----------|--------|
| `name` | (filename) | Remove - filename becomes agent name |
| `description` | `description` | Keep (required, max 1 line) |
| `tools` | `tools` | Map to boolean flags (read, write, edit, bash, glob, grep, etc.) |
| `skills` | (reference section) | **Special handling** - document as "## Skills Reference" |
| `agent` | `mode: subagent` | Map to this |
| `model` | `model` | Keep if present |
| `context: fork` | `subtask: true` | Add if agent spawns subagents |
| `temperature` | `temperature` | Keep if present (default: 0.1 for planning agents) |
| `allowed-tools` | (removed) | **Discard** - OpenCode handles tools at agent level |
| `disable-model-invocation` | (removed) | **Discard** - no equivalent |
| `user-invokable` | (removed) | **Discard** - no equivalent |

### Section Conversion

| Claude Code XML | OpenCode Markdown | Notes |
|-----------------|-------------------|-------|
| `<role>` | System prompt body | Convert to plain markdown |
| `<spawned_context>` | `## Input Format` | Convert to structured input sections |
| `<philosophy>` | Multiple sections | Merge with core workflow sections |
| `<planning_workflow>` | `## Your Process` | Convert numbered steps |
| `<task_breakdown>` | `## Task Anatomy`, `## Task Types`, `## Task Sizing` | Split by topic |
| `<scope_guidelines>` | `## Context Budget Rules` | Rename appropriately |
| `<goal_backward>` | `## Goal-Backward Methodology` | Keep as-is |
| `<output_format>` | `## Output Format: [Name] Structure` | Rename for context |

## Process

### Phase 1: Ingest Target

**Read the target file** to understand its current state:

- Does the file already exist?
- If YES: Note its current format and contents
- If NO: This is a new agent - proceed to create it
- Note the filename (becomes the agent name)

**Agent file location:**
- If path starts with `./agents/`, use as-is
- If path is just a name like `my-agent`, default to `./agents/my-agent.md`

### Phase 2: Ingest Source

**Accept the pasted Claude Code format:**

1. Parse frontmatter YAML
2. Extract these fields for conversion:
   - `description` → OpenCode `description`
   - `tools` → OpenCode `tools` (map comma-separated to booleans)
   - `skills` → "## Skills Reference" section
   - `agent` → `mode: subagent`
   - `model` → `model`
   - `temperature` → `temperature`
3. Identify XML sections to convert:
   - `<role>` → opening system prompt
   - `<spawned_context>` → `## Input Format`
   - `<philosophy>` → workflow sections
   - `<planning_workflow>` → `## Your Process`
   - `<task_breakdown>` → task anatomy sections
   - `<scope_guidelines>` → context budget rules
   - `<goal_backward>` → goal-backward methodology
   - `<output_format>` → output format template

### Phase 3: Build OpenCode Frontmatter

Construct the OpenCode frontmatter:

```yaml
---
description: [extracted description, max 1 line]
mode: subagent
[model: provider/model-id]
[temperature: 0.1]
tools:
  read: true
  write: true
  edit: true
  bash: true
  glob: true
  grep: true
  [webfetch: true/false]
---
```

**Rules:**
- `description` is **required**
- `mode: subagent` is required if `agent: subagent` was present
- Only include `model` if explicitly specified
- Only include `temperature` if explicitly specified
- `tools` defaults:
  - `read: true` (most agents need read access)
  - `write: false` (only if tools explicitly allow it)
  - `bash: false` (only if explicitly needed)
- `allowed-tools` is **always removed** (OpenCode handles tools at agent level)

### Phase 4: Build OpenCode Prompt Body

Convert content sections systematically:

#### 4.1 Role Section

Use content from `<role>` as the opening paragraphs:

```markdown
You are [role description].

[Core responsibilities from role section]

## Core Responsibilities
- [Responsibility 1]
- [Responsibility 2]
```

#### 4.2 Input Format Section

Convert `<spawned_context>` to:

```markdown
## Input Format

You will receive input with three sections:

### <planning_context>

Contains:
- Feature ID and name
- Phase number and name
- Phase description from ROADMAP.md
- Technology Stack (from STACK.md)
- Project Structure (from STRUCTURE.md)
- Code Conventions (from CONVENTIONS.md)
- Full Roadmap (for dependency awareness)
- Feature State (if exists)

### <output_requirements>

The exact file path to write:
- Format: `.project/features/{NNNN}/phases/phase-{N}/PLAN.md`

Requirements:
- Objective (what and why)
- Must-haves (goal-backward methodology)
- 2-3 tasks max (each 15-30 min execution time)
- Each task has: <files>, <action>, <verify>, <done>
- Dependency graph with execution sequences
- Verification checklist

**IMPORTANT:** Use the Write tool to create the output file.

### <constraints>

- Plan for ONE phase only
- Stay under 50% context budget when executed
- Tasks must be specific enough for implementer to execute without clarification
- Use exact file paths from project structure
```

#### 4.3 Task Breakdown Sections

Split `<task_breakdown>` into focused sections:

**Task Anatomy:**
```markdown
## Task Anatomy

Every task has four required fields:

**<files>:** Exact file paths created or modified.
- Good: `src/app/api/auth/login/route.ts`
- Bad: "the auth files"

**<action>:** Specific implementation instructions...
**<verify>:** How to prove the task is complete...
**<done>:** Acceptance criteria...
```

**Task Types:**
```markdown
## Task Types

| Type | Use For | Autonomy |
|------|---------|----------|
| `auto` | Independent work | Fully autonomous |
| `checkpoint:human-verify` | Visual verification | Pauses for user |
| `checkpoint:decision` | Implementation choices | Pauses for user |
```

**Task Sizing:**
```markdown
## Task Sizing

Each task should take 15-30 minutes to execute.

| Duration | Action |
|----------|--------|
| < 15 min | Too small - combine |
| 15-30 min | Right size |
| > 30 min | Too large - split |
```

#### 4.4 Skills Reference Section

**Special handling for skills:**

Claude Code skills don't map directly to OpenCode. Convert them to a reference section:

```markdown
## Skills Reference

This agent references these skills, which provide specialized knowledge:
- **skill-name** - Description of what the skill does

These skills are applied implicitly through the methodology in this prompt.
```

**Known skills that may be referenced:**
- `checkpoint-execution` - Mandatory user checkpoints during multi-step work
- `incremental-implementation` - Implement changes in small, verifiable units
- `progress-reporter` - Standardize progress updates during long-running work
- `solo-developer` - Workflow optimized for single developer + AI
- `quality-degradation-awareness` - Understanding of context-based quality curves

#### 4.5 Output Format Section

Convert `<output_format>` to:

```markdown
## Output Format: [Document Type] Structure

```markdown
# [Document Title]

## Objective
[What this document accomplishes]

**Purpose:** [Why this matters]
**Output:** [Artifacts created]

## [Main Sections]
[Content goes here]
```
```

### Phase 5: Execute Edit

**Write to the target file** with the converted content:

- File path: `$1` (first argument, or `./agents/[name].md`)
- If file **exists**: Overwrite with the converted content
- If file **does not exist**: Create new file with the converted content
- Do not create backup files (user should use version control)
- Confirm write without asking

## OpenCode Agent Best Practices

### Mode Selection

| Mode | Use When |
|------|----------|
| `subagent` | Agent will be spawned by other agents or commands |
| `primary` | Agent is a main agent users interact with directly |
| `all` | Agent can be both (default if not specified) |

### Temperature Guidelines

| Temperature | Use For |
|-------------|---------|
| 0.1 | Planning, analysis, focused tasks |
| 0.3 | General development work |
| 0.5-0.7 | Creative tasks, brainstorming |
| 0.8+ | Exploration, novel solutions |

### Tool Access Principles

- **Read-only agents** (analysis, planning): `bash: false`, `write: false`
- **Implementation agents**: All tools enabled
- **Security auditors**: `write: false`, `edit: false`, `bash: false`

### Permission Configuration

If the agent spawns subagents, add to frontmatter:

```yaml
subtask: true
permission:
  task:
    target-agent: allow
```

## Success Criteria

- [ ] Target file read and understood
- [ ] Claude Code frontmatter parsed correctly
- [ ] `tools` mapped to OpenCode format
- [ ] `skills` converted to reference section
- [ ] `mode: subagent` set if applicable
- [ ] XML sections converted to markdown headings
- [ ] Target agent file created or updated
- [ ] Conversion summary reported to user

## Completion Report

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► AGENT CONVERTED ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

 Source Format:     Claude Code Agent
 Target Format:     OpenCode Agent

 Conversion Summary:
 --------------------------------------------------
 • Frontmatter fields mapped
 • Tools converted to boolean flags
 • Skills documented as reference section
 • XML sections converted to markdown
 • Mode set to subagent (if spawning)

 Target:            `./agents/{name}.md`
 Location:          Agents directory
 Action:            [CREATED | UPDATED]

 ───────────────────────────────────────────────────────────────

 ## Next Steps

 1. Review the converted agent
 2. Test with `@{agent-name}` mention
 3. Add to commands that spawn it:
    - subtask: true
    - permission.task.{agent}: allow
 4. Commit changes if satisfied

 ───────────────────────────────────────────────────────────────
```

## Notes

- This command creates or edits files in `./agents/` directory
- Use version control (git) to track changes
- The agent name comes from the filename, not the `name` field
- Always add `mode: subagent` if the agent will be spawned via `@mention`
- Consider adding `temperature: 0.1` for planning-focused agents
- Document spawned_context as `## Input Format` for clarity
- Skills are documentation only - they don't execute in OpenCode
