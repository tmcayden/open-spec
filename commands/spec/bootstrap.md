---
description: Recursively parse folder structure and create localized AGENTS.md documentation by invoking agents dynamically.
permission:
  task:
    bootstrap-agent: allow
---

## Purpose

Generate and maintain a localized AGENTS.md documentation file at every directory level of the project to provide context, conventions, and structural guidance for developers and agents.

## Execution Flow

1. **Initialization:**
   - Execute the root-level `bootstrap-agent.md` with the repository's root directory.
   - Skip directories and files defined in `.gitignore`.
   - Ensure the root `AGENTS.md` exists; if not, create it following this template:

```markdown
# AGENTS.md

Welcome to the documentation structure of this repository. Each directory in this project is equipped with an `AGENTS.md` file to provide localized context and best practices.

## Purpose

The purpose of the `AGENTS.md` files is to:

- Offer guidance for agents or developers working in the folder.
- Document conventions, structure, and key information about the folder.
- Serve as a starting point for understanding the code within that directory.

## Contributing

Feel free to update or improve the `AGENTS.md` file in any folder as you work. The goal is to help future developers or agents ramp up quickly and follow best practices.

## Structure

This top-level `AGENTS.md` serves as a template for all sub-folders. Each sub-folder's `AGENTS.md` includes:

- A summary of files in the folder.
- Documentation of sub-directories and their contents.
- Unique conventions or considerations for that folder.
```

2. **Recursive Depth-First Traversal:**
   Perform a \*\*Depth-First Search (DFS) traversal across the directory tree and apply the following logic at each node:

- **Analyze** the purpose of all files and subdirectories within the current path.
- **Spawn** sub-agents for each discovered subdirectory to continue the recursive generation.
- **Genearate** a concise `AGENTS.md` localized for the directory once all summaries are received from spawned sub-agents.

3. **File Parsing Rules:**
   - **RESPECT** the .gitignore files of the repository. Before reading any file, or starting an agent on a sub-folder, ensure it does NOT match any pattern in the root level .gitignore
   - Skip binaries and irrelevant files (e.g., contents of `node_modules`).
   - Read a small portion of large files for context.
   - Focus on developer-relevant files: `.yml`, `.yaml`, `.sh`, `.js`, `.py`, `.md`.

### How It Works

#### Core Logic

- **Orchestrator:**
  - Validate the project structure.
  - Trigger `bootstrap-agent.md` for the current folder path.
  - Aggregate metadata returned from sub-agents to ensure parent-level summaries remain accurate.

#### Dynamic Agent Invocation

Invoke sub-agents using the following standardized prompt format:

- **Initial Invocation:**

  ```plaintext
  @bootstrap
  **Prompt:** <current path>
  {
    "summary": "Contextual overview generated for this level",
    "metadata": {
        "type": "directory_manifest",
        "content": "list of parsed files and sub-folders"
    }
  }
  ```

  - Subsequent directories will recursively pass the subdirectory path and metadata to new tasks.

## Constraints

- Recursive traversal adheres to `.gitignore` rules.
- Nested agent invocations return summaries for parent aggregation.
