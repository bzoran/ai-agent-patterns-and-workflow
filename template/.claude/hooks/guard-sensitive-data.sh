#!/usr/bin/env bash
# PreToolUse hook: Blocks commands and file writes that contain sensitive data
# Scans for API keys, passwords, PII, and private keys.
# Fires on Bash, Edit, and Write tool calls.
# Exit 0 = allow, Exit 2 = block
#
# This hook protects against accidentally leaking secrets through
# commands (curl with API keys) or writing secrets into files.

set -euo pipefail

INPUT=$(cat)

# Extract content to scan — check both command and file content
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)
CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // empty' 2>/dev/null)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

# Combine all text to scan
SCAN_TEXT="${COMMAND}${CONTENT}"

if [[ -z "$SCAN_TEXT" ]]; then
  exit 0
fi

# --- API Keys and Tokens ---

# OpenAI API keys
if echo "$SCAN_TEXT" | grep -qE 'sk-[a-zA-Z0-9]{20,}'; then
  echo "BLOCKED: Detected what appears to be an OpenAI API key (sk-...). Do not include API keys in commands or files." >&2
  exit 2
fi

# AWS Access Keys
if echo "$SCAN_TEXT" | grep -qE 'AKIA[0-9A-Z]{16}'; then
  echo "BLOCKED: Detected what appears to be an AWS Access Key (AKIA...). Do not include AWS credentials in commands or files." >&2
  exit 2
fi

# GitHub Personal Access Tokens
if echo "$SCAN_TEXT" | grep -qE 'ghp_[a-zA-Z0-9]{36}'; then
  echo "BLOCKED: Detected what appears to be a GitHub Personal Access Token (ghp_...). Do not include tokens in commands or files." >&2
  exit 2
fi

# GitHub OAuth tokens
if echo "$SCAN_TEXT" | grep -qE 'gho_[a-zA-Z0-9]{36}'; then
  echo "BLOCKED: Detected what appears to be a GitHub OAuth token (gho_...). Do not include tokens in commands or files." >&2
  exit 2
fi

# Generic Bearer/Authorization tokens in commands
if echo "$SCAN_TEXT" | grep -qiE '(Authorization:\s*Bearer\s+[a-zA-Z0-9_\-\.]{20,}|Authorization:\s*token\s+[a-zA-Z0-9_\-\.]{20,})'; then
  echo "BLOCKED: Detected an Authorization header with a token. Use environment variables instead of hardcoding tokens." >&2
  exit 2
fi

# --- Private Keys ---
if echo "$SCAN_TEXT" | grep -qE -- '-----BEGIN (RSA |EC |DSA |OPENSSH )?PRIVATE KEY-----'; then
  echo "BLOCKED: Detected a private key. Never include private keys in commands or files tracked by version control." >&2
  exit 2
fi

# --- PII Patterns ---

# Social Security Numbers (US format)
if echo "$SCAN_TEXT" | grep -qE '\b[0-9]{3}-[0-9]{2}-[0-9]{4}\b'; then
  # Exclude common false positives like dates and version numbers
  if ! echo "$SCAN_TEXT" | grep -qE '(version|date|v[0-9]).*[0-9]{3}-[0-9]{2}-[0-9]{4}'; then
    echo "BLOCKED: Detected what appears to be a Social Security Number (XXX-XX-XXXX). Do not include PII in commands or files." >&2
    exit 2
  fi
fi

# Credit card numbers (basic Luhn-eligible patterns: 13-19 digits, with or without separators)
if echo "$SCAN_TEXT" | grep -qE '\b[0-9]{4}[\s\-]?[0-9]{4}[\s\-]?[0-9]{4}[\s\-]?[0-9]{1,7}\b'; then
  # Only flag if it looks like a real card number (starts with 3, 4, 5, or 6)
  if echo "$SCAN_TEXT" | grep -qE '\b[3-6][0-9]{3}[\s\-]?[0-9]{4}[\s\-]?[0-9]{4}[\s\-]?[0-9]{1,7}\b'; then
    echo "BLOCKED: Detected what appears to be a credit card number. Do not include payment card data in commands or files." >&2
    exit 2
  fi
fi

# --- Password patterns ---

# Explicit password assignments
if echo "$SCAN_TEXT" | grep -qiP '(password|passwd|pwd)\s*[:=]\s*["\x27]?[^\s"\x27]{8,}'; then
  # Allow common test/placeholder passwords
  if ! echo "$SCAN_TEXT" | grep -qiP '(password|passwd|pwd)\s*[:=]\s*["\x27]?(changeme|password|test|example|placeholder|TODO|xxx)'; then
    echo "BLOCKED: Detected what appears to be a hardcoded password. Use environment variables or a secrets manager instead." >&2
    exit 2
  fi
fi

exit 0
