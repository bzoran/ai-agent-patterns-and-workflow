# Example: Session Start Output

When you open Claude Code in a project with the `session-context` hook configured, this is what you see before typing anything:

## On a feature branch with active work

```
$ claude

Branch: feature/PROJ-789-rate-limiting
Base branch: develop
Ticket: PROJ-789

=== Ticket Description ===
# PROJ-789: Add rate limiting to public API endpoints

## Description
Public API endpoints currently have no rate limiting. Add sliding window
rate limiting with Redis to prevent abuse.

## Acceptance Criteria
- Sliding window algorithm with Redis
- Different limits for authenticated vs anonymous
- Return 429 with Retry-After header
- Health check endpoints bypass rate limiting

## Comments
> "Use the existing Redis connection from ConnectionService, don't create a new one."
> - Tech Lead, Feb 28
=== End Description ===

=== Ticket Progress ===
# PROJ-789: Add rate limiting to public API endpoints

## Status: IN PROGRESS

## Implementation Plan
1. Create RateLimitFilter extending OncePerRequestFilter
2. Add RateLimitConfig with per-endpoint configuration
3. Wire into SecurityFilterChain after authentication
4. Tests with embedded Redis
=== End Progress (first 40 lines) ===

Uncommitted changes: 3 files
Commits ahead of develop: 2
a1b2c3d [PROJ-789] add RateLimitFilter with sliding window
d4e5f6g [PROJ-789] add rate limit configuration and tests
```

Claude now knows: what branch you're on, what ticket you're working on, what the plan is, and what's already done. You can immediately say "continue implementing" or "what's left to do?" without any context setup.

## On the main branch (no ticket context)

```
$ claude

Branch: main (no ticket context)
Base branch: main
```

Clean start. No ticket loaded, ready for whatever you need.

## Why this matters

Without this hook, every session starts with:
1. "I'm on branch feature/PROJ-789..."
2. "The ticket is about rate limiting..."
3. "I've already done X and Y..."
4. "Here's what's left..."

That's 2-3 minutes of context-setting. The hook does it in milliseconds.
