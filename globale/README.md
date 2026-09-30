# Claude System v2

Persistent memory and optimization system for Claude Code.
Reduces token consumption, eliminates blind exploration, maintains context across sessions with explicit levels.

---

## What changed in v2

- **5 explicit context levels** declared via `/ctx N` (no more automatic context file matching)
- **Opus 5 as default model**; commands never switch model on their own
- **Strict operating constraints** in all commands to prevent subagent fan-out
- **Self-healing context**: when info is missing, Claude proposes `/investigate` instead of exploring blindly
- **Deterministic user-prompt-submit hook**: reads `.ctx-state`, no more regex
- **Auto backup** before every install/update
- **All instructions in English** for precision (chat replies remain in Italian)

---

## Philosophy

The better the system works, the fewer prompts are needed to make it work.
Goal is NOT just saving tokens: it's getting to the right result on the first try.

---

## Prerequisites

- [Claude Code](https://claude.ai/code) installed
- [tldr MCP](https://github.com/aminebnz/mcp-tldr) configured (TLDR server)
- Node.js + npx
- Python 3.11+
- `jq` (`brew install jq`) optional

---

## Installation

```bash
git clone <repo>
cd <repo>/globale
bash install-claude-system.sh
```

The script does **automatic backup** of the managed files only (`CLAUDE.md`, `settings.json`, `hooks/`, `commands/`, `templates/`) to `~/.claude.backup-<timestamp>`.

Restart Claude Code after installation.

---

## 5 context levels system

User explicitly declares the level via `/ctx`:

| Command | What loads | When |
|---------|------------|------|
| `/ctx 0` | Nothing | Brainstorm, general design |
| `/ctx 1` | Local ARCHITECTURE + ERRORS | Targeted fixes, quick tasks |
| `/ctx 2` | + parent ARCHITECTURE | Cross-layer monorepo features |
| `/ctx 3 area1 area2` | + specific area contexts | Deep refactor |
| `/ctx 4` | Everything (parent + all contexts) | Large architectural decisions |

State saved in `.claude/.ctx-state` (JSON).

If no state declared → level 4 is the default (no menu, no extra prompt).

---

## Typical workflow

### New project
```bash
cd /path/to/project
claude
```
Inside Claude:
```
/init-project
```
Creates `.claude/` with ARCHITECTURE/ERRORS/.ctx-state (level 4) and empty context folder.

### Normal session
1. Open Claude in project
2. Hook loads the declared level (level 4 if none declared)
3. Run `/ctx N` if you want to change level
4. Work
5. If Claude detects missing context for an area → proposes `/investigate`
6. End of session: `/end-session` updates memory + asks if `/clear`

### On a complex area for the first time
```
/ctx 3 auth   ← activates level 3 with auth area
              ← if context/auth.md doesn't exist, Claude will propose /investigate auth
```

### Cross-layer refactor (monorepo)
```
/ctx 2        ← parent + local
[work]
/sync-arch    ← if changes impact other layers
/end-session  ← close
```

---

## Available commands

| Command | Function |
|---------|----------|
| `/ctx [N] [areas]` | Declare context level |
| `/ctx status` | Show current state |
| `/ctx reset` | Clear state (back to virgin) |
| `/init-project` | Initialize `.claude/` on new project |
| `/end-session` | Close: update memory + ask /clear |
| `/investigate [area]` | Create/update detailed area context |
| `/sync-arch` | Sync parent ARCHITECTURE (monorepo) |
| `/add-layer [name] [path]` | Add sub-project to monorepo |

---

## Per-project `.claude/` structure

```
your-project/
└── .claude/
    ├── ARCHITECTURE.md       (project skeleton/summary)
    ├── ERRORS.md             (errors not to repeat)
    ├── .ctx-state            (current level, JSON)
    ├── .modified-files       (modified files log for session-stop)
    ├── .tldrignore           (tldr indexing patterns)
    ├── .backups/             (ARCHITECTURE backups before changes)
    └── context/
        ├── auth.md           (area details)
        ├── payments.md
        └── [area].md
```

---

## Models per command

| Command | Model |
|---------|-------|
| Interactive coding | Opus 5 (session default) |
| All `/` commands | Session default, never switched (`/end-session` with strict constraints) |

All commands have **explicit constraints** against Plan mode, subagents, and excessive Reads.

---

## Self-healing context

If Claude works on a task and realizes it has insufficient context on the area:

```
Claude: "Per questo task mi servirebbe context sull'area `auth`. 
        Vuoi che lanci /investigate auth per crearlo?"
User: ok
Claude: [launches /investigate auth]
        [creates .claude/context/auth.md]
        "Context creato. Riprendo il task originale ora?"
User: ok
Claude: [resumes task with updated context]
```

NO blind exploration. Always user confirmation.

---

## Thinking on-demand

Default: no thinking.

Activate via prefix:
- `think` → light thinking
- `think hard` → medium
- `ultrathink` → strong

Example: `ultrathink, c'è una race condition in auth, capisci perché succede solo in produzione`.

Claude can also suggest it after a shallow first answer: "Vuoi che riprovi con `think hard`?".

---

## Lazy migration of existing projects

When working on an old project with v1 `.claude/`:
- Run `/ctx 1` to declare level → `.ctx-state` is created
- Continue working normally
- The system uses what's already there (existing ARCHITECTURE, contexts)
- No mass migration needed

If you want active migration of a specific project, in the future we'll implement `/upgrade-arch`.

---

## Rollback

If install did automatic backup:
```bash
ls -d ~/.claude.backup-*
cp -R ~/.claude.backup-<timestamp>/. ~/.claude/
```

---

## Uninstall

```bash
rm -rf ~/.claude/hooks ~/.claude/commands ~/.claude/templates
rm ~/.claude/CLAUDE.md
# Remove hooks from settings.json manually or:
python3 -c "
import json, os
p = os.path.expanduser('~/.claude/settings.json')
with open(p) as f: s = json.load(f)
s.pop('hooks', None)
with open(p, 'w') as f: json.dump(s, f, indent=2)
"
```

---

## Troubleshooting

**Hooks not working:**
```bash
chmod +x ~/.claude/hooks/*.sh
ls -la ~/.claude/hooks/
```

**`/ctx` not found:**
```bash
ls ~/.claude/commands/ctx.md
```
If missing, re-run `bash install-claude-system.sh`.

**Wrong context level loaded:**
- Check level: `/ctx status` (no `.ctx-state` → default level 4)
- `/ctx N` to change it, `/ctx reset` to go back to the default

**user-prompt-submit hook not injecting context:**
- Check level: `/ctx status`
- Levels 0, 1, 2 → injection done by session-start, not user-prompt-submit
- Levels 3, 4 → user-prompt-submit injects area contexts ONCE per session (again after a `/ctx` change or a compaction)

---

## State files (for debugging)

```
.claude/.ctx-state          → JSON with declared level + areas
.claude/.modified-files     → log of touched files in session
.claude/.tldrignore         → patterns ignored by tldr
.claude/.backups/           → ARCHITECTURE.md backups before overwrites
```
