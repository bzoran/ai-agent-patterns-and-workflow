# Example: QA Cross-Referencing Tests Against a PR

Using the Chrome extension to read from two different systems in one session — no copy-pasting between tabs.

## Scenario

You're a QA engineer. A developer submitted a PR for the CSV export feature. You have your test plan in TestRail and need to figure out which tests cover the changed code — and where the gaps are.

## The Conversation

```
$ claude

You: "I have a test plan open in TestRail and a PR open in GitHub.
      Read the test plan from my browser and create a checklist I can work through."

Claude: [calls tabs_context_mcp — finds open tabs]
  Tab 1: TestRail - Test Plan: PROJ-456 CSV Export
  Tab 2: GitHub - PR #55: Add CSV export to reports page
  Tab 3: Jira - PROJ-456 (ticket)

Claude: [calls get_page_text on Tab 1 — extracts test cases]
Claude: "Found 12 test cases in the TestRail plan. Here's your checklist:

  ## Test Checklist: PROJ-456 CSV Export

  | #  | Test Case                          | Priority | Status |
  |----|-------------------------------------|----------|--------|
  | 1  | Export with default filters          | High     | [ ]    |
  | 2  | Export with date range filter        | High     | [ ]    |
  | 3  | Export with 10,000+ rows             | High     | [ ]    |
  | 4  | Export as admin user                 | Medium   | [ ]    |
  | 5  | Export as read-only user             | Medium   | [ ]    |
  | 6  | Export with special characters       | Medium   | [ ]    |
  | 7  | Cancel export mid-progress           | Medium   | [ ]    |
  | 8  | Export with no data (empty result)   | Medium   | [ ]    |
  | 9  | Concurrent exports by two users      | Low      | [ ]    |
  | 10 | CSV encoding (UTF-8 with BOM)        | High     | [ ]    |
  | 11 | Column headers match spec            | High     | [ ]    |
  | 12 | File size within limits              | Low      | [ ]    |

  Saved to test-checklist-PROJ-456.md"

You: "Now read the PR and tell me which tests cover which changed files.
      I want to know where the gaps are."

Claude: [calls get_page_text on Tab 2 — reads PR description and file list]
Claude: [reads the diff: 3 files changed]
Claude: "PR #55 changes 3 files:

  1. CsvExportController.java (REST endpoint, content-type, filename handling)
  2. CsvExportService.java (query execution, streaming, row formatting)
  3. CsvExportServiceTest.java (developer's unit tests — 4 tests)

  Cross-reference:

  Changed code area            Covered by tests
  ──────────────────────────────────────────────────────
  Controller: request routing  #1, #4, #5 (different auth levels)
  Controller: filename param   #6 (special characters)
  Service: query + streaming   #1, #2, #3 (filters, large data)
  Service: row formatting      #10, #11 (encoding, headers)
  Service: empty result        #8
  Service: error handling      #7 (cancel)

  Gaps:
  ┌──────────────────────────────────────────────────────────┐
  │ #9 (concurrent exports) — The service uses a shared      │
  │ BufferedWriter per request, so concurrency should be      │
  │ safe. But the controller has no rate limiting on the      │
  │ export endpoint. Two users exporting 10K rows at once     │
  │ could cause memory pressure. Worth a smoke test.          │
  ├──────────────────────────────────────────────────────────┤
  │ #12 (file size limits) — No max-size check visible in    │
  │ the PR. The service streams directly from ResultSet to    │
  │ response, so memory is fine, but there's no limit on      │
  │ how many rows can be exported. If someone exports the     │
  │ entire table, the file could be very large.               │
  ├──────────────────────────────────────────────────────────┤
  │ Filename sanitization — Not in TestRail, but the PR       │
  │ accepts a 'filename' query param and puts it directly     │
  │ in the Content-Disposition header. A filename like         │
  │ '../../etc/passwd' could cause issues. Consider adding    │
  │ a test case for this.                                     │
  └──────────────────────────────────────────────────────────┘

  Suggested addition to test plan:
  | 13 | Malicious filename in export request | High | [ ]    |"
```

## What's happening here

Two different systems (TestRail + GitHub), read through the same browser session, combined into actionable QA analysis:

1. **Test plan extraction** — Claude reads the structured test cases from TestRail and creates a local checklist you can work through
2. **PR analysis** — Claude reads the actual code changes, not just the PR description
3. **Cross-reference** — Maps test cases to changed code areas, identifying which tests exercise which changes
4. **Gap analysis** — Finds untested code paths and even suggests a new test case the plan missed

The QA engineer never had to read the Java code directly. Claude translated code changes into testing concerns: "this endpoint accepts user input in the filename parameter" becomes "you should test malicious filenames."

## What makes this different from just reading the PR yourself

- You'd need to understand Java to assess which code paths are exercised by which test cases
- The gap analysis requires understanding both the test plan AND the implementation simultaneously
- Claude caught the filename sanitization issue — a security concern that wasn't in the original test plan
- The output is immediately actionable: a checklist with gaps highlighted and a suggested new test case
