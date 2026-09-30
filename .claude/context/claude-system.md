# Context — claude-system
> Updated: 2026-09-18
> Loaded via: /ctx 3 claude-system

---

## Files involved
| File | Role |
|------|------|
| `globale/` | Source of truth of the global Claude setup (flat folder) |
| `globale/install-claude-system.sh` | Copies files into `~/.claude/{hooks,commands,templates}`, merges hooks into settings.json |
| `globale/*.sh` | Hooks: session-start, session-stop, post-tool-use, user-prompt-submit, pre-compact, notify |
| `globale/*.md` | CLAUDE.md, README.md, 7 slash commands, 3 templates |

---

## How it works
- Edit in `globale/` and keep `~/.claude/` identical (installed copy). The install script backs up the whole `~/.claude` first, so for small changes copy single files instead.
- Personal settings (model, permissions, autoMode) live only in `~/.claude/settings.json`; `globale/settings.json` carries hooks + plugins only.
- The tldr MCP server is registered in `~/.claude.json` and must point to `/Users/amine/Fenix/mcp-tldr` (repo was moved from `~/Projects`).

---

## Decisions made
- 2026-09-18: default context level is 4 when `.ctx-state` is missing; mandatory menu removed — user runs `/ctx 4` almost always and the menu cost one prompt per session.
- 2026-09-18: level 3/4 context injected once per session via marker `$TMPDIR/claude-ctx-injected-<session_id>` keyed on `level|areas|lastUpdate`; session-start deletes the marker so a compaction re-injects.
- 2026-09-18: Stop hook emits JSON `decision: block` with `exit 0` and embeds the modified-files list in the reason, then empties the log.
- 2026-09-18: post-tool-use skips files under the project's `.claude/` so memory updates don't retrigger the Stop block.
- 2026-09-18: default model Opus 5 (`"model": "opus"`); commands say "keep the session default" instead of naming a model.
- 2026-09-18: tldr fallback to ripgrep MCP when the server is down.
- 2026-09-18: new "Hard rules" section at the TOP of CLAUDE.md: (1) zero comments in code, (2) never commit/push/tag/merge/rebase or offer to — user said the comments rule kept being ignored when buried in Conventions.
- 2026-09-18: commit/push also enforced in `~/.claude/settings.json` with `permissions.deny` on `Bash(git commit *)` and `Bash(git push *)` (deny wins over `Bash(git *)`). Personal setting, not in `globale/settings.json`.

---

## Errors already made in this area
- `grep -c ... || echo 0` yields `0\n0` on an empty file → integer test fails → false block. Use `${VAR:-0}` instead.
- Hook JSON on stdout is ignored with `exit 2`; only stderr is forwarded.
- `"\n"` inside bash double quotes stays literal; use `$'\n'`.

---

## TODO / Tech debt
- [x] 2026-09-18: `autoMode.environment` moved to `Projects/Structura/.claude/settings.local.json`; 15 stale permission rules dropped (backup in `~/.claude/backups/settings.json.2026-09-18.bak`). Unverified: whether `autoMode` is honored from `settings.local.json`.
- [ ] `.modified-files` logs one line per edit, so the same file appears multiple times in the Stop message.
- [ ] `session-start.sh` writes to `/dev/tty` and prints an error when no tty is attached.
- [ ] `pre-compact.sh` still uses top-level `additionalContext` (unverified whether it is honored).
- [x] 2026-09-18: `/init-project` creates `.ctx-state` at level 4. `/add-layer` still says "level 1" (not changed, out of scope).
- [x] 2026-09-18: install script backs up only managed files (CLAUDE.md, settings.json, hooks, commands, templates; ~100K instead of ~630M); rollback is now `cp -R <backup>/. ~/.claude/` — never `rm -rf ~/.claude` with a partial backup.

---

## Investigations done
- 2026-09-18: `globale/` vs `~/.claude/` compared file by file → identical except settings.json (by design).
- 2026-09-18: all four modified hooks pipe-tested against a fixture project (empty log, 3 files, default level, mid-session `/ctx` change, post-compact) → pass.
