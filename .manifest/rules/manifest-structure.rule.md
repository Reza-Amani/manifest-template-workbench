# Manifest Structure Rule

This rule defines how a workbench repository organizes human-facing folders and
agent-facing files under `.manifest/`. Use it when adding, moving, renaming, or
reviewing files.

> **Template scope:** `workbench-template` provides the scaffolding and common
> files only. Domain rules (such as authority and data handling), decisions,
> references, and flows are written per target repo.

## Layout

A workbench has one manifest directory (`.manifest/`), one root entry point
(`AGENTS.md`), top-level human areas, and a gitignored skill-discovery shim
(`.agents/skills/`). There is no `.team_manifest/` / `.local_manifest/` split
and no `.manifest/AGENTS.md`.

```text
<repo>/
├── AGENTS.md                 # only entry point
├── README.md                 # human overview and repo usage
├── docs/                     # raw inputs people bring in
├── outputs/                  # deliverables people take away
│   └── review/               # approvals, drafts, and handoffs waiting for a person (on demand)
├── runs/                     # flow run records and per-flow carry-over state
├── scratch/                  # temporary working files (gitignored)
├── .agents/skills/           # discovery shim: junctions only (gitignored)
├── .vscode/extensions.json   # recommended editor extensions
└── .manifest/
    ├── rules/                # global rules and routing map
    ├── decisions/            # durable policies and choices (*.decision.md)
    ├── reference/            # how systems, tools, and setup work (*.ref.md)
    ├── flows/                # repeatable procedures (<flow>.flow.md)
    ├── skills/               # meta-skills that operate the workbench (<skill>/SKILL.md)
    ├── personas/             # role-specific agent instructions (*.agent.md)
    ├── plans/                # missions, flow-building plans, and backlog
    ├── findings/             # dated analyses and investigations
    └── scripts/              # sync-skill-links.ps1 / .sh
```

Create on-demand folders (`outputs/review/`, `.manifest/plans/archive/`) only when needed.

## Top-Level Folders

### `docs/`
Original files brought in from outside the repo: PDFs, scans, images, diagrams,
spreadsheets, and exports. Keep them untouched as source material; extract
reusable agent-ready facts into `.manifest/reference/`.

### `outputs/`
Deliverables produced by a mission or flow, or short pointers to where large or
sensitive files live outside git.

- **`outputs/review/`** — drafts, approval items, and handoffs waiting for a
  person (including gated actions left by unattended runs).

### `runs/`
Operational records of flow executions under `runs/<flow>/`, plus any carry-over
state for that flow (such as cursors or items carried from the previous run).
Whether a target repo tracks or gitignores `runs/` is a per-repo choice, guided
by its data-handling rule.

### `scratch/`
Gitignored temporary files used while exploring, running a mission, or trialing
a flow. Remove disposable files when the work closes; never store durable
deliverables or decisions here.

### `.agents/skills/`
Gitignored discovery shim holding one junction (on Windows, requiring no admin
elevation or Developer Mode; relative symlink on macOS/Linux) per discoverable
skill so IDEs and agent tools find them as `.agents/skills/<name>/SKILL.md`.
Canonical files stay in `.manifest/skills/`. Flows are **not** linked here; they
are executed via `run-flow`. Rebuild it with
`.manifest/scripts/sync-skill-links.ps1` / `.sh` after a skill folder is added,
renamed, or removed.

## Manifest Folders (`.manifest/`)

### `rules/`
Project-wide rules and the routing map (`<category>.rule.md`).

- `routing.rule.md` — single discovery map for the whole repo.
- `manifest-structure.rule.md` (this file) — layout and placement rules.
- `terms.rule.md` — canonical project vocabulary.
- Target repos add domain rules alongside these (for example `authority.rule.md`
  and `data-handling.rule.md`).

### `decisions/`
Durable policies, vendor or tool choices, thresholds, and why they were chosen
(`NNNN-short-title.decision.md`). Decisions override generic conventions. What belongs in a decision, and what does not, is set by [`0000-record-decisions.decision.md`](../decisions/0000-record-decisions.decision.md).

### `reference/`
Descriptive mechanics written for agents (`*.ref.md`): external systems, data
sources, read/write access, env-var names for credentials (never secret values),
accounts, people, and lifecycle references.

- `setup.ref.md` — dedicated to setting up the environment on a new PC.

### `flows/`
Repeatable domain procedures named `.manifest/flows/<flow>.flow.md`.

- Keep each flow as a single `<flow>.flow.md` file by default. Add a companion
  folder `.manifest/flows/<flow>/` only when that flow genuinely needs extra
  files (templates, helper scripts, or separate checks).
- Flows stay separate from `skills/` and are **not** linked into
  `.agents/skills/`. A **flow** is the domain work the repo performs (executed
  through `run-flow`); a **skill** is how the agent operates the workbench.

### `skills/`
Meta-skills that operate the workbench (`<skill-name>/SKILL.md`), such as
grilling, planning, capturing a flow, running a flow, promoting a flow,
reviewing runs, or keeping the manifest clean.

### `personas/`
Role-specific agent focus and constraints (`<role>.agent.md`), with `name` and
`description` YAML frontmatter.

### `plans/`
Missions (one-off outcomes), flow-building plans, and the backlog
(`backlog.plan.md`). Follows the SDD artifact suffixes (`*.initial.md` /
`*-initial.md`, `*.master.md`, `*.spec.md`, `*.planning.md`, `*.criteria.md`,
`*.manager.md`). Completed work archives under `plans/archive/`.

### `findings/`
Dated records of point-in-time investigations, discrepancies, or root-cause
analyses (`YYYY-MM-DD-topic.md`). Durable policies that follow go in
`decisions/`; durable system facts go in `reference/`.

### `scripts/`
Scripts that maintain the manifest itself, such as the discovery-shim builder
`sync-skill-links.ps1` / `.sh`. Use `.ps1` on Windows and `.sh` on macOS/Linux.

## Placement Rules

1. Put raw external source files in `docs/`.
2. Put finished deliverables in `outputs/`, and items waiting for human approval
   or handoff in `outputs/review/`.
3. Put flow execution logs and per-flow carry-over state in `runs/<flow>/`.
4. Put disposable temporary files in top-level `scratch/`.
5. Put project-wide mandates, vocabulary, placement rules, and routing in
   `.manifest/rules/`.
6. Put durable policies and choices in `.manifest/decisions/`.
7. Put system mechanics, connector inventories, and new-PC setup in
   `.manifest/reference/`.
8. Put repeatable domain procedures in `.manifest/flows/<flow>.flow.md` (add a
   companion `.manifest/flows/<flow>/` folder only when extra files are needed).
9. Put workbench meta-workflows in `.manifest/skills/<skill>/SKILL.md`.
10. Put role behavior in `.manifest/personas/`.
11. Put missions, flow-building plans, and `backlog.plan.md` in
    `.manifest/plans/`.
12. Put dated investigations in `.manifest/findings/`.
13. Put manifest maintenance scripts in `.manifest/scripts/`.

Keep each canonical fact in one place and link to it instead of copying it.

## Ignore Rules

Every workbench repo ignores the local discovery shim and temporary scratch
folder in `.gitignore`:

```gitignore
.agents/
scratch/
```

Never ignore `.manifest/`.

## Naming Suffix Cheat Sheet

| Folder | Naming pattern |
| --- | --- |
| `rules/` | `<category>.rule.md` |
| `decisions/` | `NNNN-short-title.decision.md` |
| `reference/` | `*.ref.md` (including `setup.ref.md`) |
| `flows/` | `<flow>.flow.md` (optional `<flow>/` folder only when needed) |
| `skills/` | `<skill>/SKILL.md` |
| `personas/` | `<role>.agent.md` |
| `plans/` | `*.initial.md` / `*-initial.md`, `*.master.md`, `*.spec.md`, `*.planning.md`, `*.criteria.md`, `*.manager.md`, `backlog.plan.md` |
| `findings/` | `YYYY-MM-DD-topic.md` (plus `README.md`) |
| `scripts/` | `<verb>-<noun>.ps1` / `.sh` |

## Discovery Flow

1. Start from root [`AGENTS.md`](../../AGENTS.md).
2. Read [`routing.rule.md`](routing.rule.md) and open only the files matching
   the current task.
3. Read [`terms.rule.md`](terms.rule.md) when terminology matters, and this file
   when editing or reorganizing manifest content.
4. For new-PC setup, read [`../reference/setup.ref.md`](../reference/setup.ref.md).
