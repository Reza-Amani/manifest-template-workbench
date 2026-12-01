# Outputs

**Deliverables people take away.** These are the results of a mission or a flow run.

Examples: a report, a filled-in form, a reconciled spreadsheet, a summary of the week, or a letter ready to send.

## Rules

- **Store the result, or point to it.** If a file is large, binary, or sensitive, keep it where it lives (a drive, a shared folder, a system) and put a short note here with the link. Git handles spreadsheets and other binary files badly.
- **Name files so a person can find them.** Include the date or period when it helps, for example `2026-11-invoice-summary.md`.
- **Follow the data-handling rule**, if the repo has one, before committing personal or financial data.

## `review/` — waiting for a person

`outputs/review/` holds items that need a person before they go further:

- drafts to check,
- outside actions waiting for approval (for example an email to send or a payment to make),
- handoffs that a person must finish.

Unattended runs (for example a scheduled run at 07:00) leave their gated actions here, because nobody is there to approve them. Clear the folder by approving, changing, or rejecting each item. The folder is created only when the first item arrives.

## What does not belong here

- Data handed over for a task → [`inputs/`](../inputs/)
- Lasting knowledge people bring in → [`library/`](../library/)
- Run records and carry-over state → [`runs/`](../runs/)
- Temporary working files → `scratch/` (gitignored)
