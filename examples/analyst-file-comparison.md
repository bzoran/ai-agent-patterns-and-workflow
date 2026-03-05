# Example: Comparing Reports Without Writing Code

No `.claude/` setup, no git, no programming. Just a folder of files and a question.

## Scenario

You're a PM with a folder of CSV exports from your reporting tool. You need to compare this month's numbers against last month's baseline before the leadership meeting.

```
~/reports/
  baseline-february.csv
  revenue-march.csv
  headcount-march.csv
  expenses-march.csv
  support-tickets-march.csv
  churn-march.csv
  nps-march.csv
```

## The Conversation

```
$ cd ~/reports
$ claude

You: "Compare all the March CSV files against baseline-february.csv
      and tell me what changed. Focus on anything surprising."

Claude: [reads baseline-february.csv — finds columns: category, value, notes]
Claude: [reads all 6 March files]
Claude: "Comparison against February baseline:

  | Category         | Feb        | Mar        | Change   | Flag |
  |------------------|------------|------------|----------|------|
  | Revenue          | $1,234,567 | $1,298,400 | +5.2%    |      |
  | Headcount        | 142        | 147        | +5       |      |
  | Expenses         | $890,200   | $912,100   | +2.5%    |      |
  | Support tickets  | 1,203      | 980        | -18.5%   | !!   |
  | Churn            | 3.2%       | 2.8%       | -0.4pp   |      |
  | NPS              | 42         | 48         | +6       | !!   |

  Two notable changes:
  - Support tickets dropped 18.5% — largest swing in any category.
    February had a spike from the v2.3 migration issues (noted in baseline).
    March looks like a return to normal, not an improvement.
  - NPS jumped 6 points (42 → 48). This is a meaningful move for NPS.
    Could be related to the new onboarding flow launched Feb 15."

You: "Write that as a summary I can paste into Slack for the leadership channel.
      Keep it under 10 lines. No bullet points, just natural sentences."

Claude: "March numbers are in. Revenue up 5.2% to $1.3M, expenses up 2.5% —
  both tracking to plan. Headcount at 147 (+5). The big moves are support
  tickets dropping 18.5% (likely normalization after the v2.3 migration
  spike, not a real improvement) and NPS jumping 6 points to 48, which
  may reflect the new onboarding flow. Churn ticked down slightly to 2.8%.
  Full breakdown in the March reports folder if anyone wants the details."
```

## What's happening here

No skills, no hooks, no agents, no `.claude/` directory at all. Claude Code works as a general-purpose file analysis tool:

- Reads any file format it can parse (CSV, JSON, text, markdown)
- Compares across files
- Spots patterns and anomalies
- Writes summaries in whatever tone you ask for

This is the simplest way to use Claude Code — open a terminal in any folder and ask questions about the files in it.

## Other non-code tasks that work the same way

- **"Summarize all the meeting notes from this week"** — reads .md or .txt files, extracts action items
- **"Find inconsistencies between these two policy documents"** — compares PDFs or markdown files side by side
- **"Convert this spreadsheet data into a formatted table for the wiki"** — reads CSV, outputs markdown
- **"Which of these resumes mention Kubernetes experience?"** — searches across multiple documents
- **"Draft an email announcing the Q1 results based on these files"** — synthesizes data into prose
