#!/bin/bash
# install-claude-system.sh — v2.1
# Installs or updates the Claude system in ~/.claude/
# Usage: bash install-claude-system.sh

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TS=$(date +%Y%m%d-%H%M)

echo "🚀 Installing/Updating Claude system v2"
echo ""

# ─────────────────────────────────────────
# 0. Auto backup if ~/.claude exists
# ─────────────────────────────────────────
if [ -d ~/.claude ]; then
  BACKUP_DIR="$HOME/.claude.backup-$TS"
  echo -e "${BLUE}📦 Auto backup to $BACKUP_DIR${NC}"
  mkdir -p "$BACKUP_DIR"
  for ITEM in CLAUDE.md settings.json hooks commands templates; do
    [ -e ~/.claude/"$ITEM" ] && cp -R ~/.claude/"$ITEM" "$BACKUP_DIR/"
  done
  echo -e "${GREEN}✅ Backup complete (managed files only)${NC}"
  echo ""
fi

# ─────────────────────────────────────────
# 1. Folder structure
# ─────────────────────────────────────────
mkdir -p ~/.claude/hooks
mkdir -p ~/.claude/templates
mkdir -p ~/.claude/commands
echo -e "${GREEN}✅ Folders ready${NC}"

# ─────────────────────────────────────────
# 2. Global CLAUDE.md
# ─────────────────────────────────────────
cp "$SCRIPT_DIR/CLAUDE.md" ~/.claude/CLAUDE.md
echo -e "${GREEN}✅ CLAUDE.md installed${NC}"

# ─────────────────────────────────────────
# 3. settings.json (merge if exists)
# ─────────────────────────────────────────
if [ -f ~/.claude/settings.json ]; then
  echo -e "${YELLOW}⚠️  settings.json exists — merging hooks (preserves existing enabledPlugins)${NC}"
  export SCRIPT_DIR
  python3 - <<'PYEOF'
import json, os, sys

home_settings = os.path.expanduser("~/.claude/settings.json")
script_dir = os.environ.get("SCRIPT_DIR", os.path.dirname(os.path.abspath(__file__)))
new_settings_path = os.path.join(script_dir, "settings.json")

with open(home_settings) as f:
    existing = json.load(f)

with open(new_settings_path) as f:
    new = json.load(f)

# Merge enabledPlugins (preserve existing, add new)
existing_plugins = existing.get("enabledPlugins", {})
new_plugins = new.get("enabledPlugins", {})
for k, v in new_plugins.items():
    if k not in existing_plugins:
        existing_plugins[k] = v
existing["enabledPlugins"] = existing_plugins

# Overwrite hooks (they're part of the system)
existing["hooks"] = new.get("hooks", {})

with open(home_settings, "w") as f:
    json.dump(existing, f, indent=2)

print("Merge OK")
PYEOF
else
  cp "$SCRIPT_DIR/settings.json" ~/.claude/settings.json
fi
echo -e "${GREEN}✅ settings.json installed${NC}"

# ─────────────────────────────────────────
# 4. Hook scripts (including notify.sh)
# ─────────────────────────────────────────
cp "$SCRIPT_DIR/session-start.sh" ~/.claude/hooks/
cp "$SCRIPT_DIR/session-stop.sh" ~/.claude/hooks/
cp "$SCRIPT_DIR/post-tool-use.sh" ~/.claude/hooks/
cp "$SCRIPT_DIR/user-prompt-submit.sh" ~/.claude/hooks/
cp "$SCRIPT_DIR/pre-compact.sh" ~/.claude/hooks/
cp "$SCRIPT_DIR/notify.sh" ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh
echo -e "${GREEN}✅ Hook scripts installed (including notify.sh)${NC}"

# ─────────────────────────────────────────
# 5. Custom commands (including /upgrade-arch)
# ─────────────────────────────────────────
cp "$SCRIPT_DIR/init-project.md" ~/.claude/commands/
cp "$SCRIPT_DIR/sync-arch.md" ~/.claude/commands/
cp "$SCRIPT_DIR/add-layer.md" ~/.claude/commands/
cp "$SCRIPT_DIR/end-session.md" ~/.claude/commands/
cp "$SCRIPT_DIR/investigate.md" ~/.claude/commands/
cp "$SCRIPT_DIR/ctx.md" ~/.claude/commands/
cp "$SCRIPT_DIR/upgrade-arch.md" ~/.claude/commands/
echo -e "${GREEN}✅ Custom commands installed (including /ctx and /upgrade-arch)${NC}"

# ─────────────────────────────────────────
# 6. Templates
# ─────────────────────────────────────────
cp "$SCRIPT_DIR/ARCHITECTURE.md" ~/.claude/templates/
cp "$SCRIPT_DIR/context-area.md" ~/.claude/templates/
cp "$SCRIPT_DIR/ERRORS.md" ~/.claude/templates/
cp "$SCRIPT_DIR/.tldrignore" ~/.claude/templates/
echo -e "${GREEN}✅ Templates installed${NC}"

# ─────────────────────────────────────────
# 7. Verification
# ─────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✅ Claude system v2 installed${NC}"
echo ""
echo "Structure ~/.claude/:"
echo "  ├── CLAUDE.md                  (global instructions)"
echo "  ├── settings.json              (hooks + plugins)"
echo "  ├── hooks/"
echo "  │   ├── session-start.sh"
echo "  │   ├── session-stop.sh"
echo "  │   ├── post-tool-use.sh"
echo "  │   ├── user-prompt-submit.sh"
echo "  │   ├── pre-compact.sh"
echo "  │   └── notify.sh              (macOS native + Warp tab switch)"
echo "  ├── commands/"
echo "  │   ├── ctx.md"
echo "  │   ├── upgrade-arch.md        (migrate v1 → v2)"
echo "  │   ├── init-project.md"
echo "  │   ├── end-session.md"
echo "  │   ├── investigate.md"
echo "  │   ├── sync-arch.md"
echo "  │   └── add-layer.md"
echo "  └── templates/"
echo "      ├── ARCHITECTURE.md"
echo "      ├── context-area.md"
echo "      ├── ERRORS.md"
echo "      └── .tldrignore"
echo ""
if [ -d "$BACKUP_DIR" ]; then
  echo -e "${BLUE}🔙 Previous backup: $BACKUP_DIR${NC}"
  echo -e "${BLUE}    Rollback: cp -R $BACKUP_DIR/. ~/.claude/${NC}"
  echo ""
fi
echo "Next steps:"
echo "  1. Restart Claude Code"
echo "  2. For NEW project:           /init-project"
echo "  3. For EXISTING v1 project:   /upgrade-arch"
echo "  4. To set context level:      /ctx [level]"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"