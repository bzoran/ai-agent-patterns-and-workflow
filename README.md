# AI Agent Patterns and Workflow

Practical patterns for AI-assisted development with [Claude Code](https://docs.anthropic.com/en/docs/claude-code), extracted from daily use on a Java backend project.

**What this is:** A cookbook of skills, hooks, agents, and workflows that you can pick individually and drop into any project. Plus a `.claude/` template you can scaffold in one command.

**What this is NOT:** A framework. No install scripts, no dependencies. Just markdown files, shell scripts, and patterns that work.

---

## Impact: What This Actually Changed

These numbers are from real daily use on a Java backend project with Jira, GitLab, and Confluence:

| Before | After | What changed |
|--------|-------|-------------|
| ~15 min to set up a ticket (read Jira, create branch, explore code, write notes) | ~2 min | `session-context` hook + `/start-ticket` skill |
| Secrets accidentally committed: it happened | 0 incidents since adopting the hook | `guard-sensitive-data` hook blocks API keys, passwords, PII before they reach git |
| Code review misses: edge cases, null checks, resource leaks | Caught 2-3 additional issues per MR on average | `code-reviewer` agent runs automatically after implementation |
| Context switching between Jira/Confluence/IDE | Eliminated | Chrome extension reads browser tabs directly — no copy-paste |
| "Let me write the commit message" — 5 min of formatting | 30 seconds | `/finish-ticket` generates commit commands with correct format |
| Onboarding a new team member to the workflow | Hours of explanation | Bootstrap command sets everything up in one conversation |

---

## What's Inside

Grab what you need. Each piece works independently.

### Hooks (automatic guardrails)

| Hook | What it does | Grab it |
|------|-------------|---------|
| **guard-sensitive-data** | Blocks API keys, passwords, PII, private keys before they hit commands or files | [hook](template/.claude/hooks/guard-sensitive-data.sh) |
| **session-context** | On session start: loads branch, ticket, progress, uncommitted changes | [hook](template/.claude/hooks/session-context.sh) |
| **validate-commit** | Enforces `[PROJ-123] description` commit message format | [hook](template/.claude/hooks/validate-commit.sh) |
| **guard-generated-files** | Warns when AI edits build output, node_modules, lock files, generated code | [hook](template/.claude/hooks/guard-generated-files.sh) |

### Skills (repeatable workflows, invoked with `/skill-name`)

| Skill | What it does | Grab it |
|-------|-------------|---------|
| **/start-ticket** | Reads ticket from browser or local files, creates branch, explores code, writes implementation plan. Stops before coding. | [skill](template/.claude/skills/start-ticket/SKILL.md) |
| **/finish-ticket** | Reviews changes, generates commit commands (never executes them), drafts QA notes | [skill](template/.claude/skills/finish-ticket/SKILL.md) |
| **/code-review** | Diffs against base branch, scores issues by confidence (75+ only), structured report | [skill](template/.claude/skills/code-review/SKILL.md) |
| **/humanizer** | Removes AI writing patterns from text — commit messages, docs, PR descriptions | [skill](template/.claude/skills/humanizer/SKILL.md) |

### Agents (autonomous workers)

| Agent | What it does | Grab it |
|-------|-------------|---------|
| **code-reviewer** | Reviews code changes for bugs, security, and standards. Runs as a subagent. | [agent](template/.claude/agents/code-reviewer.md) |
| **code-simplifier** | Finds unnecessary complexity and suggests simplifications | [agent](template/.claude/agents/code-simplifier.md) |

### Templates

| File | Purpose |
|------|---------|
| [CLAUDE.md](template/.claude/CLAUDE.md) | Project context template — fill in your stack, commands, standards |
| [settings.local.json](template/.claude/settings.local.json) | Permissions, hook config, MCP servers |
| [current-sprint.md](template/.claude/current-sprint.md) | Sprint context — base branch, active tickets |
| [tickets/EXAMPLE-001/](template/.claude/tickets/EXAMPLE-001/) | Example ticket with description.md and progress.md |

---

## Quick Start

### Option A: Automatic setup (recommended)

Open your project folder in Claude Code and paste:

```
Read https://github.com/bzoran/ai-agent-patterns-and-workflow and set up my project
```

Claude scans your folder, asks about your role and tools, proposes a configuration, and creates everything. Works for developers, QA, PMs, DevOps — adapts to what it finds.

See [bootstrap/BOOTSTRAP.md](bootstrap/BOOTSTRAP.md) for details.

### Option B: Grab individual pieces

1. Copy any hook to `.claude/hooks/`, make it executable (`chmod +x`)
2. Copy any skill to `.claude/skills/{name}/SKILL.md`
3. Add hook paths to `.claude/settings.local.json` (see [template](template/.claude/settings.local.json))

### Option C: Full manual setup

```bash
cp -r template/.claude/ your-project/.claude/
cd your-project
# Edit .claude/CLAUDE.md with your project details
# Customize hook scripts for your ticket format
chmod +x .claude/hooks/*.sh
```

---

## See It In Action

Real examples showing what these patterns look like in daily use:

**For developers:**
- [Session start output](examples/session-start-output.md) — what the session-context hook prints when you open a project
- [Blocked commit](examples/blocked-commit.md) — a commit that got stopped by the hooks, and why
- [Code review finding](examples/code-review-finding.md) — an actual review from the code-reviewer agent
- [Before/after workflow](examples/before-after.md) — side-by-side comparison of working with and without these patterns
- [Start ticket flow](examples/start-ticket-flow.md) — the full `/start-ticket` workflow from invocation to plan
- [Agent teams](examples/agent-teams.md) — coordinating specialized agents (frontend, backend, QA) on a single feature

**Not a developer? Claude Code works for you too:**
- [Comparing reports without code](examples/analyst-file-comparison.md) — a PM compares CSV exports and drafts a Slack summary, no setup needed
- [QA cross-referencing tests against a PR](examples/qa-cross-reference.md) — a QA engineer reads TestRail + GitHub from the browser and finds test gaps

---

## Advanced: Agent Teams

For larger features, you can run multiple specialized agents in parallel — one for backend, one for frontend, one for tests — with a coordinator agent that breaks down the work and merges results. Think of it as a small dev team where each member has a focused role.

This is the most advanced pattern in the cookbook. See the [full guide section](GUIDE.md#agent-teams-coordinated-specialists) and the [detailed example](examples/agent-teams.md).

---

## The Full Guide

Want to understand the philosophy, how each piece works in depth, how to create your own skills/hooks, or how to adapt this for non-developer roles?

**[Read the full guide (GUIDE.md)](GUIDE.md)**

Covers:
- [Workflow philosophy](GUIDE.md#workflow-philosophy) — the plan-first loop
- [Plan mode](GUIDE.md#plan-mode) — the single most important feature
- [Chrome extension](GUIDE.md#chrome-extension-browser-integration) — reading tickets, PRs, docs from the browser
- [Skills deep dive](GUIDE.md#skills-repeatable-workflows) — anatomy, principles, creating your own
- [Hooks deep dive](GUIDE.md#hooks-defensive-guardrails) — events, JSON format, writing hooks
- [Subagents](GUIDE.md#subagents-autonomous-workers) — when and how to use them
- [Multi-agent development](GUIDE.md#multi-agent-development) — develop+review, cross-model review
- [Agent teams](GUIDE.md#agent-teams-coordinated-specialists) — coordinating frontend, backend, QA specialists
- [Adapting for other roles](GUIDE.md#adapting-for-other-roles) — QA, PM, DevOps

---

## Key Principle

Every skill in this repo **prepares** actions but **never executes** destructive ones:

- `/start-ticket` creates a plan — doesn't start coding
- `/finish-ticket` generates commit commands — doesn't run them
- `/code-review` produces a report — doesn't modify code

You stay in control. The AI does the tedious work. You make the decisions.

---

## Contributing

Found a pattern that works? Open a PR. The goal is practical, tested workflows — not theoretical best practices.

## License

[MIT](LICENSE) — Zoran Bogatinoski
