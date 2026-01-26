---
description: Refresh the .project/codebase files after significant project changes
model: openrouter/google/gemini-2.5-flash
temperature: 0.1
---

Update `.project/codebase/` files to reflect the current state of the project. **When to use:**
- After significant code changes (major refactoring, new modules)
- After dependency updates (package.json, *.csproj, requirements.txt)
- After architecture evolution (new services, changed patterns)
- Periodically to keep reference files current

**Flags:**
- `--full` — Force complete refresh of all files, even if no changes detected

## Execution Context

Files and command outputs available during execution:
- `@.project/codebase/STACK.md` — Technology stack
- `@.project/codebase/STRUCTURE.md` — Directory structure
- `@.project/codebase/CONVENTIONS.md` — Code conventions (if exists)
- `@.project/codebase/ARCHITECTURE.md` — Architecture documentation (if exists)
- ` — Recent git changes

## Process

## Phase 1: Analyze Changes

1. **Scan recent git history:**
   
2. **Read current `.project/codebase/` files:**
   - `@.project/codebase/STACK.md`
   - `@.project/codebase/STRUCTURE.md`
   - `@.project/codebase/CONVENTIONS.md` (if exists)
   - `@.project/codebase/ARCHITECTURE.md` (if exists)

3. **Identify areas needing updates:**
   - New dependencies added
   - Directories created or removed
   - New patterns or conventions
   - Architecture changes

---

## Phase 2: Update STACK.md

1. **Re-scan dependency files:**
   - `package.json` / `package-lock.json` (Node.js)
   - `*.csproj` / `packages.config` (.NET)
   - `requirements.txt` / `pyproject.toml` (Python)
   - `go.mod` (Go)
   - `Cargo.toml` (Rust)

2. **Update technology versions:**
   - Runtime versions (Node, .NET, Python, etc.)
   - Framework versions
   - Major dependency versions

3. **Handle dependencies:**
   - Add newly introduced dependencies
   - Remove deprecated/removed dependencies
   - Update version numbers

4. **Preserve manual sections:**
   - Look for `<!-- manual -->` markers
   - Do NOT modify content between `<!-- manual -->` and `<!-- /manual -->`

---

## Phase 3: Update STRUCTURE.md

1. **Re-scan directory tree:**
   

2. **Update directory listings:**
   - Add new directories with descriptions
   - Remove deleted directories
   - Update descriptions for changed directories

3. **Update key file listings:**
   - Add new entry points or configuration files
   - Remove deleted files
   - Update descriptions as needed

4. **Preserve manual sections:**
   - Look for `<!-- manual -->` markers
   - Do NOT modify content between `<!-- manual -->` and `<!-- /manual -->`

---

## Phase 4: Update CONVENTIONS.md (if exists)

1. **Scan for new patterns in code:**
   - Naming conventions (new prefixes, suffixes)
   - File organization patterns
   - Import/export patterns
   - Error handling patterns

2. **Update convention documentation:**
   - Add newly discovered conventions
   - Update examples if patterns have evolved
   - Note any deprecated patterns

3. **Preserve manual sections:**
   - Look for `<!-- manual -->` markers
   - Do NOT modify content between `<!-- manual -->` and `<!-- /manual -->`

---

## Phase 5: Update ARCHITECTURE.md (if exists)

1. **Review for accuracy:**
   - Component descriptions still accurate?
   - Data flow diagrams still correct?
   - Integration points unchanged?

2. **Update component descriptions:**
   - Add new services or modules
   - Update changed component responsibilities
   - Remove deprecated components

3. **Update diagrams if present:**
   - Ensure ASCII diagrams reflect current architecture
   - Update relationship lines between components

4. **Preserve manual sections:**
   - Look for `<!-- manual -->` markers
   - Do NOT modify content between `<!-- manual -->` and `<!-- /manual -->`

---

## Phase 6: Add Changelog Entries

For EACH file that was updated, add an entry to the `## Changelog` section at the top:

```markdown
## Changelog

- YYYY-MM-DD: Refreshed - [summary of changes]
- YYYY-MM-DD: Previous entry
```

**Changelog entry examples:**
- `2026-01-21: Refreshed - Added new auth module dependencies`
- `2026-01-21: Refreshed - Updated structure for src/api/ reorganization`
- `2026-01-21: Refreshed - Added error handling conventions`

If a `## Changelog` section doesn't exist, create it below the main heading.

## Output

## Refresh Report

Present a summary to the user:

```markdown
PROJECT REFRESH COMPLETE
================================================

Updated Files:
| File            | Changes                                |
|-----------------|----------------------------------------|
| STACK.md        | [summary of dependency changes]        |
| STRUCTURE.md    | [summary of directory changes]         |
| CONVENTIONS.md  | [summary or No changes needed]         |
| ARCHITECTURE.md | [summary or No changes needed]         |

Preserved Manual Sections:
- [List any <!-- manual --> sections that were preserved]

Changes Detected:
- [List significant changes from git diff analysis]

================================================
```

If no changes were needed:

```markdown
PROJECT REFRESH: No Updates Needed
================================================

All .project/codebase/ files are current.
Last checked: YYYY-MM-DD

Files verified:
- STACK.md
- STRUCTURE.md
- CONVENTIONS.md (if exists)
- ARCHITECTURE.md (if exists)

================================================
```

## Success Criteria

- [ ] All `.project/codebase/` files reflect current project state
- [ ] Changelog entries added to each updated file
- [ ] Manual sections (`<!-- manual -->` ... `<!-- /manual -->`) preserved unchanged
- [ ] Version numbers and dependencies are accurate
- [ ] Directory structure matches actual file system
- [ ] User receives clear summary of changes made
