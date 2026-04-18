#!/bin/bash
# Review checkpoint: if a single Edit/Write exceeds threshold, halt for review
# Threshold configurable via /guard command

THRESHOLD=$(cat .claude/review-threshold 2>/dev/null || echo 50)

# Guard disabled
[ "$THRESHOLD" = "off" ] && exit 0

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name')

if [ "$TOOL_NAME" = "Edit" ]; then
    OLD=$(echo "$INPUT" | jq -r '.tool_input.old_string // ""' | wc -l)
    NEW=$(echo "$INPUT" | jq -r '.tool_input.new_string // ""' | wc -l)
    if [ "$NEW" -gt "$OLD" ]; then LINES=$NEW; else LINES=$OLD; fi
elif [ "$TOOL_NAME" = "Write" ]; then
    ABS_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')
    NEW_CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // ""')
    if [ -f "$ABS_PATH" ]; then
        LINES=$(diff <(cat "$ABS_PATH") <(printf '%s' "$NEW_CONTENT") | grep -c '^[<>]')
    else
        LINES=$(printf '%s' "$NEW_CONTENT" | wc -l)
    fi
else
    exit 0
fi

if [ "$LINES" -ge "$THRESHOLD" ]; then
    ABS_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // "unknown"')
    FILE_PATH=$(realpath --relative-to="$PWD" "$ABS_PATH" 2>/dev/null || echo "$ABS_PATH")
    printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"REVIEW CHECKPOINT (%d lines changed in %s, threshold: %d). STOP making edits. Tell the user: 1) the file path exactly as shown here (relative path), 2) a very short summary (1-2 sentences) of what was done, then say: Please review and tell me to proceed. Do NOT continue editing until the user says to proceed."}}\n' "$LINES" "$FILE_PATH" "$THRESHOLD"
fi
