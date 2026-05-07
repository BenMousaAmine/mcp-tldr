#!/bin/bash
# Hook: PreCompact v2
# Suggests memory save before /compact, but does NOT force a heavy block.
# Philosophy: /compact is fast, we don't want to add overhead.

INPUT=$(cat)

CWD=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('cwd',''))" 2>/dev/null)
CLAUDE_DIR="$CWD/.claude"

if [ ! -d "$CLAUDE_DIR" ]; then
  exit 0
fi

# Check modified files
MODIFIED_LOG="$CLAUDE_DIR/.modified-files"
if [ ! -f "$MODIFIED_LOG" ]; then
  exit 0
fi

MODIFIED_COUNT=$(wc -l < "$MODIFIED_LOG" | tr -d ' ')

# Only IF 5+ files modified, suggest save
# Note: we do NOT block, only suggest. /compact must stay fast.
if [ "$MODIFIED_COUNT" -ge 5 ]; then
  cat <<EOF
{
  "additionalContext": "💡 You modified $MODIFIED_COUNT files in this session. Before /compact consider /end-session to save project memory. If you proceed with /compact, session decisions might be lost in the summary."
}
EOF
fi

exit 0
