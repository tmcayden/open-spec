---
description: Recursively parse folder structure and create localized AGENTS.md documentation by invoking agents dynamically.
---

## Purpose

The `bootstrap` command is designed to generate an `AGENTS.md` file at each level of a project directory. This command systematically creates localized documentation to provide developers and agents with context, enhance understanding, and improve contribution practices.

## Execution Flow

1. **Initialization:**
   - Executes the root-level `bootstrap-agent.md` with the repository's root directory.
   - Skips directories and files defined in `.gitignore`.
   - Ensures the root `AGENTS.md` exists; if not, creates it by referencing the @templates/AGENTS.md template.

2. **Recursive Depth-First Traversal:**
   - For each directory visited:
     - Summarize the purpose of files and subdirectories.
     - Write a concise `AGENTS.md` for the directory.
     - Invoke sub-agents for subdirectories recursively.

3. **File Parsing Rules:**
   - Skip binaries and irrelevant files (e.g., contents of `node_modules`).
   - Read a small portion of large files for context.
   - Focus on developer-relevant files: `.yml`, `.yaml`, `.sh`, `.js`, `.py`, `.md`.

### How It Works

#### Core Logic

- **Orchestrator (this command):**
  - Validates the project structure.
  - Invokes the `bootstrap-agent.md.md` for initial folder input.

- **`bootstrap-agent.md`:**
  - Reads the directory contents.
  - Writes `AGENTS.md` summaries for files and subdirectories.
  - Invokes new agents as needed.

#### Agent Invocation

This command spawns sub-agents dynamically as directories are parsed.

- **Initial Invocation:**

  ```plaintext
  @bootstrap \n **Prompt:** Directory: <root>\n {  \"summary\": "...", \"metadata\": { \"type\": "json object", \"content\": "directory/files parsed\" } }
  ```

  - Subsequent directories will recursively pass the subdirectory path and metadata to new tasks.

## Usage Examples

### Bootstrapping the Current Project

```shell
/spec:bootstrap
```

Generates `AGENTS.md` recursively throughout the entire project.

## Constraints

- Recursive traversal adheres to `.gitignore` rules.
- Nested agent invocations return summaries for parent aggregation.
