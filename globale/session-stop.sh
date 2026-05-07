#!/bin/bash
# Hook: Stop v2.2
# Blocks at session end with CONCISE and CONSTRAINED message if 3+ files modified.
# Fixed: properly handles empty .modified-files (no more false positives).

INPUT=$(cat)

# Avoid infinite loops
STOP_ACTIVE=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('stop_hook_active', False))" 2>/dev/null)
if [ "$STOP_ACTIVE" = "True" ]; then
  exit 0
fi

CWD=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('cwd',''))" 2>/dev/null)
CLAUDE_DIR="$CWD/.claude"

if [ ! -d "$CLAUDE_DIR" ]; then
  exit 0
fi

# Count modified files
MODIFIED_LOG="$CLAUDE_DIR/.modified-files"
if [ ! -f "$MODIFIED_LOG" ]; then
  exit 0
fi

# Robust line count: count only non-empty lines
MODIFIED_COUNT=$(grep -c '[^[:space:]]' "$MODIFIED_LOG" 2>/dev/null || echo 0)

# Below 3 modified files: no block, too noisy
if [ "$MODIFIED_COUNT" -lt 3 ]; then
  exit 0
fi

# Empty the log for next session
> "$MODIFIED_LOG"

# Block message with EXPLICIT CONSTRAINTS
cat <<'EOF'
{
  "decision": "block",
  "reason": "You modified 3+ files in this session. Update project memory following these STRICT CONSTRAINTS:\n\n1. NO new exploration: NO Read/Glob/Grep on files not already touched in session.\n2. NO subagents, NO Plan mode.\n3. Use ONLY info already in current context + .claude/.modified-files.\n4. Model: Sonnet (default), don't switch.\n5. Output target: max 800 tokens total.\n\nProcedure:\n- For each touched area update .claude/context/[area].md (Decisions made and Investigations done sections).\n- Update ERRORS.md ONLY if you found a serious anti-pattern.\n- Update ARCHITECTURE.md ONLY if you changed project structure.\n- At the end, 3-5 line summary and ask the user: 'Vuoi /clear ora o continuare in questa sessione?'."
}
EOF

exit 2
