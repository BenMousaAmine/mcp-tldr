---
description: Deep investigation of a project area, saves to .claude/context/[area].md
---

# /investigate — Project area investigation

Argument: $ARGUMENTS (area name, e.g. auth, payments, ui)

Goal: create or update `.claude/context/[area].md` with in-depth info about the area, reusable in future sessions via `/ctx 3 [area]`.

## STRICT operating constraints

1. **Model**: keep the session default. Don't switch.
2. **NO subagents, NO Plan mode, NO Task tool**.
3. **Primary tools**: ripgrep MCP, tldr_context, tldr_structure, tldr_impact. NO bash `grep`, `find`, `ls`.
4. **Read max 10 files**. If more is needed, the area is too broad → suggest user split into sub-areas.
5. **Output target**: max 2,500 tokens in the context file.

## Procedure

### 1. Verify area name
If argument is empty or ambiguous, ask user to specify. Don't invent areas.

### 2. Identify relevant files
Use **first** ripgrep MCP or tldr_impact to find files relevant to the area. NO blind Glob/Read.

Examples:
- area = "auth" → search patterns like "login", "signup", "session", "jwt", "auth" in relevant files
- area = "payments" → search "stripe", "checkout", "subscription", "invoice"

Limit to max 10 relevant files.

### 3. Analyze
For identified files:
- Use `tldr_context` for files > 200 lines
- Read only for critical files < 200 lines
- Identify: flow, patterns, dependencies, fragile points

### 4. Write/update `.claude/context/[area].md`
Use template `~/.claude/templates/context-area.md`. Fill ONLY sections with real data. Leave `[to define]` where you have no info.

Minimum sections to populate:
- Files involved
- How it works (max 10 lines)
- Architectural decisions found (with date if possible)

If you have little info: don't fill with filler, write less and better.

### 5. Update ARCHITECTURE.md
If this is a new area not yet in ARCHITECTURE.md:
- Add brief section (1-2 line summary + reference to `context/[area].md`)
- Do NOT duplicate context content

If area already exists in ARCHITECTURE: update summary only if it changed.

### 6. Summary to user
```
🔍 Investigation [area] complete

Files analyzed: N
Patterns identified: [brief list]
Files created/updated:
- .claude/context/[area].md
- .claude/ARCHITECTURE.md (if updated)

Suggestion: load this context in future sessions via `/ctx 3 [area]`.
```

## Self-healing after investigate

If this `/investigate` was launched as self-healing (Claude stopped during a task for missing context), after completing ask the user:
> "Context creato. Vuoi che riprenda il task originale ora?"

## What NOT to do
- Do NOT explore the whole codebase deeply to fill every section
- Do NOT invent "plausible" architectural decisions
- Do NOT spawn subagents
- Do NOT use Plan mode
- Do NOT Read files > 1000 lines (use tldr only)
