#!/bin/bash
# macOS native notification for Claude Code
# Click notification → switches to the correct Warp tab via Window menu

MSG="${1:-Claude Code notification}"
SOUND="${2:-Glass}"
PROJECT="$(basename "$PWD")"

# Build the AppleScript that finds and clicks the right tab in Warp's Window menu
SWITCH_SCRIPT="tell application \"Warp\" to activate
delay 0.3
tell application \"System Events\" to tell process \"Warp\"
  set menuItems to name of every menu item of menu \"Window\" of menu bar 1
  repeat with itemName in menuItems
    if itemName contains \"$PROJECT\" then
      click menu item itemName of menu \"Window\" of menu bar 1
      exit repeat
    end if
  end repeat
end tell"

terminal-notifier \
  -message "$MSG" \
  -title "Claude Code" \
  -subtitle "$PROJECT" \
  -sound "$SOUND" \
  -execute "osascript -e '$SWITCH_SCRIPT'"
