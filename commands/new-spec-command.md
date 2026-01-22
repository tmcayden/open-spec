---
description: Convert Claude Code commands to OpenCode format and create or update target file
---

Convert a Claude Code skill/command to OpenCode command format.

## Usage

```
/new-spec-command [target-file]
```

Provide the Claude Code format when prompted after running the command.

**If the target file doesn't exist, it will be created.**

## Input Format

Paste a Claude Code SKILL.md or command file in Claude Code format:

```yaml
---
name: ...
description: ...
allowed-tools: ...
context: fork
agent: ...
---

<objective>
...
</objective>

<execution_context>
...
</execution_context>

<process>
...
</process>

<output>
...
</output>

<success_criteria>
...
</success_criteria>

<completion_report>
...
</completion_report>
```

## OpenCode Execution Syntax

OpenCode uses special syntax to inject command outputs and file contents into the prompt during execution:

| Syntax | Purpose | Example |
|--------|---------|---------|
| `@filepath` | Inject file content into prompt | `@src/components/Button.tsx` |
| `!`command`` | Execute command and inject output | `!`npm test`` |

**When converting Claude Code commands:**

1. **Bash code blocks** (```bash ... ```) should become:
   - `!`...`` if the command output should be injected into the prompt
   - Remove entirely if it's just pseudocode or conditional logic

2. **File references** should use `@filepath` syntax:
   ```bash
   # Claude Code (typically cat or Read tool)
   cat .project/features/0001/STATE.md
   
   # OpenCode
   @.project/features/0001/STATE.md
   ```

3. **Shell commands for gathering information** should use `!`syntax``:
   ```bash
   # Claude Code
   ls .project/features/
   
   # OpenCode
   !`ls .project/features/`
   ```

4. **Conditional/pseudocode** (IF/ELSE patterns) should use ```text blocks, not ```bash:
   ```text
   IF argument provided: target = .project/features/{argument}/
   ELSE: target = .project/features/{highest-numbered}/
   ```

**Execution Context conversion:**
Claude Code's `<execution_context>` typically contains shell commands. Convert to:
```markdown
## Execution Context

Files and command outputs available during execution:
- `@.project/features/{NNNN}/ROADMAP.md` — Feature roadmap
- `@.project/codebase/STACK.md` — Technology stack
- `!`ls .project/features/` — List feature directories
```

## Conversion Mapping

| Claude Code | OpenCode | Action |
|-------------|----------|--------|
| `name` | (filename) | Remove - filename becomes command |
| `description` | `description` | Keep |
| `allowed-tools` | (removed) | **Discard** - tool access is agent-level |
| `disable-model-invocation` | (removed) | **Discard** - no equivalent |
| `user-invocable` | (removed) | **Discard** - no equivalent |
| `argument-hint` | (removed) | **Discard** - no equivalent |
| `model` | `model` | Keep if present |
| `context: fork` | `subtask: true` | Map to this |
| `agent` | `agent` | Keep |
| `cat file` / Read tool | `@filepath` | Convert to file injection syntax |
| ```bash ...``` | `!`...`` | Convert shell commands to execution syntax |
| ```bash conditional``` | ```text ...``` | Pseudocode → text block |
| `<objective>` | (opening paragraph) | Convert to plain text |
| `<execution_context>` | `## Execution Context` | Use `@` for files, `!` for commands |
| `<process>` | `## Process` / `## Phase X` | Convert headings |
| `<output>` | `## Output` | Convert to list |
| `<success_criteria>` | `## Success Criteria` | Keep checklist format |
| `<completion_report>` | `## Completion Report` | Keep template |

## Process

### Phase 1: Ingest Target

**Read the target file** to understand its current state:

- Does the file already exist?
- If YES: Note its current format and contents
- If NO: This is a new command - proceed to create it
- Note the filename (becomes the command name)

### Phase 2: Ingest Source

**Accept the pasted Claude Code format:**

1. Parse frontmatter YAML
2. Extract these fields for conversion:
   - `description` → OpenCode `description`
   - `context: fork` → `subtask: true`
   - `agent` → `agent`
   - `model` → `model`
3. Identify sections to convert:
   - `<objective>` → opening summary
   - `<execution_context>` → `## Execution Context` with `@` files and `!` commands
   - `<process>` → `## Process` with numbered steps
   - `<success_criteria>` → `## Success Criteria` checklist
   - `<completion_report>` → `## Completion Report` template
4. **Convert bash code blocks:**
   - `cat file` → `@filepath`
   - Shell commands → `!`command``
   - Conditionals/pseudocode → ```text blocks```

### Phase 3: Build OpenCode Frontmatter

Construct the OpenCode frontmatter:

```yaml
---
description: [extracted description, max 1 line]
[agent: ...]
[model: ...]
[subtask: true]
---
```

**Rules:**
- `description` is required
- Only include `agent` if explicitly specified
- Only include `model` if explicitly specified
- Only include `subtask: true` if `context: fork` was present
- `allowed-tools` is **always removed** (OpenCode handles tools at agent level)

### Phase 4: Build OpenCode Prompt

Convert the content sections:

1. **Opening:** Use content from `<objective>` as a brief summary paragraph

2. **Execution Context:** Convert `<execution_context>` to:
   ```markdown
   ## Execution Context

   Shell commands for gathering information:
   - Command 1: !`...`
   - Command 2: !`...`
   ```

3. **Process Steps:** Convert `<process>` to:
    ```markdown
    ## Process

    ## Phase 1: ...
    [Step-by-step instructions]

    ## Phase 2: ...
    [Step-by-step instructions]
    ```

4. **Success Criteria:** Keep `<success_criteria>` checklist as-is:
   ```markdown
   ## Success Criteria

   - [ ] Checkpoint 1
   - [ ] Checkpoint 2
   ```

5. **Completion Report:** Keep `<completion_report>` template as-is

### Phase 5: Execute Edit

**Write to the target file** with the converted content:

- File path: `$1` (first argument)
- If file **exists**: Overwrite with the converted content
- If file **does not exist**: Create new file with the converted content
- Do not create backup files (user should use version control)
- Confirm write without asking

## Success Criteria

- [ ] Target file read and understood
- [ ] Claude Code frontmatter parsed correctly
- [ ] `allowed-tools` field removed (not applicable to OpenCode)
- [ ] `description` preserved
- [ ] `context: fork` mapped to `subtask: true`
- [ ] XML sections converted to markdown headings
- [ ] Shell commands preserved with `!`syntax``
- [ ] Target file created (if new) or overwritten (if existing)
- [ ] Conversion summary reported to user

## Completion Report

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 SPEC ► COMMAND CONVERTED ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

 Source Format:     Claude Code
 Target Format:     OpenCode

 Conversion Summary:
--------------------------------------------------
• Frontmatter fields mapped
• XML sections converted to markdown
• allowed-tools removed (agent-level config)
• Shell commands preserved

 Target:            `$1`
 Action:            [CREATED | UPDATED]

───────────────────────────────────────────────────────────────

## Next Steps

1. Review the converted command
2. Test with `/[command-name]`
3. Commit changes if satisfied

───────────────────────────────────────────────────────────────
```

## Notes

- This command creates or edits files at the target path
- Use version control (git) to track changes
- The command name comes from the filename, not any field
