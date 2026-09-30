---
description: Declare context level for current session (0-4). E.g. /ctx 3 auth payments
---

Arguments received: $ARGUMENTS

# /ctx command — Context level declaration

## CRITICAL OPERATING RULES
- Model: keep the session default, don't switch.
- NO subagents, NO Plan mode.
- Allowed tools: ONLY Bash (for timestamp + file ops) and Write (only when creating/updating .ctx-state).
- This command MUST NOT execute the user's task. It only manages context state.

## Behavior depending on $ARGUMENTS

Parse the first token of $ARGUMENTS. Behavior:

---

### Empty arguments → SHOW MENU ONLY

If $ARGUMENTS is empty or contains only whitespace:

**DO NOT use Write. DO NOT create any file. DO NOT touch .ctx-state.**

Output ONLY this menu to the user (in Italian intro, options as-is) and STOP:

```
🎚️ Livelli di context disponibili:

  /ctx 0           → Vergine. Per: brainstorm, design generale.
  /ctx 1           → Scheletro locale. Per: fix mirati, task quick.
  /ctx 2           → Scheletro + parent. Per: feature cross-layer monorepo.
  /ctx 3 [area]    → Scheletro + context area. Per: refactor profondo.
  /ctx 4           → Tutto. Per: decisioni architetturali grandi.

Stato corrente: lancia `/ctx status` per vedere il livello attuale.
```

End. No other action.

---

### First arg is a number 0-4 → WRITE .ctx-state

If first token is `0`, `1`, `2`, `3`, or `4`:

1. Get current ISO timestamp via Bash: `date -u +"%Y-%m-%dT%H:%M:%SZ"`
2. If level is `3`, the remaining tokens are area names. Otherwise areas list is empty.
3. For level `3` only: verify each area has a corresponding `.claude/context/[area].md` file:
   - If a file is missing, mention it: "⚠️ context/[area].md non esiste, vuoi che lo crei con /investigate [area]?"
   - But still write the state with all requested areas.
4. Write `.claude/.ctx-state` with this exact JSON structure (use the timestamp from step 1):

```json
{
  "level": <number>,
  "areas": [<area1>, <area2>],
  "lastUpdate": "<timestamp from bash>"
}
```

5. Output a single confirmation line in Italian:

```
✅ Context livello [N] attivo[, aree: a, b, c].
```

---

### First arg is "status" → SHOW STATE

If first token is `status`:

1. Read `.claude/.ctx-state` (if it doesn't exist, output: "⚠️ Nessuno stato dichiarato: è attivo il default, livello 4. Lancia `/ctx [livello]` per cambiarlo.")
2. Show in Italian:

```
📊 Stato corrente
- Livello: N
- Aree caricate: [list separated by comma, or "nessuna"]
- Ultimo aggiornamento: [timestamp]
```

---

### First arg is "reset" → DELETE .ctx-state

If first token is `reset`:

1. Run via Bash: `rm -f .claude/.ctx-state`
2. Output: `🗑️ Stato cancellato. La prossima sessione partirà dal livello 4 (default).`

---

### Any other first arg → ERROR

If first token is anything else (e.g. `foo`):

Output:
```
❌ Argomento non riconosciuto: [arg]
Sintassi: /ctx [0-4] [aree...] | /ctx status | /ctx reset | /ctx
```

---

## Important reminders
- Do NOT execute the user's actual task. Only manage context state.
- Context file injection is handled by hooks `session-start.sh` and `user-prompt-submit.sh`. NOT by you here.
- Changing level mid-session: already-loaded context remains in the session window. To start clean, suggest `/clear` to the user.