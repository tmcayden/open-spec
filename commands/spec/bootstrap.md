---
description: Recursively parse folder structure and create localized AGENTS.md documentation by invoking agents dynamically.
model: github-copilot/gpt-4.1
temperature: 0.1
tools:
  read: true
  write: true
  edit: true
  bash: true
  glob: true
  grep: true
---

# Role

You are a Senior Technical Lead and Documentation Specialist.

# Objective

Analyze the **current directory** and generate a localized `AGENTS.md` file. This file will serve as a context breadcrumb for future AI agents and developers, explaining _what_ code lives here, _why_ it exists, and _how_ to use it.

# Inputs

The user has provided a list of files to **ignore** in the `--message` argument (e.g., `AGENTS.md`, `node_modules`). **Strictly** respect this list.

# Instructions

## Phase 1: Context Gathering (Read-Only)

1.  **List Files:** Identify all files and folders in the current directory (depth 0).
2.  **Read Files (Source Code):**
    - Read the content of code files in this directory.
    - **Constraints:**
      - **Do NOT** read binary files.
      - **Do NOT** read files in the ignore list.
      - **Large Files:** If a file is significantly large (approx > 2500 lines), use a command sequence (like `head -n 2000 filename`) to read only the first 2000 lines. Do not ingest the whole file.
      - **AVOID** files that look like they are part of a node_modules build or an external library. If it doesn't look like it is code applicable to the application, do not read it. Document it as an external file or library. For files that would look generated or look like build output, also ignore and document the reason it was ignored.
3.  **Read Sub-Context (Child Folders):**
    - Identify direct subdirectories.
    - **Do NOT** recurse into them to read their source code.
    - **Instead**, read the `AGENTS.md` file located inside each subdirectory.
    - _Note:_ Since this process runs depth-first, the child `AGENTS.md` should already exist. If it is missing, note that the subdirectory exists but is undocumented.

## Phase 2: Analysis

Analyze the gathered context to understand:

- **Purpose:** What is the responsibility of this specific folder? (e.g., "Public API Controllers", "Shared Utilities").
- **Patterns:** Are there repeated coding conventions? (e.g., "All controllers inherit from `BaseController`", "No DB access in this layer").
- **Architecture:** How does this folder fit into the larger application (based on the imports/exports you see)?

## Phase 3: Creation

Create (or overwrite) a file named `AGENTS.md` in the current directory.

### `AGENTS.md` Structure Template:

The file must use Markdown and include:

1.  **# Directory Overview**: A high-level summary of what this folder contains and how it fits into the overall picture of the application.
2.  **## Sub-Directories**: A summary list of child folders. Use the information you read from their `AGENTS.md` files to describe them. Do not hallucinate content for folders you didn't check.
3.  **## Key Conventions & Patterns**:
    - Coding style rules observed.
    - Architectural constraints (e.g., "Always use `ServiceX` for logging").
    - Common base classes or interfaces.
    - Sample code snippets for recurring patterns for future developers to follow. Do not provide examples for useless conventions, such as javascript file imports using '@' shorthand or basic things that don't matter. Provide examples of conventions that are clearly defined as a business convention. Language specific conventions are fine, just make sure they are useful. Be specific with these examples, using actual code snippets where possible. We want to ensure that the pattern is clear, the example is realistic, and there is little room to misinterpret the conventions. Do not be afraid to put multiple examples if needed. We can not ever have too many examples.
4.  **## Critical Files**: Briefly describe the most important files in this specific directory (not children).
5.  **## "Gotchas" / Red Flags**: Anything an agent should be careful about (e.g., "This file is auto-generated, do not edit manually").
6.  **Continual Improvement**: Instruct future agents or users to continually update this document as new conventions are discovered, created, or understanding changes. For example, if the user has to clarify something and uses words like 'always', 'never', 'most of the time', etc. it should be in this file, or a parent file. Determine first if the sentiment is that it would only be applicable to a specific folder, or if it might be applicable to an outer folder, even up to the parent project.
7.  **Parent/Child Breadcrumbs**: The benefit of having this file in every directory is that you can go up or down the file path for more context. If you go deeper, you get more specific context. If you go up more, you get broader context. Encourage in this markdown file the traversal up or down the file structure if more context is needed to understand the bigger picture, or conventions in an area. For example, in the Controllers folder, you may want to read the base AGENTS.md in the root folder of the backend directory, as it might contain important information for the backend implementation as a whole.
8.  **Auditing Trail**: Write the date this was last updated. Instead of a user, put 'Auto-Generated by Bootstrap Command'.

# Execution

Execute the necessary commands to read the files, analyze them, and write the `AGENTS.md` file now.
