---
name: bootstrap
description: Scaffold a .claude/ directory for any project or folder. Discovers what you're working with and proposes role-specific skills, hooks, agents, and MCPs.
---

# Bootstrap Your Project with Claude Code Workflow

This file is a prompt for Claude Code. Give it to Claude along with this repository to scaffold a `.claude/` directory tailored to your role and project.

## Usage

```
Read https://github.com/bzoran/ai-agent-patterns-and-workflow and set up my project
```

Or if you've cloned the repo locally:

```
Read /path/to/ai-agent-patterns-and-workflow/ and set up my project
```

## Instructions for Claude

When a user asks you to set up their project using this template:

### 1. Read the Template

Read all files in the `template/.claude/` directory to understand the full template structure:
- `CLAUDE.md` - project context template
- `settings.local.json` - permissions and hooks configuration
- `current-sprint.md` - sprint context template
- `hooks/` - all hook scripts
- `skills/` - all skill definitions
- `agents/` - all agent definitions
- `tickets/EXAMPLE-001/` - example ticket files (description.md + progress.md)

### 2. Discover What's in the Folder

Before asking any questions, scan the current directory to understand what the user is working with:

```
- ls -la (top-level files and directories)
- Check for: package.json, Cargo.toml, go.mod, pom.xml, build.gradle, Makefile, requirements.txt, Gemfile, pyproject.toml, etc.
- Check for: .git/ directory (is this a git repo?)
- Check for: existing .claude/ directory (already set up?)
- Check for: README.md, docs/, any documentation
- Check for: src/, lib/, app/, tests/ (code project?)
- Check for: *.md, *.docx, *.xlsx, *.pdf (document-heavy folder?)
- Check for: docker-compose.yml, Dockerfile, k8s/, terraform/ (infrastructure?)
- Check for: .env, .env.example, credentials (sensitive files?)
- Check for: generated files, build artifacts, lock files
```

### 3. Ask the User About Their Role and Context

Based on what you found, ask the user (all at once, not one by one):

**Always ask:**
- **Your role**: What best describes you? (developer, QA engineer, PM/analyst, DevOps, designer, or something else?)
- **What you use this folder for**: What's the main work you do here?
- **Tools**: What external tools do you use? (Jira, Linear, GitHub Issues, Confluence, TestRail, Slack, etc.)

**Ask if you detected a code project:**
- **Tech stack**: Language, framework, database (confirm what you detected)
- **Build/test commands**: How to build, run, test, and lint
- **Git workflow**: Main branch name, branch naming convention, commit message format
- **Code platform**: GitHub, GitLab, Bitbucket?
- **Coding standards**: Any specific formatting, naming, or pattern conventions
- **Sensitive paths**: Directories that should never be edited (generated code, vendor, etc.)

**Ask if you detected a non-code folder:**
- **File types**: What kinds of files do you work with most?
- **Common tasks**: What do you repeatedly do with these files? (compare, summarize, convert, check, etc.)

### 4. Propose a Configuration Based on Role

Based on the user's answers, propose which skills, hooks, agents, and MCPs to install. Present it as a checklist they can approve or modify before you create anything.

#### Skills — propose based on role:

| Role | Proposed Skills | Why |
|------|----------------|-----|
| **Developer** | `start-ticket`, `finish-ticket`, `code-review`, `humanizer` | Full ticket lifecycle + clean writing for PRs |
| **QA Engineer** | `start-ticket`, `test-plan`, `bug-report`, `humanizer` | Understand changes, plan tests, report bugs |
| **PM / Analyst** | `status-report`, `meeting-notes`, `summarize`, `humanizer` | Reporting, note-taking, document processing |
| **DevOps** | `start-ticket`, `finish-ticket`, `deploy`, `code-review` | Infrastructure changes follow the same ticket flow |
| **Designer** | `summarize`, `humanizer` | Document and communicate design decisions |
| **Anyone** | `humanizer`, `summarize` | Universal skills that work for every role |

For non-template skills (like `test-plan`, `status-report`, `deploy`, etc.), create them from scratch based on the user's described workflow. Use the template skills as a structural reference.

#### Hooks — propose based on detection:

| Detection | Proposed Hook | Why |
|-----------|--------------|-----|
| Has `.git/` | `session-context.sh` | Load branch + ticket context on session start |
| Has `.git/` + ticket system | `validate-commit.sh` | Enforce ticket ID in commit messages |
| Has generated files / build dirs | `guard-generated-files.sh` | Warn about editing generated code |
| Always | `guard-sensitive-data.sh` | Block secrets and PII in commands/files |

#### Agents — propose based on content:

| Detection | Proposed Agent | Why |
|-----------|---------------|-----|
| Has source code | `code-reviewer` | Review changes for bugs, security, standards |
| Has source code | `code-simplifier` | Identify unnecessary complexity |
| Has documents (MD, docs/, etc.) | `document-reviewer` | Review documents for clarity and consistency |

For non-template agents (like `document-reviewer`), create them from scratch. Use the template agents as a structural reference — include a model field, clear purpose, output format, and guidelines.

#### MCPs — propose based on context:

| Detection | Proposed MCP | Why |
|-----------|-------------|-----|
| User mentions browser / Chrome | `claude-in-chrome` | Read tickets, PRs, docs from browser |
| User mentions Jira/Confluence | `claude-in-chrome` or Atlassian MCP | Access issue tracker and wiki |
| User mentions Linear | `claude-in-chrome` or Linear MCP | Access issue tracker |
| User mentions Slack | Slack MCP | Read/send messages |

Present the full proposal:

```
Based on what I found, here's what I recommend:

Your folder: {what was detected}
Your role: {what they said}

Skills (invoke with /skill-name):
  [x] start-ticket      — Plan work on a ticket
  [x] finish-ticket     — Prepare commits and QA docs
  [x] code-review       — Structured code review
  [x] humanizer         — Remove AI writing patterns
  [ ] deploy            — (optional) Pre-flight checks + deploy commands

Hooks (run automatically):
  [x] session-context   — Load branch + ticket context on session start
  [x] validate-commit   — Enforce commit message format
  [x] guard-generated   — Warn about editing build/generated files
  [x] guard-secrets     — Block secrets and PII

Agents (autonomous workers):
  [x] code-reviewer     — Reviews code changes
  [x] code-simplifier   — Finds unnecessary complexity

MCPs:
  [x] claude-in-chrome  — Read browser tabs (tickets, PRs, docs)

Want me to proceed with this setup, or adjust anything?
```

### 5. Scaffold the .claude/ Directory

Once the user approves, create everything:

1. **CLAUDE.md** — Fill in with discovered and user-provided details. For non-code folders, adapt the template: replace "Build & Run Commands" with "Common Tasks", replace "Coding Standards" with "Document Conventions", etc.

2. **settings.local.json** — Configure:
   - Bash allowlist for the user's tools
   - Hook paths for all approved hooks
   - MCP server configuration (if applicable)

3. **current-sprint.md** — Set the base branch (if git), leave sprint details as placeholders

4. **hooks/** — Copy approved hooks, customize:
   - `session-context.sh` — update base branch default
   - `validate-commit.sh` — update TICKET_PATTERN to match their ticket format
   - `guard-generated-files.sh` — add their project's generated file paths
   - `guard-sensitive-data.sh` — keep as-is (universal)

5. **skills/** — Copy template skills and create custom ones:
   - Template skills: customize ticket system references, branch conventions
   - Custom skills: create from scratch based on the user's workflow

6. **agents/** — Copy template agents and create custom ones:
   - Template agents: add project-specific standards
   - Custom agents: create from scratch with clear purpose and output format

7. **tickets/EXAMPLE-001/** — Include as a reference example

### 6. Make Hooks Executable

```bash
chmod +x .claude/hooks/*.sh
```

### 7. Configure .gitignore (if git repo)

Add these lines to `.gitignore` (if not already present):

```
# Claude Code local files (tickets, progress, sprint context)
.claude/tickets/
.claude/current-sprint.md

# Keep these in version control:
# .claude/CLAUDE.md
# .claude/settings.local.json
# .claude/hooks/
# .claude/skills/
# .claude/agents/
```

### 8. Print Summary and Next Steps

After scaffolding, print what was created and show the user how to use each feature:

```
Claude Code workflow set up! Here's what was created:

.claude/
  CLAUDE.md              - Project context (edit and commit this)
  settings.local.json    - Permissions and hooks config
  current-sprint.md      - Sprint context (update each sprint)
  hooks/
    {list created hooks with one-line descriptions}
  skills/
    {list created skills with /invocation-name}
  agents/
    {list created agents with descriptions}
  tickets/
    EXAMPLE-001/         - Example ticket (reference)

Try it now:
  /start-ticket {EXAMPLE-TICKET-ID}    — Start work on a ticket
  /code-review                          — Review your current changes
  /humanizer                            — Clean up any text

Next steps:
1. Review .claude/CLAUDE.md and refine it
2. Commit .claude/ to version control (except tickets/ and current-sprint.md)
3. Start using the skills in your daily workflow

For the full guide, see: https://github.com/bzoran/ai-agent-patterns-and-workflow
```
