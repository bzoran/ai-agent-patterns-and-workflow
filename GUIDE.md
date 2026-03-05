# The Full Guide

This is the deep dive. If you just want to grab a hook or skill and go, see the [README](README.md). This guide explains the philosophy, how each piece works, and how to build your own.

---

## Table of Contents

- [Workflow Philosophy](#workflow-philosophy)
- [Plan Mode](#plan-mode)
- [Chrome Extension (Browser Integration)](#chrome-extension-browser-integration)
- [Skills (Repeatable Workflows)](#skills-repeatable-workflows)
- [Hooks (Defensive Guardrails)](#hooks-defensive-guardrails)
- [Subagents (Autonomous Workers)](#subagents-autonomous-workers)
- [MCP Servers](#mcp-servers)
- [Permissions & Settings](#permissions--settings)
- [CLAUDE.md — Project Context](#claudemd--project-context)
- [Multi-Agent Development](#multi-agent-development)
- [Agent Teams (Coordinated Specialists)](#agent-teams-coordinated-specialists)
- [Adapting for Other Roles](#adapting-for-other-roles)

---

## Workflow Philosophy

The core loop for every task:

```
Input (ticket/task + your ideas + constraints)
  -> Agent writes a formatted plan
    -> You review every line
      -> You approve
        -> Agent implements
          -> You review all changes
```

This is not about letting AI run unsupervised. It's about using AI as a force multiplier while you stay in control of every decision.

### Per-Task Tracking

Every ticket gets two files:

| File | Purpose | When Created |
|------|---------|-------------|
| `description.md` | Task definition — what needs to change and why | At start (from ticket system or manually) |
| `progress.md` | Action items checklist, plan, status, file changes, findings | During planning phase |

Both live in `.claude/tickets/{TICKET}/` and are git-ignored. They're your local working memory — refine them as understanding evolves, and review all changes before approving anything.

> See [`template/.claude/tickets/EXAMPLE-001/`](template/.claude/tickets/EXAMPLE-001/) for a complete example.

---

## Plan Mode

**Plan mode is the single most important feature for productive AI-assisted development.**

When you enter plan mode (`/plan` or Shift+Tab), Claude switches to read-only — it can read files, search code, and think, but it **cannot modify any files**. This gives you a full preview of what the agent wants to do before a single line of code changes.

### Why Plan Mode Matters

Without plan mode, you're in a cycle of:
1. Ask for a change
2. Agent makes changes
3. You review changes
4. Undo what you don't like
5. Repeat

With plan mode:
1. Give task + context + constraints
2. Agent writes a detailed plan (read-only)
3. You review every step
4. Adjust the plan until it's right
5. Exit plan mode -> agent implements exactly what was agreed

The difference is dramatic. Plan mode prevents runaway changes, scope creep, and the frustrating cycle of undoing AI-generated code.

### Workflow in Practice

```
You: [enter plan mode]
You: "Here's the ticket: PROJ-123. We need to add rate limiting to the API.
      I want to use a sliding window algorithm with Redis.
      Constraints: no new dependencies besides ioredis, must work with our
      existing middleware pattern."

Claude: [reads codebase, analyzes existing middleware]
Claude: "Here's my plan:

1. Create src/middleware/rate-limiter.ts
   - Sliding window counter using Redis MULTI/EXEC
   - Configurable window size and max requests
   - Key format: rate:{ip}:{endpoint}:{window}

2. Modify src/middleware/index.ts
   - Add rateLimiter to the middleware chain after auth
   - Apply different limits per route group

3. Add src/config/rate-limits.ts
   - Default: 100 req/min for authenticated, 20 for anonymous
   - Per-endpoint overrides via config object

4. Tests in tests/middleware/rate-limiter.test.ts
   - Mock Redis client
   - Test window sliding behavior
   - Test concurrent requests"

You: "Looks good, but use the existing Redis connection from src/lib/redis.ts
      instead of creating a new one. And add a bypass for health check endpoints."

Claude: [updates plan with your feedback]

You: [exit plan mode]
You: "Implement the plan"
```

### Tips

- **Be specific about constraints** — plan mode is where you shape the solution before any code is written
- **Reference specific files** — "look at how we did it in `src/middleware/auth.ts`" gives the agent a pattern to follow
- **Ask for alternatives** — "what are the trade-offs between approach A and B?"
- **Iterate the plan** — it's cheap to change a plan, expensive to rewrite code

---

## Chrome Extension (Browser Integration)

The `claude-in-chrome` MCP server lets Claude read and interact with your browser — anything you're authenticated to, Claude can access. No API tokens needed.

Install [Claude in Chrome](https://chromewebstore.google.com/detail/claude-in-chrome/oaajmhmeogpcpelnbminpfnmpbiafbig) from the Chrome Web Store.

### Key Tools

| Tool | What It Does |
|------|-------------|
| `tabs_context_mcp` | List all open browser tabs |
| `get_page_text` | Extract text content from a page |
| `read_page` | Get the page DOM with visual context |
| `navigate` | Go to a URL in an existing tab |
| `tabs_create_mcp` | Open a new browser tab |
| `javascript_tool` | Execute JavaScript on the page |
| `find` | Search for elements on the page |
| `form_input` | Fill in form fields |
| `computer` | Click, scroll, and interact with elements |

### Common Workflows

**Read a ticket from Jira/Linear/GitHub:**
```
You: "/start-ticket PROJ-456"
Claude: [finds your Jira tab, navigates to PROJ-456, extracts content]
Claude: [creates .claude/tickets/PROJ-456/description.md]
```

**Review a PR from the browser:**
```
You: "Review the PR at https://github.com/org/repo/pull/42"
Claude: [reads description, file changes, comments, CI status]
```

**Read documentation:**
```
You: "Read our API docs at https://docs.internal.com/api/v2
      and check if our implementation matches"
```

**Check CI pipeline:**
```
You: "Check if CI passed for my branch"
Claude: [reads your Jenkins/GitHub Actions/GitLab CI dashboard]
```

### The Key Insight

**If it's in your browser and you're authenticated, Claude can read it.** This eliminates the biggest friction point: getting context from external systems into the conversation. No API tokens, no integrations to configure.

---

## Skills (Repeatable Workflows)

Skills are markdown files that define multi-step workflows. Invoke with `/skill-name`.

### When to Create a Skill

If you do something more than twice, make it a skill.

### Anatomy of a Skill

Skills live in `.claude/skills/{skill-name}/SKILL.md`:

```markdown
---
name: skill-name
description: One-line description shown in the skill list.
---

# Skill Title

Brief description.

## Instructions

### 1. First Step
- What to do
- Tools to use

### 2. Second Step
- Details

## Important
- Constraints and guardrails
```

### Key Principle: Never Auto-Execute Destructive Actions

A well-designed skill **prepares** actions but doesn't execute them:

- `/start-ticket` creates a plan but doesn't start coding
- `/finish-ticket` generates commit commands but doesn't run them
- `/code-review` produces a report but doesn't modify code

### Creating Your Own

Think about your daily workflow. What repetitive sequences could be automated?

```markdown
---
name: deploy
description: Prepare deployment to staging/production with pre-flight checks.
---

# Deploy

## Instructions

### 1. Pre-flight Checks
- Run test suite
- Check for uncommitted changes
- Verify branch is up to date with main

### 2. Build
- Run production build
- Verify build artifacts

### 3. Generate Deploy Commands
- Print the deployment commands (do NOT execute)
- Include rollback instructions

## Important
- NEVER execute deployment commands - only print them
- NEVER push to production branches
```

---

## Hooks (Defensive Guardrails)

Hooks are shell scripts that fire on specific events. They're your safety net.

### How Hooks Work

1. An event fires (e.g., Claude is about to run a bash command)
2. The hook receives JSON on stdin
3. The script decides: exit `0` (allow) or exit `2` (block with message to stderr)

### Hook Events

| Event | When It Fires | Use Cases |
|-------|--------------|-----------|
| `SessionStart` | New session begins | Load context, check environment |
| `PreToolUse` | Before a tool executes | Validate commands, block dangerous ops |
| `PostToolUse` | After a tool executes | Warn about problematic edits |

### JSON Format

PreToolUse for Bash:
```json
{
  "tool_name": "Bash",
  "tool_input": {
    "command": "git commit -m \"[PROJ-123] add feature\""
  }
}
```

For Edit/Write:
```json
{
  "tool_name": "Write",
  "tool_input": {
    "file_path": "/path/to/file.ts",
    "content": "file content here..."
  }
}
```

### Minimal Hook Template

```bash
#!/usr/bin/env bash
set -euo pipefail

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Your validation logic here
if should_block "$COMMAND"; then
  echo "BLOCKED: reason" >&2
  exit 2
fi

exit 0
```

### Configuring Hooks

Hooks are configured in `.claude/settings.local.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/session-context.sh"
          }
        ]
      }
    ],
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/validate-commit.sh"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/guard-generated-files.sh"
          }
        ]
      }
    ]
  }
}
```

The `matcher` field is a regex that matches tool names. Use `|` to match multiple tools.

---

## Subagents (Autonomous Workers)

Subagents are separate Claude instances that handle independent tasks in parallel.

### When to Use

- **Independent** — doesn't need your input at intermediate steps
- **Focused** — clear, bounded scope
- **Parallelizable** — multiple tasks can run at once

### Anatomy of a Subagent

Agents live in `.claude/agents/{agent-name}.md`:

```markdown
---
name: agent-name
description: When and how this agent should be used.
model: sonnet
---

You are a specialized agent for {purpose}.

## What You Do
{detailed instructions}

## Output Format
{expected output structure}

## Guidelines
{behavioral rules}
```

The `model` field controls which model the agent uses. Use `sonnet` for fast, focused tasks. Use `opus` for complex analysis.

### The Pattern

```
You: "Review the changes I just made, and in parallel,
      check if there are similar patterns elsewhere
      in the codebase we should update for consistency"

Claude: [launches code-reviewer agent for the review]
Claude: [launches exploration agent for the pattern search]
Claude: [continues the conversation with you while agents work]
```

---

## MCP Servers

MCP (Model Context Protocol) servers extend Claude Code with custom tools.

### Chrome Extension

Already covered [above](#chrome-extension-browser-integration). Install from Chrome Web Store.

### Custom MCP Servers

You can create MCP servers for any external system:
- **Kubernetes**: Query cluster state, read logs
- **Database**: Run read-only queries against dev/staging
- **Monitoring**: Read Grafana dashboards, Datadog alerts
- **Internal APIs**: Wrap internal tools as MCP endpoints

### Configuration

In `.claude/settings.local.json`:

```json
{
  "mcpServers": {
    "my-server": {
      "command": "node",
      "args": ["/path/to/server.js"],
      "env": {
        "API_KEY": "${MY_API_KEY}"
      }
    }
  }
}
```

---

## Permissions & Settings

### Layering: Global vs Project

| Level | File | Scope |
|-------|------|-------|
| Global | `~/.claude/settings.json` | All projects |
| Project (shared) | `.claude/settings.json` | This project, all team members |
| Project (local) | `.claude/settings.local.json` | This project, just you |

Settings merge from global -> project shared -> project local.

### Bash Allowlists

Pre-approve safe commands:

```json
{
  "permissions": {
    "allow": [
      "Bash(git status*)",
      "Bash(git diff*)",
      "Bash(git log*)",
      "Bash(npm test*)",
      "Bash(npm run lint*)"
    ]
  }
}
```

### Progressive Trust

Start restrictive, open up as you get comfortable:

1. **Week 1**: Read-only (`git status`, `ls`, `cat`)
2. **Week 2**: Build/test (`npm test`, `mvn verify`)
3. **Week 3**: Git operations (`git commit`, `git checkout`)
4. **Ongoing**: Project-specific tools as needed

Never auto-allow destructive operations (`rm -rf`, `git push --force`, `DROP TABLE`).

---

## CLAUDE.md — Project Context

The most important file in `.claude/`. Tells Claude about your project.

### What to Include

- Build/run/test commands
- Project structure and key directories
- Coding standards
- Git conventions
- Critical constraints

### What NOT to Include

- Secrets or credentials
- Full documentation dumps (link instead)
- Things that change daily (use `current-sprint.md`)

### Layering for Monorepos

```
project/
  CLAUDE.md              <- project-wide context
  frontend/
    CLAUDE.md            <- frontend-specific
  backend/
    CLAUDE.md            <- backend-specific
```

Claude reads all CLAUDE.md files in the hierarchy.

---

## Multi-Agent Development

The most productive workflows use multiple agents with different roles.

### Why It Works

A single agent develops tunnel vision — it made the design choices, so it's biased toward defending them. A second agent with fresh context spots what the first one missed: unhandled edge cases, overcomplicated abstractions, naming inconsistencies.

### The Pattern: Develop + Review

1. **Agent 1** (main conversation): Implements the feature
2. **Agent 2** (subagent): Reviews the implementation

```
Agent 1: [implements validation in src/routes/signup.ts]
Agent 1: [launches code-reviewer subagent]

Agent 2: "Found 2 issues:
  [92] signup.ts:34 - Email regex allows 'user@.com'
  [87] signup.ts:51 - Password length check uses < instead of <="

Agent 1: "Good catches. Fixing both."
```

Other pairings:
- **Develop + Test**: One writes the feature, another writes the tests
- **Develop + Simplify**: One implements, the simplifier checks for complexity
- **Research + Implement**: An exploration agent investigates while the main agent plans

### Cross-Model Reviews

Different models have different blind spots. After implementing with Claude, you can review with a different model (via tools like Open Code or Amp Code). The second model evaluates the code with no sunk cost in the design decisions. This catches real issues that a single-model workflow misses.

### Practical Tips

- Two agents (develop + review) covers 80% of the value. Don't over-orchestrate.
- Let the review agent be harsh. Focus on bugs and security, not style.
- Use subagents for anything that doesn't need your input at intermediate steps.

---

## Agent Teams (Coordinated Specialists)

This takes multi-agent development further: instead of just develop+review, you create a team of specialized agents that work on different parts of a feature simultaneously, coordinated by your main Claude session.

### The Concept

For a feature that touches multiple layers (API, database, frontend, tests), you can split the work across specialized agents:

```
You (coordinator)
  |
  |-- Backend Agent:   API endpoints, service layer, database migration
  |-- Frontend Agent:  UI components, state management, API integration
  |-- Test Agent:      Unit tests, integration tests, test fixtures
  |-- QA Agent:        Test plan, edge case analysis, acceptance criteria check
```

Each agent gets specific instructions, works independently, and returns results. You review and merge everything.

### How It Works in Practice

You can't literally run 4 Claude instances at once from the CLI — but you can use subagents and worktrees to achieve the same effect:

**Option 1: Sequential subagents with focused context**

```
You: "For PROJ-789, I need:
      1. A backend subagent to implement the REST endpoint and service layer
      2. A frontend subagent to build the React component
      3. A test subagent to write tests for both

      Run them in sequence. Each one gets the output of the previous."

Claude: [launches backend agent -> implements API]
Claude: [launches frontend agent -> builds UI using the API contract]
Claude: [launches test agent -> writes tests for both layers]
```

**Option 2: Parallel worktrees**

Claude Code supports worktrees — separate working directories on different branches. You can open multiple terminal sessions:

```
Terminal 1 (main): claude
  "Work on the backend for PROJ-789: API endpoint + service layer"

Terminal 2 (worktree): claude
  "Work on the frontend for PROJ-789: React component + state"

Terminal 3 (worktree): claude
  "Write tests for PROJ-789: cover both backend and frontend"
```

Each agent works in isolation. You merge the branches when they're done.

**Option 3: Agent definition files for specialized roles**

Create agent files for each specialist:

```markdown
# .claude/agents/backend-specialist.md
---
name: backend-specialist
description: Implements backend changes — API endpoints, services, database migrations, DTOs.
model: sonnet
---

You are a backend specialist. You only work on server-side code.

## Your scope
- REST controllers, service classes, repository interfaces
- Database migrations (Flyway/Liquibase)
- DTOs and mappers
- Backend configuration

## Out of scope
- Frontend code (another agent handles this)
- Test code (another agent handles this)
- Infrastructure/deployment
```

### When Agent Teams Make Sense

- **Large features** that touch 3+ layers or modules
- **Time-boxed work** where parallelism saves meaningful time
- **Complex refactors** where each module can be updated independently
- **Full-stack features** with clear boundaries between frontend and backend

### When They Don't

- **Small features** — the coordination overhead exceeds the benefit
- **Tightly coupled changes** — if every file depends on every other file, agents can't work in parallel
- **Exploratory work** — you don't know the shape of the solution yet

### The Key Rule

Each agent needs a clear, bounded scope and minimal dependencies on other agents' output. If agent B needs to wait for agent A to finish before it can start, you don't have a team — you have a pipeline. That's fine too, but don't force the team pattern where it doesn't fit.

See the [detailed example](examples/agent-teams.md) for a full walkthrough.

---

## Adapting for Other Roles

### QA Engineers

- `/start-ticket` to understand what changed and where
- Chrome extension to read test plans from Confluence/TestRail
- Create a `/test-plan` skill for your workflow
- `guard-sensitive-data.sh` prevents test data from leaking secrets

### Project Managers

- Chrome extension to read Jira boards and generate status reports
- Create `/status-report` and `/meeting-notes` skills
- Plan mode to draft PRDs and get AI feedback before sharing

### DevOps Engineers

- Hooks that prevent dangerous operations (`kubectl delete`, `terraform destroy`)
- MCP servers for Kubernetes, cloud providers, monitoring
- Skills for deploy, rollback, scale operations

### Everyone

`guard-sensitive-data.sh` is universally useful. It prevents accidentally exposing API keys, passwords, PII, and private keys — regardless of your role.
