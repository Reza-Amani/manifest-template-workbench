# Flow System: Initial Idea & Open Questions

> **Status:** initial design built (updated 2026-12-02). Canonical rules and procedures now live in the built files below; this note keeps only the design rationale and open questions for future grilling and specs.

## Canonical homes

- **Flow format, template, and placement rules:** [`flows/README.md`](../flows/README.md)
- **Runtime execution, status rules, gates, and run records:** [`flow-run`](../skills/flow-run/SKILL.md) and [`runs/README.md`](../../runs/README.md)
- **Authoring or updating a flow from session or run evidence:** [`flow-capture`](../skills/flow-capture/SKILL.md)
- **Authoring or updating a flow from a verbal prompt:** [`flow-write`](../skills/flow-write/SKILL.md)

## Design rationale

- **Current focus:** Tasks that complete in one session (with optional carry-over state in `runs/<flow>/` only when multi-day, chunked-volume, or pause-and-resume work requires it) rather than multi-week migrations.
- **Why flows stay out of `.agents/skills/`:** The discovery shim holds links to `.manifest/skills/<skill>/` only. Keeping domain flows in `.manifest/flows/<flow>.flow.md` and running them through `flow-run` keeps the `/` skill menu limited to workbench meta-skills, blocks ambient auto-invocation that would skip safety checks, and avoids rebuilding the shim whenever a flow is added, promoted, or retired.
- **Why one `status` field instead of a `0–3` autonomy ladder:** Lifecycle stage (`draft`, `trial`, `production`, `retired`) already determines default supervision and confirmation depth in `flow-run`, without maintaining two overlapping knobs.
- **Why `flow-capture` and `flow-write` stay separate skills:** Both write to the same template in [`flows/README.md`](../flows/README.md), without chaining one skill into the other. `flow-write` interviews for details missing from a verbal prompt; `flow-capture` distills session tool calls and `run` deviations, separates one-offs from standing rules, scrubs live data, and graduates `scratch/` helpers.
- **Strong model to capture, lighter model to run:** Turning a messy exploratory session into a clean parameterized flow is high-judgment synthesis suited to a strong model (before conversation compaction strips tool parameters), so subsequent runs in a fresh chat can execute reliably on a faster, cheaper model.

## Open questions for grilling and specs

- Exact YAML frontmatter fields for `*.flow.md` if additions beyond `name`, `description`, `status`, `trigger`, and optional `state` are needed (for example per-flow authority limits).
- Whether flows need a hard-stop `gate` kind (such as `Gate (always)`) that still pauses in autonomous `production` mode alongside `authority.rule.md`.
- Exact rules for promoting a flow (`draft` → `trial` → `production`) and demoting after an incident.
- If unattended `schedule` or `event` runs are added later, how confirmations and gates should work when no user is present in chat.
