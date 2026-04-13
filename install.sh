#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Installing claude-guard..."

# Copy hook
mkdir -p "$CLAUDE_DIR/hooks"
cp "$SCRIPT_DIR/hooks/review-checkpoint.sh" "$CLAUDE_DIR/hooks/review-checkpoint.sh"
chmod +x "$CLAUDE_DIR/hooks/review-checkpoint.sh"

# Copy command
mkdir -p "$CLAUDE_DIR/commands"
cp "$SCRIPT_DIR/commands/guard.md" "$CLAUDE_DIR/commands/guard.md"

# Add hook to settings.json
SETTINGS="$CLAUDE_DIR/settings.json"

if [ ! -f "$SETTINGS" ]; then
    echo '{}' > "$SETTINGS"
fi

# Check if hook already exists
if jq -e '.hooks.PostToolUse[]? | select(.hooks[]?.command | contains("review-checkpoint"))' "$SETTINGS" > /dev/null 2>&1; then
    echo "Hook already configured in settings.json, skipping."
else
    # Add the hook using jq
    jq '.hooks.PostToolUse = (.hooks.PostToolUse // []) + [{
        "matcher": "Write|Edit",
        "hooks": [{
            "type": "command",
            "command": "bash ~/.claude/hooks/review-checkpoint.sh",
            "timeout": 10,
            "statusMessage": "Checking line changes..."
        }]
    }]' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
    echo "Hook added to settings.json."
fi

echo ""
echo "claude-guard installed!"
echo ""
echo "Usage:"
echo "  /guard        - show current threshold"
echo "  /guard 20     - set threshold to 20 lines"
echo "  /guard off    - disable guard"
echo "  /guard on     - re-enable (default: 50 lines)"
echo ""
echo "Restart Claude Code to activate."
