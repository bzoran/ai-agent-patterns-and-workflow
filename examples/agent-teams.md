# Example: Agent Teams — Coordinated Specialists

A walkthrough of using multiple specialized agents to implement a full-stack feature.

## The Feature: PROJ-890 — User Notification Preferences

Users should be able to configure which notifications they receive (email, push, in-app) and at what frequency (immediate, daily digest, weekly digest). This touches:

- **Backend**: New REST endpoints, service layer, database migration
- **Frontend**: Settings page UI with toggle controls
- **Tests**: Unit and integration tests for both layers
- **QA**: Test plan and acceptance criteria validation

## Approach: Focused Subagents

Instead of one agent doing everything sequentially, we break it into specialists.

### Step 1: Plan the Work (you + main agent)

```
You: /start-ticket PROJ-890

Claude: [reads ticket, explores codebase]
Claude: "Here's the plan. This is a good candidate for splitting
         across specialists — the backend and frontend are independent
         once we agree on the API contract.

  API Contract (agreed first):
    GET  /api/users/{id}/notification-preferences
    PUT  /api/users/{id}/notification-preferences
    Body: { email: { enabled, frequency }, push: { enabled, frequency }, inApp: { enabled } }

  Backend scope:
    - Flyway migration for notification_preferences table
    - NotificationPreference entity + repository
    - NotificationPreferenceService
    - NotificationPreferenceController (GET + PUT)

  Frontend scope:
    - NotificationSettings component
    - useNotificationPreferences hook (API integration)
    - Toggle + dropdown controls for each channel

  Test scope:
    - NotificationPreferenceServiceTest
    - NotificationPreferenceControllerTest (MockMvc)
    - NotificationSettings.test.tsx (component tests)

  Ready to proceed with specialists?"

You: "Yes, go ahead. Backend first, then frontend, then tests."
```

### Step 2: Backend Specialist

```
Claude: [launches backend-specialist subagent]

Backend Agent: "Implementing backend for PROJ-890...

  Created:
  - V52__create_notification_preferences.sql
    - notification_preferences table with user_id FK, channel columns
    - Default row created on user signup via trigger

  - NotificationPreference.java (entity)
  - NotificationPreferenceRepository.java
  - NotificationPreferenceService.java
    - getByUserId() with default fallback
    - update() with validation

  - NotificationPreferenceController.java
    - GET /api/users/{id}/notification-preferences
    - PUT /api/users/{id}/notification-preferences
    - Validates that authenticated user matches {id} or is admin

  API response matches the agreed contract."
```

### Step 3: Frontend Specialist

```
Claude: [launches frontend-specialist subagent with the API contract]

Frontend Agent: "Implementing frontend for PROJ-890...

  Created:
  - NotificationSettings.tsx
    - Three channel sections (Email, Push, In-App)
    - Toggle for enabled/disabled per channel
    - Frequency dropdown (immediate/daily/weekly) for email and push
    - Loading and error states

  - useNotificationPreferences.ts
    - GET on mount, PUT on save
    - Optimistic update with rollback on error

  - Added route in SettingsPage.tsx
    - New tab 'Notifications' in user settings"
```

### Step 4: Test Specialist

```
Claude: [launches test-specialist subagent]

Test Agent: "Writing tests for PROJ-890...

  Backend tests:
  - NotificationPreferenceServiceTest.java (6 tests)
    - Get existing preferences
    - Get default when none exist
    - Update valid preferences
    - Update with invalid frequency (rejected)
    - Update by non-owner non-admin (403)
    - Concurrent update handling

  - NotificationPreferenceControllerTest.java (4 tests)
    - GET returns 200 with correct shape
    - PUT updates and returns 200
    - PUT by different user returns 403
    - PUT with invalid body returns 400

  Frontend tests:
  - NotificationSettings.test.tsx (5 tests)
    - Renders all channels with correct initial state
    - Toggle updates enabled state
    - Frequency dropdown changes trigger save
    - Error state shows retry button
    - Loading state shows skeleton"
```

### Step 5: Review and Merge (you + code-reviewer agent)

```
Claude: "All specialists have completed. Let me run a review."
Claude: [launches code-reviewer agent on all changes]

Reviewer: "Review of PROJ-890 implementation:

  Summary: Approved with 1 warning.

  [78] NotificationPreferenceController.java:42
    — PUT endpoint doesn't check if user exists before updating.
    If user ID doesn't exist, the service silently creates preferences
    for a non-existent user. Add a user existence check.

  Positive:
  - Clean separation between backend and frontend
  - Good test coverage on authorization (403 cases)
  - Optimistic update in the hook is a nice UX touch
  - Migration includes sensible defaults"

Claude: "Fixing the user existence check."
Claude: [adds the check]
```

### Step 6: Finish

```
You: /finish-ticket PROJ-890

Claude: "Implementation complete. 12 files created/modified.

  Git commands:
    git add src/main/java/.../notification/ src/main/resources/db/migration/V52*
    git commit -m '[PROJ-890] add notification preference backend (API + service + migration)'

    git add src/frontend/components/NotificationSettings* src/frontend/hooks/useNotification*
    git commit -m '[PROJ-890] add notification preferences UI'

    git add src/test/java/.../notification/ src/frontend/**/*.test.*
    git commit -m '[PROJ-890] add notification preference tests'
"
```

## What This Achieved

- **3 specialists** worked on focused, bounded scopes
- **No coordination overhead** — the API contract was agreed upfront, so backend and frontend were independent
- **Better test quality** — the test agent only saw the public API, so it tested behavior rather than implementation details
- **Cleaner commits** — each specialist's work maps to a logical commit

## When to Use This Pattern

This worked well because:
- Clear boundaries between backend, frontend, and tests
- The API contract was the only dependency between agents
- Each scope was substantial enough to justify a separate agent

Don't use this for a 2-file bug fix. The overhead of coordinating agents is only worth it when the feature is large enough that each specialist has meaningful work.
