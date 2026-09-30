---
description: Sync parent ARCHITECTURE.md after cross-layer changes
---

# /sync-arch — Parent ARCHITECTURE sync

Update parent's `.claude/ARCHITECTURE.md` by reading sub-projects.

## STRICT operating constraints

1. **Model**: keep the session default. Don't switch.
2. **NO subagents, NO Plan mode**.
3. **Read only ARCHITECTURE.md files of layers**, nothing else. Max 10 files.
4. **NO code exploration** of sub-projects.
5. **Output target**: max 1,500 tokens + diff of changes.

## Procedure

### 1. Verify position
Are you in a parent folder?
- Check that `.claude/ARCHITECTURE.md` exists in CWD
- Check that there are sub-folders with `.claude/ARCHITECTURE.md`

If not in parent → stop and warn:
```
⚠️ This doesn't seem to be a monorepo parent (missing .claude/ in CWD or sub-projects).
Run from parent folder, not from sub-project.
```

### 2. Read sub-projects
For each `<subfolder>/.claude/ARCHITECTURE.md` that exists (max 10):
- Read ONLY ARCHITECTURE.md
- Extract: stack, role, entry points, declared cross-layer flows

### 3. Update parent ARCHITECTURE.md

Update ONLY these sections:
- **Connected layers**: updated table with all detected sub-projects
- **Main flows**: ONLY flows crossing multiple layers (real cross-layer)

Do NOT touch:
- Protected zones
- Architectural decisions (these are historical, don't change)
- Layers added over time (history, don't modify retroactively)

### 4. Show diff
Show user DIFF of modified sections (unified diff format or "before/after"). Do NOT overwrite without showing what changes.

### 5. Confirm
```
✅ Parent ARCHITECTURE synced.

Sections updated:
- Connected layers ([N] layers detected)
- Main flows ([M] cross-layer flows)

Sections preserved: Protected zones, Architectural decisions, History.
```

## What NOT to do
- Do NOT Read code in sub-projects, only ARCHITECTURE.md
- Do NOT overwrite without showing diff
- Do NOT touch "Architectural decisions" or "Protected zones" sections
- Do NOT spawn subagents
- Do NOT use Plan mode
