---
description: Add a new sub-project/layer to the monorepo
---

# /add-layer — Add new layer to monorepo

Initialize `.claude/` for a new sub-project and update parent.

## Operating constraints

1. **Model**: keep the session default. Don't switch.
2. **NO subagents, NO Plan mode**.
3. **Max 10 Reads** to explore the new layer.
4. Same tool restrictions as `/init-project` (tldr primary, no bash find/ls).

## Procedure

### 1. Input
If not provided in arguments, ask:
- Layer name (e.g. `mobile-ios`)
- Relative path from parent folder (e.g. `./mobile-ios`)

### 2. Verify
- Does the path exist?
- Does `<path>/.claude/ARCHITECTURE.md` already exist?
  - Yes → ask confirmation before overwriting
  - No → proceed

### 3. Analyze new layer
Same flow as `/init-project` but scoped only to the new layer's path:
- Detect stack
- tldr_tree + tldr_structure
- Identify entry points and APIs used toward other layers

### 4. Create new layer's `.claude/`
- ARCHITECTURE.md compiled with real data
- ERRORS.md empty
- .ctx-state level 1
- .tldrignore copied from template
- context/ empty

### 5. Update parent ARCHITECTURE.md
- Add row in "Connected layers"
- Add row in "Layers added over time" with date and reason
- Update "Main flows" ONLY if this new layer obviously interacts with existing ones

### 6. Summary
```
✅ Layer [name] added

Path: [path]
Stack: [brief]
Files created in [path]/.claude/
Parent ARCHITECTURE updated.

Suggestion: to work on this layer use `cd [path]` and `/ctx 1`.
```

## What NOT to do
- Do NOT recursively initialize sub-folders of the new layer
- Do NOT spawn subagents
- Do NOT Read large files of the new layer
