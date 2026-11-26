# Directory structure: initial decisions

> **Status:** initial layout notes (2026-11-27), superseded by
> [`.manifest/rules/manifest-structure.rule.md`](.manifest/rules/manifest-structure.rule.md).
> Kept as historical context for how the layout evolved from
> [`workbench-initial.md`](workbench-initial.md).

## The split

A workbench has one manifest, `.manifest/`. There is no team manifest and no
local manifest.

Two kinds of place:

- **Top level** holds what people bring in, take away, or have to act on.
- `.manifest/` holds what agents read and write in order to do the work:
procedures, decisions, rules, and plans.

The root `AGENTS.md` is the only entry point. There is no
`.manifest/AGENTS.md`.

```text
<repo>/
├── AGENTS.md
├── docs/                 # raw material people bring in
├── outputs/              # deliverables people take away
│   └── inbox/            # approvals and handoffs waiting for a person
├── runs/                 # records of flow executions
├── state/                # what carries over between runs (gitignored)
├── .agents/skills/       # gitignored discovery shim (links only)
└── .manifest/
    ├── rules/
    ├── decisions/
    ├── reference/
    ├── flows/
    ├── skills/
    ├── personas/
    ├── guides/
    ├── plans/            # missions, flow-building, and the backlog
    ├── findings/
    ├── scratch/
    └── scripts/
```

Git does not track an empty directory. These folders will show up in git once
they hold a file. No placeholder files were added.

## Decisions

1. **One** `.manifest/`**.** Workbench repos are not split into shared and private

   trees. Personas, rules, plans, and skills all live in `.manifest/`.
2. `decisions/`**, not ADR.** A decision record is a policy, a vendor choice,

   or a threshold, and why. Files use the `*.decision.md` suffix. The folder
    name should read clearly in a non-coding repo.
3. **No** `learning/` **and no** `actions/`**.** Teach-session records are out. Short

   one-step procedures are out too: a workbench already has flows, skills, and
    per-flow checks, and a fourth procedure type would blur them.
4. **Flows live in** `.manifest/flows/`**.** A flow is a procedure written for an

   agent to run: formatted Markdown, with a status, a trigger, and an autonomy
    level. That is manifest content. A PDF or a diagram of a process is raw
    material and belongs in `docs/`. An agent may read that file and write a
    flow from it. The flow can link back to the source.
5. **Flows stay separate from skills.** Both can use a `SKILL.md`, but they

   are different jobs. A skill is how the agent operates the workbench
    (grill, plan, run a flow, promote a flow). A flow is the work the
    workbench does. A flow has a lifecycle (draft, trial, trusted, retired),
    an autonomy level, authority limits, a trigger, and run records. Keeping
    them apart means a draft flow is not discovered and run by accident, and
    the run skills do not have to tell flows apart from skills inside one
    folder.
6. `docs/` **is raw source material.** PDFs, scans, exports, diagrams, and

   other files from outside the repo. Agents consult them when needed, and
    more often extract what matters and write it into `.manifest/reference/`
    in a form agents can use. `reference/` is the working copy; `docs/` stays
    the original.
7. **The inbox is** `outputs/inbox/`**.** Approvals and handoffs left by a run

   are things a person has to look at, same as deliverables. They share
    `outputs/` and sit in the `inbox/` subdirectory.
8. **The backlog lives in** `plans/`**.** Future tasks are a plan artifact. When

   the backlog file is written, it goes in `.manifest/plans/`, not at the
    manifest root. `plans/archive/` is created later, when the first mission
    or flow-building plan is wrapped up.
9. `state/` **is gitignored.** It holds whatever must survive from one run to

   the next (the last item processed, items carried over). It may later be
    merged into `runs/`. That merge is not decided. `state/` may also end up
    holding only a pointer if the real state moves outside the repo.
10. `runs/` **stays at the top level.** A run record is operational data: it

    grows with every execution and may contain personal or financial data.
      Keeping it out of `.manifest/` leaves the manifest small. A workbench
      that treats run records as temporary may gitignore `runs/` as well. That
      choice is per workbench, not fixed in this template yet.
11. `.agents/skills/` **is a discovery shim.** It is gitignored and holds one

    link per skill, plus links to flows that are past draft (trial or
      trusted). Canonical files stay in `.manifest/skills/` and
      `.manifest/flows/`. `.manifest/scripts/` will hold the script that
      rebuilds those links. The script is not written yet.

## What each directory holds

| Directory | Holds |
| --- | --- |
| `docs/` | Original files from outside the repo: PDFs, images, diagrams, spreadsheets, exports. Not rewritten to suit agents. |
| `outputs/` | Deliverables of a mission or a run, or a short pointer to where a deliverable actually lives when the file should not be committed. |
| `outputs/inbox/` | Approvals and handoffs left for a person, including items an unattended run could not approve on its own. |
| `runs/<flow>/` | One record per execution, named by date. Inputs, steps ticked off, check results, deviations, and a short retro. May be redacted. May be gitignored when runs are temporary. |
| `state/` | Values that carry from one run of a flow to the next. Gitignored. Merge with `runs/` is still open. |
| `.agents/skills/` | Links only, so tools can discover skills and promotable flows. Rebuilt by a script. Gitignored. |
| `.manifest/rules/` | Laws and the discovery map. Expected files: `routing.rule.md` (one map for the whole repo), `manifest-structure.rule.md`, `terms.rule.md` (mission, flow, run, check, gate, trigger, autonomy level, source), `authority.rule.md` (what the agent may do alone, what needs approval, what it must never do), and a data-handling rule (what may be committed, what must be redacted, how binary outputs are pointed at rather than stored). |
| `.manifest/decisions/` | Durable choices and why: policies, vendor or tool choices, approval thresholds, cadence. `*.decision.md`. |
| `.manifest/reference/` | How the world this workbench touches is set up, written for agents. External systems, data sources, whether access is read or write, credential env-var names (never the secret), accounts, and people. Also the lifecycle reference: how a mission, a flow, and a run connect. Often extracted from `docs/`. |
| `.manifest/flows/<flow>/` | The procedure itself. `SKILL.md` carries status, trigger, and autonomy level. `checks.md` is how a run is judged. `notes.md` is working detail that is not the procedure. Draft flows are not linked into `.agents/skills/`. |
| `.manifest/skills/` | Meta-skills that operate the workbench: grilling, planning, running a flow, trial runs, promoting a flow, reviewing runs, investigating a failed run, and keeping the manifest clean. |
| `.manifest/personas/` | Role focus for an agent. Expected: plain speaker, manifest keeper, delegator (a strong model builds a flow, a cheaper one runs a trusted flow), and a reviewer of flows, runs, and outputs. |
| `.manifest/guides/` | How a person sets the workbench up and operates it: tools and connectors, how `outputs/inbox/` is cleared, how the discovery links are rebuilt. |
| `.manifest/plans/` | Missions (one-off outcomes) and the work of building a flow. Same shape as the coding template's planning lifecycle: initial idea, master plan, spec, plan, criteria, then archive on wrap-up. The backlog file lives here too. |
| `.manifest/findings/` | A question answered at a point in time: an investigation, a discrepancy, a root cause. Dated notes. A decision that follows goes in `decisions/`. |
| `.manifest/scratch/` | Temporary files while a mission or a trial is in progress. Removed when that work closes. |
| `.manifest/scripts/` | Scripts that maintain the manifest itself, starting with the one that rebuilds `.agents/skills/`. |

## Dropped on purpose

- `.team_manifest/` and `.local_manifest/`
- `.manifest/AGENTS.md`
- `adr/`
- `learning/`
- `actions/`
- a top-level `flows/`
- a top-level `inbox/`
- a backlog file at the manifest root

## Still open

- Whether `state/` folds into `runs/`.
- Whether a given workbench gitignores `runs/`. The template will gitignore  
`state/`. Ignoring `runs/` stays a local choice until a real pilot shows  
which is usual.
