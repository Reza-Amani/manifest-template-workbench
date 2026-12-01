# Flow System: Initial Idea

> **Status:** initial idea (2026-11-27). Input for future grilling and planning
> of the flow format, `run-flow`, and `capture-flow` skills.

## Core idea

In a target repo built from `workbench-template`, **flows are the repeatable
procedures** that do the real domain work. Meta-skills under `.manifest/skills/`
operate the workbench itself (`run-flow`, `capture-flow`, `promote-flow`,
`review-runs`, etc.).

## Storage and naming

- Canonical path: `.manifest/flows/<flow>.flow.md`.
- Single file by default. Nothing else sits under `.manifest/flows/` unless a
  flow genuinely needs companion files (templates, scripts, extra checks), in
  which case those live in an optional `.manifest/flows/<flow>/` folder.
- Flows are **not** linked into `.agents/skills/`. The `.agents/skills/`
  discovery shim holds junctions (on Windows; relative symlinks on macOS/Linux)
  to `.manifest/skills/<skill>/` only.
- Why keep flows out of `.agents/skills/`:
  - Keeps the IDE `/` skill menu limited to workbench meta-skills.
  - Prevents ambient auto-invocation or raw execution that skips safety checks.
  - Avoids rebuilding the discovery shim whenever a flow is added, promoted, or
    retired.

## Flow lifecycle and metadata

- **Status:** `draft` → `trial` → `trusted` → `retired`.
- **Autonomy level:** `0` shadow, `1` assisted, `2` gated, `3` autonomous.
- **Trigger:** `schedule`, `event`, or `on-demand`.
- **Gates & authority:** External or irreversible actions follow the target
  repo's authority rules and pause for human review in `outputs/review/` when
  gated or in trial mode.
- **Run records & state:** Each execution writes a dated record under
  `runs/<flow>/`, alongside any carry-over state for that flow.

## Execution through `run-flow`

Flows are executed through the `run-flow` skill rather than run raw. `run-flow`
acts as the common runtime wrapper so every flow gets consistent safety and
discipline without duplicating boilerplate:

1. Read the flow's metadata (`status`, `autonomy`, `trigger`) and the target
   repo's authority rules before acting.
2. Load carry-over state or resume an interrupted checkpoint from
   `runs/<flow>/` so runs do not repeat or double-send external actions.
3. Enforce `trial` mode (write drafts/approvals to `outputs/review/` instead of
   real external side effects) and any named approval gates.
4. Enforce **run discipline**: follow the flow as written without silently
   editing it mid-run; log deviations and propose flow improvements afterwards.
5. Run checks (if defined), update carry-over state, and write the run record in
   `runs/<flow>/`.

### Flow selection mechanisms

Because flows are not linked into `.agents/skills/`, `run-flow` supports three
selection mechanisms:

1. **Interactive picker:** Invoking `/run-flow` with no flow specified scans
   `.manifest/flows/*.flow.md` (and/or `routing.rule.md`), lists runnable flows
   with their status (`trial`, `trusted`), and opens a structured picker
   (`AskQuestion`, or a numbered list in tools without a picker).
2. **`@` mention:** `/run-flow @<flow>.flow.md`, using the IDE's `@` file
   autocomplete.
3. **Plain name or intent:** `/run-flow <name>` or a natural-language request
   matched via `routing.rule.md` and `.manifest/flows/*.flow.md` (confirming
   with the user if ambiguous).

## Learning from an exploratory session (`capture-flow` initial idea)

In a target repo, a user often explores how to perform a new task interactively
with an agent first, and then wants the agent to turn that working process into
a flow so future runs succeed cleanly.

Summarizing the raw chat transcript is not enough because exploration includes
dead ends, hardcoded one-off values, and unstated human judgment calls. The
proposed `capture-flow` skill follows five steps:

1. **Distill the clean path (strip exploration noise):**
   - Review the session, commands run, tools/connectors touched, and files used
     in `library/`, `inputs/`, `outputs/`, and `scratch/`.
   - Extract the actual winning sequence and drop false starts, retries, and
     debugging detours.
   - Turn real pitfalls and edge cases discovered during exploration into short
     guardrails or checks.
2. **Parameterize (separate constants from per-run inputs):**
   - Replace session-specific values (dates, filenames, one-off recipients) with
     explicit named inputs.
   - Identify anything that must carry over between runs under `runs/<flow>/`.
3. **Short gap-filling interview (3–5 focused questions):**
   Ask only what the session cannot prove:
   - Trigger and cadence (on demand, scheduled, or event-driven).
   - External or irreversible steps and which ones require an `outputs/review/`
     gate.
   - General rules behind any ad-hoc human decisions made during exploration.
   - Success checks (how to tell a run succeeded).
   - Starting status (`draft` by default, or ready for `trial`).
4. **Split knowledge into the right manifest homes:**
   - Stable external system, connector, account, and env-var facts →
     `.manifest/reference/*.ref.md` (env-var names only, never secrets).
   - Agreed policies or thresholds → `.manifest/decisions/*.decision.md` (with
     user confirmation).
   - The repeatable procedure itself → `.manifest/flows/<flow>.flow.md` (plus
     optional `.manifest/flows/<flow>/` only if companion files are needed).
   - Add one discovery row in `.manifest/rules/routing.rule.md`.
5. **Clean-room trial handoff:**
   - Present a concise summary of inputs, steps, gates, checks, and open
     assumptions.
   - Recommend running the captured flow once via `/run-flow` in `trial` mode
     inside a **brand-new chat** (with no memory of the exploratory session) to
     expose missing inputs or implicit assumptions before promoting it to
     `trusted`.

## Open questions for grilling/spec

- Exact YAML frontmatter fields for `*.flow.md`.
- Exact file naming and structure for run logs and carry-over state under
  `runs/<flow>/`.
- Exact rules for promoting a flow (`draft` → `trial` → `trusted`), demoting
  after an incident, and folding run retro lessons back into the flow.
- Whether `draft` flows can be selected in `/run-flow` with an explicit override
  or must move to `trial` first.
