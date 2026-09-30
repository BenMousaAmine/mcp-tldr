---
description: Migrate existing v1 .claude/ to v2 system. Splits monolithic ARCHITECTURE into per-area context files.
---

# /upgrade-arch — Migrate project to system v2

Migrate an existing project that has v1 `.claude/` (ARCHITECTURE.md but no `.ctx-state`) to v2. Splits monolithic ARCHITECTURE.md content into per-area `context/[area].md` files for use with `/ctx 3 [area]`.

## STRICT operating constraints

1. **Model**: keep the session default. Don't switch.
2. **NO subagents, NO Plan mode**.
3. **Max 5 Read** total. This is migration, not exploration.
4. **NO bash `find`, `ls`, `grep`** for project exploration.
5. **Output target**: max 1500 tokens.

---

## Step 1 — Pre-checks (HARD ERRORS)

Execute these IN ORDER. STOP at first failure.

**1.1 Does `.claude/` exist?**
```bash
test -d .claude && echo "OK" || echo "MISSING"
```
If MISSING:
```
❌ Nessun .claude/ trovato in questo progetto.
Lancia /init-project per inizializzare il sistema da zero.
```
STOP. Do NOT proceed.

**1.2 Does `.claude/ARCHITECTURE.md` exist?**
If NOT:
```
❌ .claude/ esiste ma manca ARCHITECTURE.md.
Lancia /init-project per inizializzare correttamente la struttura.
```
STOP.

**1.3 Already migrated?** Check `.claude/.ctx-state`:
```bash
test -f .claude/.ctx-state && echo "MIGRATED" || echo "OK"
```
If MIGRATED:
```
❌ Progetto già migrato a v2 (.ctx-state esiste).
Nessuna azione necessaria.
```
STOP. Do NOT re-migrate.

---

## Step 2 — Read current state (max 3 Reads)

Read these files:
1. `.claude/ARCHITECTURE.md` (always)
2. `.claude/ERRORS.md` (if exists)
3. List `.claude/context/` via Glob (NOT bash `ls`)

Identify and remember:
- Project type (from Stack section)
- Existing `.claude/context/*.md` files (already-extracted areas — DO NOT touch these)
- Sections in ARCHITECTURE.md that look like areas:
  - Sub-sections under "Flussi principali" / "Main flows" (e.g. Auth, Pagamenti, Chat)
  - Domain-specific sections (e.g. "Stripe integration", "Email flow")

---

## Step 3 — Detect monorepo (auto level)

Check parent folder for `.claude/ARCHITECTURE.md`:
```bash
test -f "$(dirname "$PWD")/.claude/ARCHITECTURE.md" && echo "MONOREPO" || echo "STANDALONE"
```

- STANDALONE → suggested initial level: **1**
- MONOREPO → ask user explicitly:
  ```
  📁 Rilevato monorepo (parent ha .claude/).
  Quale livello iniziale per .ctx-state?
    1 = scheletro locale solo
    2 = scheletro locale + parent (raccomandato per monorepo)
  Rispondi 1 o 2.
  ```
  WAIT for response.

---

## Step 4 — Propose split candidates

Analyze ARCHITECTURE.md content. Build list of candidate areas to extract:

**Inclusion criteria:**
- Has its own sub-section in "Flussi principali" or "Main flows"
- Has at least 5 lines of content
- Has a clear name (auth, payments, chat, training, admin, etc.)

**Exclusion criteria:**
- Already has `.claude/context/[area].md` (skip, already extracted)
- Section is generic structural info (e.g. "Stack", "Layer collegati", "Entry points")

Show user (in Italian):

```
🔍 Analisi ARCHITECTURE.md completata.

Aree candidate da estrarre in context/:

  [auth]      — sezione "1. Registrazione + Pagamento" (~N righe)
  [training]  — sezione "3. Training (scheda mensile)" (~M righe)
  [chat]      — sezione "4. Chat (solo Premium)" (~K righe)
  [admin]     — sezione "5. Admin: gestione protocolli" (~J righe)

Aree GIÀ presenti in context/ (non toccate): [lista da step 2]

Cosa fare?
  1) Estrai TUTTE le aree candidate
  2) Estrai solo alcune (specifica: es. "auth chat")
  3) NON estrarre niente, crea solo i file di stato
  4) Annulla migrazione

Rispondi con il numero (e per opzione 2, le aree).
```

WAIT for user response.

---

## Step 5 — Backup ARCHITECTURE.md

Before ANY modification (only if Step 4 choice = 1 or 2):
```bash
mkdir -p .claude/.backups
cp .claude/ARCHITECTURE.md ".claude/.backups/ARCHITECTURE.md.$(date +%Y%m%d-%H%M%S)"
```

---

## Step 6 — Execute migration

### Choice 4: cancel
Output: `🛑 Migrazione annullata.` STOP.

### Choice 3: state files only
Skip extraction. Go directly to Step 7.

### Choices 1 or 2: extract areas

For EACH area to extract, in order:

**6.A Create `.claude/context/[area].md`**

Use this structure (in English headers, content from ARCHITECTURE):

```markdown
# Context — [area]
> Extracted from ARCHITECTURE.md by /upgrade-arch on [DATE]
> Loaded via: /ctx 3 [area]

---

## Files involved
[parse from ARCHITECTURE if file paths are mentioned, else "[da definire]"]

## How it works
[copy the extracted section content from ARCHITECTURE, max 15 lines]

## Decisions made
[scan ARCHITECTURE "Decisioni architetturali" for entries mentioning this area, copy them. Else "[da definire]"]

## Errors already made in this area
[scan ERRORS.md if exists for entries mentioning this area, copy them. Else "[da definire]"]

## TODO / Tech debt
[da definire]

## Investigations done
[da definire]
```

**6.B Update ARCHITECTURE.md (Minimum-invasive)**

Strategy A (minimum invasive — chosen by user Q4):
- DO NOT remove the original section content from ARCHITECTURE.md
- ONLY add a new section "Areas with detailed context" if missing
- Add the extracted area to that section (see Step 7)

This preserves the ARCHITECTURE.md as backup-readable AND gives Claude finer-grained context loading.

---

## Step 7 — Update "Areas with detailed context" section

In ARCHITECTURE.md, ensure section exists. If not, add it AFTER "Layer collegati" section (or at end if not found).

Format:

```markdown
## Areas with detailed context
> Loadable via /ctx 3 [area].

| Area | One-line summary | Context file |
|------|------------------|--------------|
| auth | [first ~80 chars from "How it works" of context/auth.md] | `.claude/context/auth.md` |
| training | [...] | `.claude/context/training.md` |
| feedback | [...] | `.claude/context/feedback.md` |
```

Include:
- Areas extracted in this session
- Areas already existing in `.claude/context/` from before
- Sort alphabetically

If section already exists but is incomplete: add only missing rows.

---

## Step 8 — Create v2 state files

Always (idempotent, only create if missing):

**8.1 `.claude/.ctx-state`**
```bash
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
```

```json
{
  "level": <1 or 2 from Step 3>,
  "areas": [],
  "lastUpdate": "<TS>",
  "version": "2.0"
}
```

**8.2 `.claude/.tldrignore`**
```bash
cp ~/.claude/templates/.tldrignore .claude/.tldrignore
```

**8.3 `.claude/.backups/`** create folder if not exists (already done in Step 5 if extracted).

**8.4 `.claude/.modified-files`** create empty:
```bash
touch .claude/.modified-files
```

---

## Step 9 — Final summary

Output (in Italian):

```
✅ Migrazione progetto [project name from ARCHITECTURE title] completata.

Configurazione:
- Tipo: [standalone | monorepo]
- Livello iniziale: [N]

File creati:
- .claude/.ctx-state (livello [N])
- .claude/.tldrignore
- .claude/.backups/
- .claude/.modified-files

Aree estratte (Step 6):
- [area1]: .claude/context/[area1].md
- [area2]: .claude/context/[area2].md
[oppure: "Nessuna (scelta opzione 3)"]

ARCHITECTURE.md:
- Backup: .claude/.backups/ARCHITECTURE.md.[timestamp]
- Sezione "Areas with detailed context" aggiornata con [N] aree

Suggerimento prossimo passo:
- /ctx [N] per attivare il livello suggerito
- /ctx 3 [area] se vuoi caricare context specifico di un'area appena estratta
```

---

## What NOT to do

- Do NOT use Plan mode
- Do NOT spawn subagents
- Do NOT do code exploration of the project source
- Do NOT auto-extract areas without user confirmation in Step 4
- Do NOT touch ERRORS.md (preserve as-is)
- Do NOT touch existing `context/[area].md` files (preserve as-is)
- Do NOT modify ARCHITECTURE.md without backup in `.backups/`
- Do NOT remove content from ARCHITECTURE.md (minimum-invasive: only add the "Areas" section)
- Do NOT proceed if any pre-check in Step 1 fails

---

## Idempotency

Running this command twice: blocks at Step 1.3 (already migrated). Safe.

To re-migrate after manual changes: delete `.ctx-state` first, then run again. Existing context files are preserved (won't be overwritten).
