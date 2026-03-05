# Example: Code Review Agent Findings

After implementing a feature, the code-reviewer agent runs automatically. Here's what a real review looks like.

## Review: PROJ-456 CSV Export Endpoint

### Summary
Needs Changes — 2 issues found (1 critical, 1 warning). Good test coverage overall.

### Issues Found

**Critical** (must fix):
- [95] `src/main/java/com/example/export/CsvExportService.java:67` — InputStream from `ResultSet` is never closed if an exception occurs during CSV writing. The try block opens a `BufferedWriter` but the `ResultSet` is obtained outside the try-with-resources. If `writeCsvRow()` throws, the database cursor leaks.

  Recommended fix:
  ```java
  // Before:
  ResultSet rs = statement.executeQuery(query);
  try (BufferedWriter writer = new BufferedWriter(new OutputStreamWriter(output))) {
      while (rs.next()) {
          writeCsvRow(writer, rs);
      }
  }

  // After:
  try (ResultSet rs = statement.executeQuery(query);
       BufferedWriter writer = new BufferedWriter(new OutputStreamWriter(output))) {
      while (rs.next()) {
          writeCsvRow(writer, rs);
      }
  }
  ```

**Warning** (should fix):
- [82] `src/main/java/com/example/export/CsvExportController.java:34` — The `@GetMapping` accepts a `filename` query parameter and passes it directly to the `Content-Disposition` header. A filename like `../../etc/passwd` or one containing newlines could cause header injection.

  Recommended fix:
  ```java
  // Sanitize the filename
  String safe = filename.replaceAll("[^a-zA-Z0-9._-]", "_");
  response.setHeader("Content-Disposition", "attachment; filename=\"" + safe + "\"");
  ```

### Positive Observations
- Good use of streaming — the CSV is written directly to the response output stream instead of building in memory. This handles large exports well.
- Tests cover the empty result case and the max-rows limit.
- The `@Transactional(readOnly = true)` annotation is correct for a read-only export.

### Files Reviewed
- `CsvExportService.java` — core export logic with ResultSet streaming
- `CsvExportController.java` — REST endpoint with content-type negotiation
- `CsvExportServiceTest.java` — 8 test cases covering main scenarios

---

## Why this matters

Both issues are the kind that pass human code review regularly:
- The resource leak only manifests under error conditions — the happy path works fine
- The header injection is subtle — you'd need to think about it as an attack vector

The agent catches these because it systematically checks every opened resource and every user input flowing to a response header. A human reviewer focuses on "does it work?" — the agent also checks "what happens when it doesn't?"
