# Inputs

**Data people hand over for a task** that is running now or will start soon. The agent processes it, and when the task closes it is cleared, archived, or kept as the user chooses.

Examples: a customer list to write to, this month's bank export to reconcile, or a batch of order numbers to check.

## Inputs or library?

| | `inputs/` | [`library/`](../library/) |
| --- | --- | --- |
| Holds | data to process | knowledge to learn from |
| Lasts | until the task or run is done | for good |
| The agent | reads it, works on it, and sends results to `outputs/` | extracts facts into `.manifest/` |

**Test:** if the file still matters after the task ends, it belongs in `library/`.

## Rules

- **Not tracked in git.** Everything here except this README is gitignored, because task data is short-lived and often personal or financial. A repo that needs to track inputs changes its `.gitignore` and follows its data-handling rule.
- **Prefer the system it came from.** If the agent can read the data directly from a system, it does not need a copy here.
- **Keep the file as handed over.** Work on a copy in `scratch/`; results go to [`outputs/`](../outputs/).
- **Group by task.** When a task has more than one file, put them in a subfolder named after the mission or flow, so a person can see what is safe to delete.
- **Clean up when done.** When a task or run closes, `flow-run` asks whether to delete, archive, or leave the task's inputs untouched (unless the flow already specifies what to do). A run record names the inputs it used, or where they came from; it does not copy the data.
- **Keep records out of the manifest.** Never copy individual records (customers, amounts, accounts) into `.manifest/`. If an input teaches something lasting, such as a new column layout in an export, record that in `.manifest/reference/`.

## What does not belong here

- Lasting knowledge (manuals, contracts, policies, price lists) → [`library/`](../library/)
- Deliverables you produce → [`outputs/`](../outputs/)
- Run records → [`runs/`](../runs/)
- The agent's temporary working files → `scratch/` (gitignored)
