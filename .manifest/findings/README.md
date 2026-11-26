# Findings

Durable records of **discoveries, analyses, and investigations**: what question was asked (if any), how it was answered, and what the result was. Findings make one-off analysis reproducible and reusable, so the next person or agent does not start from scratch. They also keep useful discoveries that were not the result of a planned investigation.

Examples: why a run failed, a mismatch between two sources, a data check across several months, or a comparison of vendors before a choice.

> Findings are **not** decisions, **not** mechanics, and **not** run records. A choice goes in [`decisions/`](../decisions/); how a system works goes in [`reference/`](../reference/); what happened in one run stays in its record under `runs/<flow>/`. A finding records a specific question and its answer at a point in time.

## Naming

Use dated, descriptive Markdown files:

- `YYYY-MM-DD-topic.md`

## What belongs in a finding (all optional)

- **Question:** what was asked and why.
- **Sources and parameters:** which sources (mailbox, drive, export, system), date range, filters, and query details, enough to **reproduce** the result. Use env-var names for any credential, never secret values.
- **Method:** the steps, query, or script used.
- **Result:** the numbers or charts and what they mean.
- **Caveats:** data-quality issues, assumptions, and open questions.

Summarise sensitive data instead of copying it. Point to personal or financial records where they live, and follow the data-handling rule when present.

## What does not belong here

- Decisions → [`decisions/`](../decisions/).
- System, source, and account mechanics → [`reference/`](../reference/).
- Repeatable procedures → [`flows/`](../flows/).
- Multi-session work → [`plans/`](../plans/).
- The log of a single run → `runs/<flow>/`.

## Promote durable insights

If a finding leads to a lasting choice, write a decision and link back. If it shows how a system works, move that into a reference doc. If it shows a flow needs to change, propose the change to the user and link the finding.
