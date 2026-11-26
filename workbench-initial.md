# Workbench Template: Initial Idea

> **Status:** brainstorm, started 2026-11-26. Nothing here is decided yet.
> This file records the starting intent and the first round of ideas. It is
> the input for a later master plan (`grill-to-master`).

## Intention

The sibling repository `manifest-template` (the **coding template**) gives AI
agents durable context and a spec-driven (SDD) way of working in code
repositories.

This repository (the **workbench template**) is its counterpart for every
other kind of repository: operations, routine work, one-off projects, and
repos that build up a library of procedures over time.

## Final goal

A reusable, tool-agnostic template that, once applied to a non-coding repo,
gives agents:

- durable context about the work, the systems it touches, and the decisions
  behind it;
- a spec-driven way to plan work, in the spirit of the coding template;
- a way to learn procedures from the human, practise them safely, and then
  run them reliably, with autonomy that grows as trust is earned;
- clear limits on actions that cannot be undone or that reach the outside
  world.

It should share as much as possible with the coding template (personas,
rules, routing, sanitise skills, scripts) so the two do not drift apart.

## The kinds of work to support

The first examples of non-coding work:

1. **Never-ending routine** — the same flow is repeated every day.
2. **Learn, do once, finish** — the project learns and evolves so it can
   perform one task once, and then it ends.
3. **Learn flow after flow** — the project learns one flow, then another, then
   another. Any flow may be run at any time.

## Proposed direction: types of work, not types of repo

Do not split the template into repo types. Use one structure and give it
**types of work** instead. The three kinds above are mixes of the same three
building blocks (see below).

Why:

- Real repos move from one kind to another. A one-off project often becomes
  "we will need this every month". With fixed repo types, each such move
  would be a migration.
- One structure keeps the template smaller and easier to share with the
  coding template.

At most, the root `AGENTS.md` can carry one line saying what the workbench is
for.

## Core idea: flows are the source code

In the coding template, the code is the product and the manifest sits beside
it. In a workbench, **flows are the source code and the agent is what runs
them.** A flow is a step-by-step procedure written for an agent to follow, so
it really is a program.

With that view, most of the coding template maps across:

| Coding template | Workbench |
| --- | --- |
| Source code | **Flows**: procedures the agent can run |
| Running the program | A **run** of a flow |
| Tests | **Run checks**, plus **trial runs** where every outside action becomes a draft |
| CI logs and git history | **Run records** |
| ADR | Decision record: a policy, a vendor choice, and why |
| `reference/` (how the code is wired) | `reference/` (how systems, data sources, accounts, and people are set up) |
| PR review, merge gate | **Approval gates** on outside actions |
| `debug-agent` | Investigate a failed run or an exception |
| `wrap-up-plan` → reference doc | Promote a flow (draft → trusted); lessons from runs go back into the flow |

## Three building blocks

- **Mission** — a one-time outcome. It follows the same lifecycle as an epic
  in the coding template: initial → master → spec → plan → criteria → execute
  → wrap-up. The "implementation" is doing the work and producing outputs.
  When it is done, it is archived.
- **Flow** — a capability that can be repeated. Lifecycle: spec → draft →
  trial → trusted → retired. Each flow has a **trigger**: a schedule, an
  event, or on demand.
- **Run** — one execution of a flow. It records inputs, the steps ticked off,
  check results, deviations, and a short retro.

How the three kinds of work map onto these:

| Kind of work | Building blocks |
| --- | --- |
| Never-ending routine | One or more flows with a schedule trigger. Mostly runs. |
| Learn, do once, finish | One mission whose product is outputs. It may leave no flow behind. |
| Learn flow after flow | Missions whose product is flows. The library grows, and runs happen on demand. |

One question at grilling time chooses between a flow and a one-off outcome:
**"Will this happen again?"** If yes, the work produces a flow. If no, it
produces outputs.

## What is new compared with coding

1. **Authority and reversibility.** This matters most. Git makes coding
   mistakes reversible. Workbench actions send emails, pay invoices, and post
   to channels, and those cannot be undone. The template needs an authority
   rule: what the agent may do without asking, what needs approval, and what
   it must never do. Set it per flow, and per step where needed.
2. **An autonomy ladder.** This makes "learns" concrete. Each flow carries a
   level:
   - 0, shadow: the human does the work and the agent drafts the flow.
   - 1, assisted: every outside action needs approval.
   - 2, gated: only the named gates need approval.
   - 3, autonomous: the agent runs and reports exceptions.

   A flow moves up after a set number of clean runs and drops back after an
   incident.
3. **Run discipline.** During a run, the agent does not improvise or edit the
   flow. It logs deviations and proposes changes afterwards. This plays the
   role of the coding rule "do not change production code to make tests
   pass".
4. **State between runs.** Things like the last item processed, or items
   carried over from yesterday. Coding keeps this in the repo; a workbench
   needs its own place for it.
5. **Resumable runs.** A daily run that fails halfway must restart without
   sending anything twice. The coding template's `*.manager.md` checkpoint is
   the model to copy.
6. **Data sources.** Coding inputs live in the repo. Workbench inputs live in
   mailboxes, drives, SaaS tools, and connectors. The template needs an
   inventory: which system, how it is accessed, and whether access is read or
   write. Credentials are recorded by env-var name only.
7. **Sensitive data.** Run records will touch personal or financial data. The
   template needs a rule on what may be committed and what must be redacted
   or only pointed to. The same goes for binary outputs, since git handles
   spreadsheets badly.
8. **Unattended runs.** If a scheduled agent runs a flow at 07:00, nobody is
   there to approve anything. Unattended runs need an inbox or queue where
   they leave approvals for later.
9. **Cost.** Building a flow needs a strong model. Running a trusted flow can
   use a cheap one. This fits the coding template's `delegator` persona.

## First layout sketch

```text
<repo>/
├── AGENTS.md
├── .team_manifest/     # as in the coding template: adr, rules (+ authority.rule.md),
│                       # personas, guides, backlog
├── .local_manifest/    # as in the coding template: plans (missions and flow-building),
│                       # findings, learning, scratch, meta skills
├── flows/<flow>/       # the "source code": SKILL.md (status, trigger, autonomy),
│                       # checks.md, notes.md
├── runs/<flow>/        # YYYY-MM-DD.md run records
├── state/              # what carries over between runs
├── outputs/            # deliverables, or pointers to where they live
└── inbox.md            # approvals and handoffs left by unattended runs
```

Notes:

- Flows, runs, and outputs sit at the top level, where `src/` would be in a
  code repo. The manifest stays in the two dot-directories, so personas,
  routing, sanitise skills, and the sync scripts can be reused almost
  unchanged.
- If each flow folder holds a `SKILL.md`, the existing `sync-skill-links`
  script makes flows discoverable for free.
- Draft flows should probably not be linked, so an agent cannot pick one up
  and run it by accident.

## Sharing with the coding template

To be worked out later. First candidates:

- **Likely shared as-is or with light edits:** the `plain-speaker`,
  `manifester`, and `delegator` personas; the routing, terms, and
  manifest-structure rules; `findings/`, `learning/`, the backlog, and
  `scratch/`; the `sync-skill-links` scripts; the sanitise skills; `re-pitch`;
  `grill-to-master`; `manager`; `create-github-repo`; and the
  apply/sync/migrate template skills.
- **Needs adapting:** `reviewer` (review runs and flows, not code);
  `grill-to-spec` (add the "will this happen again?" fork); `debug-agent`
  (investigate a failed run); `plan-to-criteria` (run checks instead of
  tests); `implement-plan` (execute a mission, or build and trial a flow).
- **Coding only:** the `pr-*` skills, `review-changes`, and
  `example-add-module`.

Naming risk: if `adr/` is renamed to `decisions/` here, shared skills such as
`sanitise-adr` drift apart. A cheap way out is to keep the `adr/` folder name
and define it in the workbench terms as "decision record".

Decide early whether the two templates sync from a shared core, or whether
the workbench takes shared items from the coding template.

## Where to start (proposed order)

1. **Vocabulary first** (`terms.rule.md`): mission, flow, run, check, gate,
   trigger, autonomy level, source. Everything else gets named after these
   nouns.
2. **Lifecycle reference**, the workbench version of the coding template's
   `planning-flow.ref.md`. It covers the mission, flow, and run lifecycles and
   how they connect.
3. **Authority rule.**
4. **Layout** and an adapted `manifest-structure.rule.md`.
5. **Skills, last:**
   - `grill-to-spec`, extended with the "will this happen again?" fork;
   - a generic `run-flow`: load state → steps with checkpoints → checks → run
     record → retro;
   - `trial-run`;
   - `promote-flow`;
   - `review-runs`, to fold lessons from runs back into the flows.
6. **Pilot with real cases** before polishing.

## Open questions

1. **Pilot cases.** Which 2–3 real cases (ideally one of each kind of work)
   should the design be tested against?
2. **Who triggers runs?** Either a human in an IDE session ("do today's run")
   or unattended scheduled agents. Unattended runs make the inbox and gates
   essential.
3. **Team use.** Will several people run the same flows? If so, run records
   and state must be shared and tracked. In the coding template, plans are
   personal; in a workbench, yesterday's run record is the handover.
