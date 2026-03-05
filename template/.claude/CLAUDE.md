# CLAUDE.md - Project Context for Claude Code

<!-- This file provides context to Claude Code about your project.
     Fill in the sections below with your project's specifics.
     Delete sections that don't apply. Keep it concise. -->

## Project Overview

- **Name**: {project name}
- **Description**: {one-line description}
- **Tech Stack**: {language, framework, database, etc.}
- **Architecture**: {monolith, microservices, monorepo, etc.}

## Build & Run Commands

```bash
# Build
{your build command}

# Run
{your run command}

# Test
{your test command}

# Lint/Format
{your lint command}
```

## Project Structure

```
{brief directory layout}
```

## Key Paths

| Path | What It Is |
|------|-----------|
| `src/` | Source code |
| `tests/` | Test files |
| `docs/` | Documentation |

## Git Conventions

- **Main branch**: `main` (or `develop`, etc.)
- **Branch format**: `feature/{TICKET}-{description}`
- **Commit format**: `[{TICKET}] description`
- **PR process**: {describe your review/merge process}

## Coding Standards

<!-- List your project's coding conventions. Examples: -->

- {formatting style or tool, e.g., "Prettier with default config"}
- {naming conventions, e.g., "camelCase for functions, PascalCase for components"}
- {patterns to follow, e.g., "fail-fast returns, no deep nesting"}
- {things to avoid, e.g., "no var keyword, explicit types only"}

## Testing Strategy

- **Unit tests**: {framework and location}
- **Integration tests**: {framework and location}
- **E2E tests**: {framework and location}
- **Coverage requirement**: {minimum coverage, if any}

## Team

| Name | Role | Notes |
|------|------|-------|
| {name} | {role} | {timezone or other relevant info} |

## Important Notes

<!-- Things Claude should always keep in mind for this project -->

- {critical constraint, e.g., "this is a legacy project - keep changes minimal"}
- {key integration, e.g., "all API changes must update the OpenAPI spec"}
- {workflow note, e.g., "always run tests before suggesting commits"}
