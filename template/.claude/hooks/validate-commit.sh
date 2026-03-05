#!/usr/bin/env bash
# PreToolUse hook: Validates git commit messages
# Enforces: [PROJ-XXX] description format
# Blocks: Co-Authored-By lines (customize as needed)
# Passes through: merge commits, --amend without message
# Exit 0 = allow, Exit 2 = block
#
# Customize TICKET_PATTERN to match your project's ticket format.

set -euo pipefail

# --- Configuration ---
# Regex for valid ticket prefixes (e.g., PROJ, TEAM, APP)
TICKET_PATTERN='[A-Z]+-[0-9]+'

# Read tool input from stdin
INPUT=$(cat)

# Extract the command from the Bash tool input
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Only check git commit commands
if [[ -z "$COMMAND" ]] || ! echo "$COMMAND" | grep -qE '^\s*git\s+commit'; then
  exit 0
fi

# Pass through --amend without a message
if echo "$COMMAND" | grep -qF -- '--amend' && ! echo "$COMMAND" | grep -qE -- '-m\s'; then
  exit 0
fi

# Block Co-Authored-By (optional — remove this block if you want AI attribution)
if echo "$COMMAND" | grep -qi 'Co-Authored-By'; then
  echo "BLOCKED: Commit message contains Co-Authored-By line. Project convention prohibits AI attribution in commits." >&2
  exit 2
fi

# Extract the commit message (handle -m "msg" and -m 'msg' and heredoc patterns)
if echo "$COMMAND" | grep -q 'cat <<'; then
  MSG=$(echo "$COMMAND" | sed -n "/cat <<['\"]\\{0,1\\}EOF/,/EOF/p" | grep -v 'EOF' | grep -v 'cat <<')
else
  MSG=$(echo "$COMMAND" | grep -oP '(?<=-m\s["\x27])[^"\x27]+' | head -1)
  if [[ -z "$MSG" ]]; then
    MSG=$(echo "$COMMAND" | grep -oP '(?<=-m\s)[^\s]+' | head -1)
  fi
fi

# If we couldn't extract a message, let it through (might be --amend or interactive)
if [[ -z "$MSG" ]]; then
  exit 0
fi

# Trim leading whitespace
MSG=$(echo "$MSG" | sed 's/^[[:space:]]*//')

# Pass through merge commits
if echo "$MSG" | grep -qE '^Merge '; then
  exit 0
fi

# Validate ticket prefix: [PROJ-123] description
if echo "$MSG" | grep -qE "^\[${TICKET_PATTERN}\]"; then
  exit 0
fi

# Also accept: PROJ-123: description
if echo "$MSG" | grep -qE "^${TICKET_PATTERN}:"; then
  exit 0
fi

echo "BLOCKED: Commit message must start with '[PROJ-123] description' or 'PROJ-123: description'. Got: ${MSG:0:80}" >&2
echo "Customize TICKET_PATTERN in this hook to match your project's ticket format." >&2
exit 2
