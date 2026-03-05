# Example: The Full /start-ticket Flow

Here's what happens when you invoke `/start-ticket PROJ-456` from start to finish.

## Step 1: Invocation

```
You: /start-ticket PROJ-456
```

## Step 2: Ticket Fetch (via Chrome extension)

Claude checks for a local `.claude/tickets/PROJ-456/` folder first. If it doesn't exist, it reads from the browser:

```
Claude: [calls tabs_context_mcp — finds 4 open tabs]
  Tab 1: Jira - PROJ-456: Implement audit log for admin actions
  Tab 2: GitLab - MR !321 (unrelated)
  Tab 3: Confluence - Architecture Overview
  Tab 4: localhost:8080 - Application

Claude: [calls get_page_text on Tab 1 — extracts ticket content]
Claude: "Found the ticket. Creating local copy."
```

Creates `.claude/tickets/PROJ-456/description.md`:

```markdown
# PROJ-456: Implement audit log for admin actions

## Description
All admin panel actions (user create/update/delete, role changes,
configuration changes) must be logged to an audit_log table with
the acting admin, action type, target entity, and timestamp.

## Acceptance Criteria
- All admin controller endpoints produce audit log entries
- Log entries include: admin_id, action, entity_type, entity_id, timestamp, details (JSON)
- Audit log is queryable by admin, action type, and date range
- Existing admin endpoints are not broken by the change

## Comments
> "Use Spring AOP with a custom @Audited annotation so we don't
>  have to manually add logging to every controller method."
> - Architect, March 1

> "Make sure the details JSON includes both before and after state
>  for update operations."
> - Product Owner, March 2
```

## Step 3: Branch Creation

```
Claude: [reads .claude/current-sprint.md — base branch is "develop"]
Claude: [runs git fetch origin develop && git checkout develop && git pull]
Claude: [runs git checkout -b feature/PROJ-456-audit-log]
Claude: "Created branch feature/PROJ-456-audit-log from develop"
```

## Step 4: Code Exploration

```
Claude: [launches Explore subagent in parallel]
Claude: "Exploring the codebase for admin controllers, existing
         logging patterns, and the database schema..."

Explore subagent findings:
- 6 admin controllers in src/main/java/com/example/admin/
- Existing logging uses SLF4J, no structured audit logging
- Database has no audit_log table yet
- Spring AOP is already in pom.xml (used for @Transactional)
- Similar pattern exists in UserActivityService (for user-facing actions)
```

## Step 5: Implementation Plan

Creates `.claude/tickets/PROJ-456/progress.md`:

```markdown
# PROJ-456: Implement audit log for admin actions

## Status: PLANNING

## Summary
- Add audit logging for all admin panel actions using Spring AOP
- Create audit_log table with Flyway migration
- Custom @Audited annotation on admin controller methods

## Branch
`feature/PROJ-456-audit-log` (from `develop`)

## Implementation Plan
1. Create Flyway migration V45__create_audit_log_table.sql
   - Columns: id, admin_id, action, entity_type, entity_id,
     details (jsonb), created_at
   - Index on (admin_id, created_at) and (entity_type, entity_id)

2. Create AuditLog entity and AuditLogRepository
   - Standard JPA entity mapping to audit_log table
   - Repository with findBy methods for admin, action, date range

3. Create @Audited annotation
   - Parameters: action (enum), entityType
   - Applied at method level on controller endpoints

4. Create AuditAspect (Spring AOP)
   - @Around advice for @Audited methods
   - Captures: admin from SecurityContext, method params, return value
   - For updates: capture before-state via entity lookup before method execution
   - Persist AuditLog entry after successful execution

5. Annotate all admin controller methods
   - UserAdminController: 4 methods
   - RoleAdminController: 3 methods
   - ConfigAdminController: 2 methods
   - (3 more controllers, ~8 more methods)

6. Create AuditLogController for querying
   - GET /api/admin/audit-log with filters
   - Paginated response

7. Tests
   - AuditAspectTest: verify aspect fires and captures correct data
   - AuditLogControllerTest: verify query filters work
   - Integration test: full flow from admin action to audit log entry

## Findings & Research
- UserActivityService (src/main/java/.../service/UserActivityService.java)
  has a similar pattern — can reference for the aspect structure
- Spring AOP is already configured, no additional setup needed
- The "before state" capture for updates requires an entity lookup
  before the method executes — this adds one extra DB query per audited update

## Questions
- Should failed admin actions also be logged? (e.g., validation errors)
- The "before state" capture adds a DB read per update — acceptable?
- Should the audit log be in the same database or a separate one?
```

## Step 6: Stop and Present

```
Claude: "Here's the plan for PROJ-456:

  Ticket: PROJ-456 - Implement audit log for admin actions
  Branch: feature/PROJ-456-audit-log (from develop)

  Changes needed:
  - 1 Flyway migration (new table)
  - 4 new Java classes (entity, repo, annotation, aspect)
  - 1 new controller (audit log query endpoint)
  - ~17 method annotations across 6 admin controllers
  - 3 test classes

  Open questions:
  1. Log failed actions or only successful ones?
  2. Extra DB read for before-state on updates — acceptable?
  3. Same database or separate?

  Ready to discuss the plan or start implementing?"
```

## What just happened

In about 2 minutes, Claude:
- Read the ticket from your browser (no copy-paste)
- Created a local copy of the ticket description
- Set up the git branch correctly
- Explored the entire relevant codebase
- Found existing patterns to follow
- Wrote a detailed implementation plan
- Identified 3 design questions that need your input

All without writing a single line of code. You review the plan, answer the questions, adjust anything you disagree with — then say "implement the plan."
