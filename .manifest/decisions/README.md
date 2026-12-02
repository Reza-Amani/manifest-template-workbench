# Decisions

Durable **choices** made in this workbench, and **why** they were made: policies, vendors and tools, thresholds, cadence, and data choices.

When the reason for a choice lives only in someone's head, a chat, or a commit message, it gets lost. People and agents then reopen settled questions or break limits they did not know about. A decision record keeps the *why*, not just the *what*.

## When to write one

Write a decision only when **all three** are true:

1. **Hard to reverse.** Changing your mind later has a real cost.
2. **Surprising without context.** A future reader would ask "why did they do it this way?"
3. **A real trade-off.** There were real options, and one was picked for clear reasons.

If one of these is false, the choice does not need a record.

## What belongs in a decision

The choice and the reason for it. For example:

- **A policy:** "Supplier invoices above a set amount need a person's approval before payment."
- **A vendor or tool:** "We use service X, not service Y, to send newsletters."
- **A threshold or cadence:** "The reconciliation flow runs weekly, not daily."
- **A data choice:** "This workbench keeps run records in git" (or "gitignores them").

Keep the context, the options you weighed, the limits, and the consequences. Leave out everything else.

## What does not belong in a decision

| Content | Put it in |
| --- | --- |
| How a system, source, account, or connector is set up; env-var names; who to contact | [`reference/`](../reference/) |
| Setup steps for a new PC or operator | [`reference/setup.ref.md`](../reference/setup.ref.md) |
| Workbench-wide laws (authority limits, data handling) and terms | [`rules/`](../rules/) (the rule can link back to the decision that set it) |
| The steps of a repeatable procedure | [`flows/`](../flows/) |
| How the agent operates the workbench | [`skills/`](../skills/) |
| The result of an investigation or a check | [`findings/`](../findings/) |
| Future ideas and deferred work | [`plans/backlog.plan.md`](../plans/backlog.plan.md) |
| Raw source material (contracts, exports, PDFs) | [`library/`](../../library/), linked from the decision if needed |
| Secret values, or personal or financial data | Nowhere in the manifest. Name credentials by env-var only, and point to data instead of copying it. |
| Change history | Nowhere. Git keeps it. |

## How to write one

- Name the file `NNNN-short-title.decision.md`. Number in order, starting at `0001`.
- Use these sections: **Status**, **Context**, **Decision**, **Consequences**, and optionally **References**.
- Keep it short. Mechanics, procedures, and evidence live in their own folders; link to them.
- Add a line for it in [`routing.rule.md`](../rules/routing.rule.md) so agents can find it.

```markdown
# Decision NNNN: Short Title

## Status
Proposed

## Context
What problem or pressure led to this choice. Which options were real.

## Decision
What we chose.

## Consequences
What becomes easier, harder, or required because of this choice.

## References
Links to related rules, references, findings, or docs.
```

## Status values

- **Proposed** — under discussion, not yet binding.
- **Accepted** — in force. Agents and people must follow it.
- **Superseded by NNNN** — replaced by a newer decision.
- **Deprecated** — no longer relevant, kept for history.

## How decisions work over time

- **Decisions win.** When a reference doc or a flow disagrees with an accepted decision, the decision wins and the other file must be fixed. Changing a flow still needs the user's agreement.
- **Archiving.** Do not change an accepted decision silently. Prompt the user and ask for permission to change it. It may be by editting the decision, or by writing a new decision and setting the old one's status to `Superseded by NNNN`.
- **Small fixes are fine.** Fixing wording or links, or moving out content that does not belong here, is not a change to the decision.
- **Facts stay open to checking.** If evidence shows a decision is wrong, propose a new decision that supersedes it. Do not ignore it or edit it quietly.

To review and clean up one decision, use the [`sanitise-decision`](../skills/sanitise-decision/SKILL.md) skill.

The format comes from Michael Nygard's essay "Documenting Architecture Decisions" (ADRs).
