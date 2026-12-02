# Reference

**How things are set up**, written for agents: the systems, data sources, accounts, and people the work touches. Agents read these files to know *how* something works before they use it.

## What belongs here

- **Systems and sources** — mailboxes, drives, SaaS tools, and connectors: what they are, how to reach them, and whether access is read or write.
- **Credentials** — the env-var name only, and how to get the credential. Never the secret value.
- **Accounts and people** — which account is used for what, and who to contact.
- **Lifecycle references** — how missions, flows, and runs move from one stage to the next.
- **Facts taken from [`library/`](../../library/)** — the agent-ready working copy of facts from raw source files, with a link back to the original.
- **New-PC setup** — [`setup.ref.md`](setup.ref.md).

Name files `<topic>.ref.md`, for example `mailbox.ref.md` or `accounting-system.ref.md`. Add a line for each one in [`routing.rule.md`](../rules/routing.rule.md).

## What does not belong here

| Content | Put it in |
| --- | --- |
| A choice and the reason for it | [`decisions/`](../decisions/) |
| Steps of a repeatable procedure | [`flows/`](../flows/) (unless the user explicitly keeps a non-automated or reference-only routine here) |
| The result of an investigation | [`findings/`](../findings/) |
| Original source files | [`library/`](../../library/) |
| Secret values, or personal or financial data | Nowhere in the manifest |

## Keep it true

A reference describes how things are now. When a system changes, update the reference in the same session. If a reference disagrees with an accepted decision, the decision wins and the reference must be fixed.

To review and clean up one reference doc, use the [`sanitise-ref`](../skills/sanitise-ref/SKILL.md) skill.
