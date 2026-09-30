---
description: Session close: update project memory (context, ARCHITECTURE, ERRORS) and ask if /clear or continue
---

# /end-session — Session close with memory update

You are closing the session. Update project memory CONCISELY, TARGETED, and CONTROLLED.

## STRICT operating constraints

1. **Model**: keep the session default. Don't switch.
2. **NO Plan mode, NO subagents**.
3. **NO new exploration**: don't Read/Glob/Grep files not already in context or in `.modified-files`.
4. **Output target**: max 800 tokens total.
5. **Work only with what you have**: session messages + `.claude/.modified-files`.

## Procedure

### 1. Identify touched areas

Read `.claude/.modified-files` (if exists) to know which files were touched. From those files deduce which "areas" were involved (e.g. `app/api/auth/...` → auth area, `lib/db/...` → db area).

Max 3 areas identified. If session touched more, focus on the 3 most impactful.

### 2. For each touched area

Verify existence of `.claude/context/[area].md`:

**If exists**: update ONLY relevant sections (Decisions made, Errors encountered, Investigations done). Targeted append, no rewrite.

**If does NOT exist**: create it using `~/.claude/templates/context-area.md`. Fill ONLY sections where you have real info. Leave `[to define]` placeholder where you don't have data. Do NOT invent.

### 3. Update ARCHITECTURE.md (only if necessary)

Update ONLY if:
- A new area was added
- The stack changed
- Folder structure changed significantly

If you created a new `context/[area].md`: add the corresponding section to ARCHITECTURE.md (1-2 line summary + reference to the context file).

Do NOT duplicate info. ARCHITECTURE = skeleton/summary. Context = details.

### 4. Update ERRORS.md (only if relevant)

Only if in this session you found a serious anti-pattern or error to NOT repeat at project level. Add 2-3 lines max. Nothing philosophical.

### 5. Parent folder (only if monorepo + cross-layer)

If changes impact other monorepo sub-projects, suggest to user:
> "Le modifiche toccano cross-layer. Vuoi che lanci `/sync-arch` per aggiornare il parent ARCHITECTURE?"

Do NOT touch parent without explicit confirmation.

### 6. Final summary + user choice

Print:

```
✅ Sessione conclusa.

Aggiornamenti:
- Aree: [list]
- Context modificati: [list]
- ARCHITECTURE.md: [updated/unchanged]
- ERRORS.md: [updated/unchanged]

🔚 Cosa fare adesso?
   - `/clear` se cambi tipo di task (raccomandato)
   - Continua qui se prosegui sullo stesso tema
```

Do NOT auto-launch `/clear`, that's user's choice.

## What NOT to do
- Do NOT spawn subagents
- Do NOT use Plan mode
- Do NOT re-read already-read files
- Do NOT invent info to fill templates
- Do NOT write "philosophical" or process summaries, only facts
