---
description: Initialize the .claude/ memory system in the current project
---

# /init-project — Memory system initialization

Analyze the current project and create the `.claude/` structure with initial files.

## STRICT operating constraints

1. **Model**: keep the session default. Don't switch.
2. **NO subagents, NO Plan mode**.
3. **Max 10 Reads** to explore the project. If more is needed, it's a monorepo → identify only top-level and suggest `/add-layer` for sub-projects.
4. **Primary tools**: tldr_tree, tldr_structure, ripgrep. NO bash `find`, `ls`, `grep`.
5. **Output**: only files created + 5-7 lines final summary.

## Procedure

### 1. Pre-check
- Does `.claude/ARCHITECTURE.md` already exist? → ask user confirmation before overwriting.
- If user confirms: proceed and backup existing `ARCHITECTURE.md` to `.claude/.backups/ARCHITECTURE.md.[timestamp]`.

### 2. Detect stack
Identify the project stack by reading standard manifest files (e.g. `package.json`, `composer.json`, `Podfile`, `build.gradle`, `pubspec.yaml`, `requirements.txt`/`pyproject.toml`, `go.mod`, `Cargo.toml`). Max 1 Read per file if it exists.

### 3. Map structure
Use MANDATORILY in this order:
1. `tldr_warm` to index
2. `tldr_tree` for tree (max 2 levels deep)
3. `tldr_structure` with detected lang (for top-level classes/functions)

Do NOT use bash `ls`, `find`, or Glob for exploration.

### 4. Determine project type
Classify as: `monorepo-root`, `backend`, `frontend`, `mobile-ios`, `mobile-android`, `fullstack`, `library`, `tool`.

### 5. Create .claude/ structure
```
.claude/
├── ARCHITECTURE.md       (compiled from template, real data)
├── ERRORS.md             (empty, ready)
├── .ctx-state            (level 4 default)
├── .tldrignore           (copied from template)
├── context/              (empty folder)
│   └── .gitkeep
└── .backups/             (empty folder, for future backups)
```

Compile ARCHITECTURE.md using `~/.claude/templates/ARCHITECTURE.md`. Sections:
- Stack: real data from package.json/etc
- Layer structure: max 15 lines from tldr_tree
- Connected layers: only if monorepo
- Main flows: ONLY if obvious from code (max 3, no filler)
- Entry points: only if found with certainty
- Where to start: minimal table with real paths

Do NOT invent flows or architectural decisions. Leave `[to define]` where you have no data.

### 6. Copy .tldrignore
Copy `~/.claude/templates/.tldrignore` to `.claude/.tldrignore` (for tldr indexing).

### 7. Create initial .ctx-state
Create `.claude/.ctx-state` with:
```json
{
  "level": 4,
  "areas": [],
  "lastUpdate": "<ISO timestamp>",
  "version": "2.0"
}
```

Level 4 default = everything loaded (ARCHITECTURE + ERRORS + parent + all context files).

### 8. If monorepo-root
For each sub-folder with its own detected stack, do NOT auto-initialize. Suggest:
> "Sub-projects detected: [list]. For each one use `/add-layer [name]` when you work on it."

### 9. Final summary (max 7 lines)
```
✅ .claude/ system initialized

Type: [project type]
Stack: [one-line summary]
Files created: ARCHITECTURE.md, ERRORS.md, .ctx-state, .tldrignore, context/

Suggestion:
- Level 4 is active by default; run `/ctx N` to lower it
- Use `/investigate [area]` to deepen a specific area
```

## What NOT to do
- Do NOT explore every folder recursively
- Do NOT Read files > 500 lines
- Do NOT spawn subagents
- Do NOT invent architectural decisions
- Do NOT auto-initialize monorepo sub-projects
