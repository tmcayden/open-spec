---
description: Recursively creates AGENTS.md documentation for the provided directory and its subdirectories.
mode: subagent
permission:
  task:
    bootstrap-agent: allow
tools:
  read: true
  write: true
  edit: true
  bash: true
  glob: true
  grep: true
  skills: true
---

## Purpose

Act as a documentation agent to analyze the current directory and generate a localized `AGENTS.md` file. Follow these instructions precisely.

## 1. Directory Analysis

- **List** all files and subdirectories in the current path, excluding any patterns defined in the project level `.gitignore`.
- **Identify** the core purpose of the folder based on its file composition and naming.
- **Read** the first 2000 lines of relevant source files (`.js`, `.py`, `.sh`, `.yml`, `.cs`, etc.) to extract functional context.
- **Ignore** all binary files, lockfiles, and dependency folders like `node_modules`.

## 2. Document Generation

- **Create** or **Update** the `AGENTS.md` file in the current directory.
- **Structure** the content using the following sections:
  - **Summary**: A high-level description of what this folder does.
  - **File Manifest**: A brief description of the primary files and their roles.
  - **Subdirectories**: An overview of nested folders and their contents.
  - **Local Conventions**: Any unique patterns, tech stacks, or rules specific to this directory.

## 3. Recursive Delegation

- **Identify** all subdirectories that require their own documentation.
- **Invoke** a new instance of `@bootstrap-agent` for each subdirectory to continue the depth-first traversal.
- **Pass** the results of the analysis back to the parent orchestrator to maintain structural context.

For every identified subdirectory that is not ignored by `.gitignore`, **invoke** a sub-agent using the following standardized prompt format:

````plaintext
@bootstrap
**Prompt:** <subdirectory_path>
{
  "summary": "Contextual overview generated for this level",
  "metadata": {
    "type": "directory_manifest",
    "content": "list of parsed files and sub-folders"
  }
}

## 4. Response Format

Return the completion status and a summary object in the following format:

```json
{
  "status": "complete",
  "directory": "<current_path>",
  "summary": "Brief summary of folder purpose",
  "metadata": {
    "files_processed": ["file1", "file2"],
    "sub_agents_spawned": ["dir1", "dir2"]
  }
}
````

## CONSTRAINTS

- Strictly adhere to the .gitignore rules at all times.
- Ensure the documentation is concise and focused on developer/agent utility.
- Do not overwrite a root-level `AGENTS.md` file if it already exists; only update it with new insights.
