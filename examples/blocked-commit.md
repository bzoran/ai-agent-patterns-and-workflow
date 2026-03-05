# Example: Blocked Commits and Commands

These are real scenarios where the hooks caught mistakes before they reached git.

## 1. Missing ticket prefix in commit message

```
Claude tries to run:
  git commit -m "fix null pointer in user service"

Hook output:
  BLOCKED: Commit message must start with '[PROJ-123] description' or
  'PROJ-123: description'. Got: fix null pointer in user service
  Customize TICKET_PATTERN in this hook to match your project's ticket format.
```

Claude then rewrites the commit as:
```
  git commit -m "[PROJ-456] fix null pointer in UserService.getProfile"
```

This happens more often than you'd think. When the agent is focused on the code, it sometimes forgets the project's commit format. The hook catches it every time.

## 2. API key in a curl command

```
Claude tries to run:
  curl -H "Authorization: Bearer sk-proj-abc123def456ghi789..." https://api.example.com/test

Hook output:
  BLOCKED: Detected what appears to be an OpenAI API key (sk-...).
  Do not include API keys in commands or files.
```

This happens when you're debugging an API integration and paste a curl command that includes a real token. The hook blocks it before it hits your shell history.

## 3. Hardcoded password in a config file

```
Claude tries to write to src/test/resources/application-test.yml:
  spring:
    datasource:
      password: RealDbPassword123!

Hook output:
  BLOCKED: Detected what appears to be a hardcoded password.
  Use environment variables or a secrets manager instead.
```

The hook allows common test placeholders (`password: changeme`, `password: test`) but blocks anything that looks like a real password.

## 4. Editing a generated file

```
Claude edits target/generated-sources/jooq/com/example/tables/Users.java

Hook output:
  WARNING: You just modified a build output file
  (target/generated-sources/jooq/com/example/tables/Users.java).
  This will be overwritten on the next build. Modify the source files instead.
```

This is a warning, not a block (the edit already happened). But Claude sees the warning and undoes the change, then asks where the actual source schema is.

## 5. Co-Authored-By in commit (blocked by convention)

```
Claude tries to run:
  git commit -m "[PROJ-456] add CSV export endpoint

  Co-Authored-By: Claude <noreply@anthropic.com>"

Hook output:
  BLOCKED: Commit message contains Co-Authored-By line.
  Project convention prohibits AI attribution in commits.
```

Some teams want AI attribution, some don't. The hook enforces whatever your team decided. Remove the check if you want the attribution.
