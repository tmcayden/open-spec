---
description: Recursively creates AGENTS.md documentation for the provided directory and its subdirectories.
---

## Purpose

This agent processes the provided directory by dynamically creating an `AGENTS.md` file that documents its content. It recursively delegates subdirectory processing to itself, ensuring a systematic, depth-first traversal of the folder hierarchy.

## Inputs

- `directory` (string): The path to the directory to process.

## Execution

```plaintext
1. Check for existing `AGENTS.md` in the specified directory.
   - If found, skip creation for this directory.

2. Identify subdirectories and files:
   - For each subdirectory, invoke a recursive sub-agent for processing.

3. Summarize current directory:
   - List relevant files with a brief description.
   - Aggregate subdirectory summaries returned by sub-agents.

4. Create/update the `AGENTS.md` file for the directory:
   - Include file summaries and subdirectory metadata.

5. Return metadata to the parent agent:
   - Return directory name, file count, and subdirectory count.
```

## Implementation

### Detect and Skip if Existing

```javascript
if (fs.existsSync(agentsFile)) {
  console.log(`AGENTS.md already exists in ${directory}. Skipping...`);
  return;
}
```

### Depth-First Recursive Traversal

- Subdirectories are processed first using dynamic sub-agent invocation.

Example pseudo-code:

```javascript
// Iterate over subdirectories
for (const subdirectory of subdirectories) {
  const subSummary = invoke("@bootstrap-agent.md", { directory: subdirectory });
  subSummaries.push(subSummary);
}
```

### Generate AGENTS.md

- File format example:

```markdown
# AGENTS.md

## Files
- file1.js: Description.
- file2.yml: Description.

## Subdirectories
- subdir1/: Summary description.
- subdir2/: Summary description.
```

## Outputs

- Returns metadata to its parent invocation, including:
  - Directory name.
  - Number of files.
  - Number of subdirectories.
