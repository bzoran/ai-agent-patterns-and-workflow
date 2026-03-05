# Before/After: Daily Workflow Comparison

Side-by-side comparison of a typical ticket workflow with and without these patterns.

## Task: Implement a new API endpoint (medium complexity)

### Before: Without AI workflow patterns

| Step | What you do | Time |
|------|-----------|------|
| 1 | Open Jira, read ticket, copy key details to notes | 3 min |
| 2 | Check current branch, figure out base branch | 1 min |
| 3 | Create feature branch with correct naming | 1 min |
| 4 | Search codebase for similar patterns, related code | 10 min |
| 5 | Write implementation plan (in your head or notes) | 5 min |
| 6 | Implement the feature | 30-60 min |
| 7 | Self-review your code | 10 min |
| 8 | Write commit message with correct ticket format | 2 min |
| 9 | Write MR description with testing notes | 5 min |
| **Total setup + overhead** | | **~37 min** |

### After: With AI workflow patterns

| Step | What happens | Time |
|------|------------|------|
| 1 | Open Claude Code. Hook auto-loads branch, ticket, progress. | 0 min |
| 2 | `/start-ticket PROJ-456` — reads Jira from browser, creates branch, explores code, writes plan | 2 min |
| 3 | Review plan in plan mode, adjust constraints | 3 min |
| 4 | "Implement the plan" — agent implements | 15-30 min |
| 5 | Code-reviewer agent runs automatically, catches 2 issues | 1 min |
| 6 | Fix issues, `/finish-ticket` generates commit commands + MR description | 1 min |
| 7 | Review and execute commit commands | 1 min |
| **Total setup + overhead** | | **~8 min** |

### Net savings: ~29 minutes per ticket on overhead alone

The implementation time also drops (step 4 vs step 6) because the agent handles boilerplate while you focus on the design decisions. On a day with 2-3 tickets, that's over an hour saved.

---

## Where the time savings come from

### Context loading (before: 15 min, after: instant)

The session-context hook + `/start-ticket` replaces:
- Opening Jira and reading the ticket
- Finding related code in the codebase
- Checking branch status and recent commits
- Creating notes about what needs to change

### Code review (before: 10 min self-review, after: 1 min automated)

The agent review is more thorough than self-review:
- You wrote the code, so you're blind to your own assumptions
- The agent checks every resource lifecycle, every input path, every edge case
- It catches things like unclosed streams and injection vectors that self-review misses

### Commit prep (before: 7 min, after: 1 min)

`/finish-ticket` handles:
- Reviewing all changes against the ticket requirements
- Generating properly formatted commit messages
- Drafting MR description with testing notes
- Updating progress.md with what was done

---

## What this looks like over a month

| Metric | Before | After |
|--------|--------|-------|
| Tickets per week | ~8-10 | ~12-15 (same hours) |
| Commits blocked for bad format | n/a | ~3/week (caught by hook) |
| Secrets in commits | Occasional (caught in review) | 0 (caught by hook before commit) |
| MR description quality | Varies (sometimes minimal) | Consistent (generated from progress.md) |
| Time to start a new ticket | 15-20 min | 2-3 min |
