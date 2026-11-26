# Docs

**Original files people bring in** from outside the repo. These are the raw inputs to the work.

Examples: PDFs, scans, images, diagrams, spreadsheets, contracts, and data exports.

## Rules

- **Keep files untouched.** They are the source. Do not edit or rename them to suit the agent.
- **Extract facts, do not copy them.** When an agent needs facts from a file here, it writes them into [`.manifest/reference/`](../.manifest/reference/) and links back. `reference/` is the working copy; `docs/` stays the original.
- **Process documents stay here too.** If a PDF or diagram describes a procedure, the file stays here. The flow an agent writes from it goes in [`.manifest/flows/`](../.manifest/flows/) and links back to this file.
- **Mind sensitive data.** Follow the repo's data-handling rule, if it has one, before adding personal or financial files. If a file must not be committed, add a short note here pointing to where it lives.

## What does not belong here

- Deliverables you produce → [`outputs/`](../outputs/)
- Run records → [`runs/`](../runs/)
- Temporary working files → `scratch/` (gitignored)
- Secret values (passwords, keys, tokens) → nowhere in the repo
