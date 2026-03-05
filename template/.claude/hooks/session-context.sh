#!/usr/bin/env bash
# SessionStart hook: Loads branch context at the start of each session
# Detects current branch, extracts ticket number, loads description.md + progress.md,
# reports uncommitted changes and commits ahead of base branch.
# Reads base branch from .claude/current-sprint.md or falls back to main.

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$PROJECT_DIR"

# --- Read base branch from current-sprint.md ---
SPRINT_FILE=".claude/current-sprint.md"
BASE_BRANCH="main"
if [[ -f "$SPRINT_FILE" ]]; then
  # Extract "## Base Branch: <branch>" line
  SPRINT_BRANCH=$(grep -oP '(?<=^## Base Branch: ).*' "$SPRINT_FILE" | tr -d '[:space:]' || true)
  if [[ -n "$SPRINT_BRANCH" ]]; then
    BASE_BRANCH="$SPRINT_BRANCH"
  fi
fi

# --- Get current branch ---
BRANCH=$(git branch --show-current 2>/dev/null || echo "detached")

if [[ "$BRANCH" == "$BASE_BRANCH" || "$BRANCH" == "main" || "$BRANCH" == "master" || "$BRANCH" == "detached" ]]; then
  echo "Branch: $BRANCH (no ticket context)"
  echo "Base branch: $BASE_BRANCH"
  UNCOMMITTED=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  if [[ "$UNCOMMITTED" -gt 0 ]]; then
    echo "Uncommitted changes: $UNCOMMITTED files"
  fi
  exit 0
fi

# --- Extract ticket number ---
# Customize the regex to match your project's ticket pattern (e.g., PROJ-1234, ISSUE-567)
TICKET=$(echo "$BRANCH" | grep -oE '[A-Z]+-[0-9]+' | head -1)

echo "Branch: $BRANCH"
echo "Base branch: $BASE_BRANCH"
if [[ -n "$TICKET" ]]; then
  echo "Ticket: $TICKET"
fi

# --- Load ticket description.md if it exists ---
if [[ -n "$TICKET" ]]; then
  DESC_FILE=".claude/tickets/${TICKET}/description.md"
  if [[ -f "$DESC_FILE" ]]; then
    echo ""
    echo "=== Ticket Description ==="
    cat "$DESC_FILE"
    echo "=== End Description ==="
  fi
fi

# --- Load ticket progress.md if it exists ---
if [[ -n "$TICKET" ]]; then
  PROGRESS_FILE=".claude/tickets/${TICKET}/progress.md"
  if [[ -f "$PROGRESS_FILE" ]]; then
    echo ""
    echo "=== Ticket Progress ==="
    head -40 "$PROGRESS_FILE"
    echo "=== End Progress (first 40 lines) ==="
  fi
fi

# --- Uncommitted changes count ---
UNCOMMITTED=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
if [[ "$UNCOMMITTED" -gt 0 ]]; then
  echo "Uncommitted changes: $UNCOMMITTED files"
fi

# --- Commits ahead of base branch ---
if git rev-parse --verify "origin/${BASE_BRANCH}" &>/dev/null; then
  AHEAD=$(git rev-list --count "origin/${BASE_BRANCH}..HEAD" 2>/dev/null || echo "?")
elif git rev-parse --verify "${BASE_BRANCH}" &>/dev/null; then
  AHEAD=$(git rev-list --count "${BASE_BRANCH}..HEAD" 2>/dev/null || echo "?")
else
  AHEAD="?"
fi

if [[ "$AHEAD" != "?" && "$AHEAD" -gt 0 ]]; then
  echo "Commits ahead of $BASE_BRANCH: $AHEAD"
  git log --oneline "origin/${BASE_BRANCH}..HEAD" 2>/dev/null || git log --oneline "${BASE_BRANCH}..HEAD" 2>/dev/null || true
fi

exit 0
