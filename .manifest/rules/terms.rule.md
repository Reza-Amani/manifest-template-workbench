# Project Terms

Canonical vocabulary for this template and for target repos built from it. Use
one name for one concept across rules, decisions, references, flows, skills, and
agent output.

> **How to use this file:** Keep each definition to a line or two. Target repos
> keep the template terms that apply and add their own domain terms below.

## Template and repository roles

- **workbench-template** (or **workbench**) — this template repository
  (`manifest-template-workbench`), providing the scaffolding and common manifest
  files for non-coding operational repositories.
- **coding-template** — the sibling template repository (`manifest-template`)
  for software and coding repositories.
- **target repo** — any repository that inherits from or applies
  `workbench-template` for its own real work and domain rules.

## Manifest layout

- **manifest** — the tracked files under `.manifest/`.
- **discovery shim** — the gitignored `.agents/skills/` directory holding one
  junction (on Windows; relative symlink on macOS/Linux) per discoverable skill
  so IDEs and agent tools can find them, built by
  `.manifest/scripts/sync-skill-links.ps1` / `.sh`.
- **library** — the top-level `library/` folder: original files people bring in that carry lasting knowledge, not yet absorbed into the manifest. Use the word only for this folder.
- **inputs** — the top-level `inputs/` folder: short-lived data to process for a current or upcoming task; its contents are gitignored and deleted when the task is done.

## Workbench work concepts

- **mission** — a one-time outcome that follows the planning lifecycle and is
  archived when complete.
- **flow** — a repeatable step-by-step procedure stored at
  `.manifest/flows/<flow>.flow.md` that an agent executes through `flow_run`.
- **run** — one execution of a flow, recorded under `runs/<flow>/` along with
  any carry-over state for that flow.
- **check** — a verification step used to judge whether a run succeeded.
- **gate** — a named confirmation stop before an outside or irreversible action, answered in chat.
- **trigger** — what starts a flow: a schedule, an event, or on demand.
- **status** — how a flow is allowed to run: `draft` (testing only), `trial` (supervised; no irreversible real-world change), `production` (autonomous only when the user permits it at invocation), `retired` (archived; supervised if run again).
- **source** — an external system, mailbox, drive, or data store that a target
  repo reads from or writes to.

---

_Target repos: add domain-specific terms below._
