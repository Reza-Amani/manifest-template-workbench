# Decision 0000: Record Decisions

## Status

Accepted

## Context

A workbench makes choices as it grows: policies, vendors and tools, thresholds, cadence, and what may be committed. When the reasoning behind a choice lives only in someone's head, a chat thread, or a commit message, it gets lost. New people and agents then re-open settled questions, or break a limit they did not know about.

We need a short, durable, version-controlled way to keep the *why* behind a choice, not just the *what*.

A choice needs a decision record only when all three of these are true:

1. **Hard to reverse.** Changing your mind later has a real cost.
2. **Surprising without context.** A future reader would ask "why did they do it this way?"
3. **A real trade-off.** There were genuine alternatives, and one was picked for specific reasons.

## Decision

We record each such choice as a short Markdown file in [`decisions/`](./).

- Files are numbered in order and named `NNNN-short-title.decision.md`.
- Each decision uses these sections: **Status, Context, Decision, Consequences**, and optional **References**.
- Once **Accepted**, do not change what a decision requires. To change it, write a new decision that supersedes it, and set the old one's status to `Superseded by NNNN`. Fixing wording or links, or moving out material that does not belong (see below), is not a change to the decision.
- Decisions are the **authority** for intended choices. When a reference doc or a flow disagrees with an accepted decision, the decision wins and the other file must be fixed. A flow change still needs the user's agreement.
- Facts and assumptions written inside a decision stay open to checking. If evidence shows a decision is wrong, propose a new decision that supersedes it; do not ignore it or edit it quietly.

### What belongs in a decision

The choice itself and why. For example:

- **A policy:** "Supplier invoices above a set amount need a person's approval before payment."
- **A vendor or tool choice:** "We use service X, not service Y, for sending newsletters."
- **A threshold or cadence:** "The reconciliation flow runs weekly, not daily."
- **A data choice:** "This workbench keeps run records in git" or "gitignores them".

Keep the context, the options that were weighed, the limits, and the consequences needed to understand the choice.

### What does not belong in a decision

| Content | Home |
| --- | --- |
| How a system, source, account, or connector is set up; env-var names; who to contact | [`reference/*.ref.md`](../reference/) |
| New-PC or operator setup steps | [`reference/setup.ref.md`](../reference/setup.ref.md) |
| Workbench-wide laws, such as authority limits or data handling, and canonical terms | [`rules/`](../rules/) (the rule may link back to the decision that set it) |
| The steps of a repeatable procedure | [`flows/<flow>.flow.md`](../flows/) |
| How the agent operates the workbench | [`skills/`](../skills/) |
| The result of an investigation or a check | [`findings/`](../findings/) |
| Future ideas and deferred work | [`plans/backlog.plan.md`](../plans/backlog.plan.md) |
| Raw source material (contracts, exports, PDFs) | `docs/`, linked from the decision if needed |
| Secret values, or personal or financial data | Nowhere in the manifest. Record credentials by env-var name only, and point to data instead of copying it. |
| Revision history | Nowhere. Git keeps it. |

### Status values

- **Proposed:** under discussion, not yet binding.
- **Accepted:** in force; agents and people must comply.
- **Superseded by NNNN:** replaced by a newer decision.
- **Deprecated:** no longer relevant, kept for history.

## Consequences

- Choices become easy to find and review in version control.
- Agents use [`routing.rule.md`](../rules/routing.rule.md) to find the decision that matters for a task instead of guessing intent.
- Each real choice needs a short write-up before it counts as done. That cost is small and worth it.
- Decisions stay short, because mechanics, procedures, and evidence live in their own homes.

## References

- Michael Nygard, "Documenting Architecture Decisions" (the original ADR essay this format comes from).
- Folder and naming rules: [`manifest-structure.rule.md`](../rules/manifest-structure.rule.md).
- How to review one decision: [`sanitise-decision`](../skills/sanitise-decision/SKILL.md).
