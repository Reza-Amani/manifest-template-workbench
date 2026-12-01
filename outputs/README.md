# Outputs

**Deliverables people take away.** These are the results of a mission or a flow run.

Examples: a report, a filled-in form, a reconciled spreadsheet, a summary of the week, or a letter ready to send.

## Rules

- **Store the result, or point to it.** If a file is large, binary, or sensitive, keep it where it lives (a drive, a shared folder, a system) and put a short note here with the link. Git handles spreadsheets and other binary files badly.
- **Name files so a person can find them.** Include the date or period when it helps, for example `2026-11-invoice-summary.md`.
- **Follow the data-handling rule**, if the repo has one, before committing personal or financial data.

## `review/` — a file a person asked to keep

`outputs/review/` is optional. Use it when a person wants a draft or handoff kept as a file. Flow confirmations happen in the chat, through `flow-run`: a quick check is a short question, and a proposal that needs time to review waits for the next prompt. The folder is created only when the first file arrives.

## What does not belong here

- Data handed over for a task → [`inputs/`](../inputs/)
- Lasting knowledge people bring in → [`library/`](../library/)
- Run records and carry-over state → [`runs/`](../runs/)
- Temporary working files → `scratch/` (gitignored)
