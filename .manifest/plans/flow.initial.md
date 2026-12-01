# Flow System: Initial Idea

> **Status:** initial idea (updated 2026-12-01). Input for future grilling and planning of the flow format and `flow_`* skills.

## Core idea and scope

In a target repo built from `workbench-template`, **flows are the repeatable procedures** that do the real domain work. Meta-skills under `.manifest/skills/` operate the workbench itself using the `flow_`* prefix so they group cleanly in autocomplete:

- `flow_run` — execute a flow with consistent safety, confirmations, checks, and run records.
- `flow_capture` — turn a successful exploratory session into a clean, reusable flow.
- `flow_write` (and `flow_modify`, or combined into one skill — see open questions) — create a flow from a verbal description, or modify an existing flow from a prompt.

**Current focus:** Tasks that complete in one session (with optional carry-over state when broken up across sessions) and learning flows from exploratory sessions, rather than large multi-week epic migrations.

## Storage and naming

- Canonical path: `.manifest/flows/<flow>.flow.md`.
- Single file by default. Add an optional companion folder `.manifest/flows/<flow>/` only when a flow genuinely needs helper files (scripts, templates, queries, or extra checks — following the same helper-file pattern used by skills).
- Flows are **not** linked into `.agents/skills/`. The `.agents/skills/` discovery shim holds junctions (on Windows; relative symlinks on macOS/Linux) to `.manifest/skills/<skill>/` only.
- Why keep flows out of `.agents/skills/`:
  - Keeps the IDE `/` skill menu limited to workbench meta-skills.
  - Prevents ambient auto-invocation or raw execution that skips safety checks.
  - Avoids rebuilding the discovery shim whenever a flow is added, promoted, or retired.

## Flow lifecycle and execution modes

### Single `status` field (no separate autonomy ladder)

Keep lifecycle simple with **one** `status` **field** instead of a separate `0–3` autonomy ladder:

- `draft` — not operational; authoring and testing only.
- `trial` — supervised; all actions need human confirmation, and no irreversible real-world change is permitted.
- `production` — trusted; can act autonomously if the user explicitly permits it at the time of invocation (otherwise runs supervised).
- `retired` — archived; if the user explicitly wants to run it again, it falls back to supervised mode.

### Supervised vs. autonomous execution and human confirmation

- **Mode default and override:** Supervised vs. autonomous execution defaults from the flow's `status` above, and can be explicitly overridden by the user's invocation command.
- **Confirmations happen in chat** (no separate `outputs/review/` queue for normal interactive runs):
  - For **small, quick confirmations**, use `AskQuestion` (or a brief inline confirmation in tools without a picker).
  - For **proposed actions that require time to review** (such as a drafted email, multi-item external change, or complex payload), stop, present the proposed action clearly in chat, and wait for the user's next prompt to continue, revise, or cancel.

### Trigger, run records, and optional carry-over state

- **Trigger:** `on-demand`, `schedule`, or `event`.
- **Run records:** Each execution writes a dated record under `runs/<flow>/`.
- **Carry-over state is optional (stateless by default):** Only maintain carry-over state under `runs/<flow>/` when needed — specifically for multi-day sessions, operations whose volume is large enough to require chunking/breakdown, or when the user chooses to stop mid-run and continue later.

## Flow anatomy and detail level

Keep a lean required core so simple single-session flows stay short, plus optional sections only when needed:

- **YAML frontmatter:** `name`, `description` (one-line summary for picker/discovery), `status` (`draft` | `trial` | `production` | `retired`), `trigger`, and optional `state` (defaults to `none`).
- **Required body sections:**
  1. **Purpose & Manifest Sources:** Short summary of the outcome plus links to processed manifest docs (`.manifest/reference/*.ref.md`, `.manifest/decisions/*.decision.md`). Raw files in `library/` should be processed and documented in `.manifest/` before a flow uses them; source SOPs should be drawn from `.manifest/` rather than raw `library/` files whenever possible.
  2. **Inputs & Preconditions:** Per-run parameters, task data located in `inputs/` (or a flow/task subdirectory under `inputs/`), external sources, and quick pre-flight checks.
  3. **Steps & Gates:** Ordered steps with inline confirmation stops before external or irreversible actions, plus short pitfalls/guardrails learned during exploration.
  4. **Outputs:** Exact destination and naming pattern in `outputs/` (or an external system).
  5. **Checks:** Verifiable checks to confirm the run succeeded.
- **Optional body section:**
  6. **Carry-over State:** Exact state fields read/written in `runs/<flow>/` when the flow uses carry-over state.

**Detail level ("fresh-session stranger test"):** Write enough concrete detail that a faster/cheaper model in a brand-new chat with no memory of the exploration can execute the flow cleanly — exact tool/connector names, filters, `inputs/` paths (including subdirectories), helper script paths in `.manifest/flows/<flow>/`, confirmation gates, and checks — without copying system setup that already belongs in `.manifest/reference/`.

## Execution through `flow_run`

Flows are executed through the `flow_run` skill rather than run raw. `flow_run` acts as the common runtime wrapper so every flow gets consistent safety and discipline without duplicating boilerplate:

1. Read the flow's metadata (`status`, `trigger`, optional `state`) and the target repo's authority rules (when present). Determine supervised vs. autonomous mode from `status` plus any explicit override in the user's invocation.
2. Resolve per-run inputs (parameters, files in `inputs/` or a subdirectory of `inputs/`, external sources). Load carry-over state or resume a paused checkpoint from `runs/<flow>/` only if the flow uses carry-over state or is resuming a prior partial run.
3. Enforce status rules (`draft` testing only; `trial` supervised with no irreversible real-world changes; `production` autonomous only when explicitly permitted at invocation; `retired` back to supervised) and handle confirmations in chat (`AskQuestion` for quick confirms; stop and report the proposed action for anything needing review time).
4. Enforce **run discipline**: follow the flow as written without silently editing it mid-run; log deviations and propose flow improvements afterwards.
5. Run checks (if defined), update carry-over state (if used), and write the run record in `runs/<flow>/`.

### Flow selection mechanisms

Because flows are not linked into `.agents/skills/`, `flow_run` supports three selection mechanisms:

1. **Interactive picker:** Invoking `/flow_run` with no flow specified scans `.manifest/flows/*.flow.md` (and/or `routing.rule.md`), lists flows with their status, and opens a structured picker (`AskQuestion`, or a numbered list in tools without a picker).
2. `@` **mention:** `/flow_run @<flow>.flow.md`, using the IDE's `@` file autocomplete.
3. **Plain name or intent:** `/flow_run <name>` or a natural-language request matched via `routing.rule.md` and `.manifest/flows/*.flow.md` (confirming with the user if ambiguous).

## Learning from an exploratory session (`flow_capture` initial idea)

In a target repo, a user often explores how to perform a new task interactively with an agent first, and then wants the agent to turn that working process into a flow so future runs succeed cleanly.

### Model and context handling before capture

- **Use a strong model** (such as Carbon) to run `flow_capture`, since generalizing a messy exploration into a clean parameterized procedure is high-judgment synthesis.
- **Avoid conversation-only compaction when context fits:** Tool calls carry the exact mechanics (tool/connector names, working parameters, CLI flags, query syntax, file paths, and error messages that become guardrails). If the exploration fits comfortably in context, switch to the stronger model and run `flow_capture` directly without compacting first.
- **Capture-oriented summarization for bloated context:** When the session context is bloated (for example by large raw JSON, CSV, or PDF tool outputs), summarize/compact **in a capture-oriented way** before running `flow_capture`: preserve all exact tool/connector names, final working commands and parameters, file paths (`inputs/`, `outputs/`, `scratch/`, `library/`), errors/pitfalls hit, and user decisions, while stripping raw data payloads and abandoned detours.

### Capture steps (roughly proposed, not finalised)

1. **Check existing manifest files first:**
   - Read `.manifest/rules/routing.rule.md` and inspect existing `.manifest/flows/` and `.manifest/reference/` files before creating anything new.
   - Update an existing `.ref.md` rather than duplicating system facts, and ask whether to extend an existing flow if one already overlaps.
2. **Distill the clean path and graduate** `scratch/` **helpers:**
   - Review the session, tool calls, commands run, connectors touched, and files used across `library/`, `inputs/`, `outputs/`, and `scratch/`.
   - Extract the winning sequence, drop dead ends and retries, and turn real pitfalls discovered during exploration into short guardrails or checks.
   - Actively inspect `scratch/` for useful scripts, queries, or templates built during exploration and integrate them into the flow — either inline in `<flow>.flow.md` or as companion helper files under `.manifest/flows/<flow>/` (like skill helper files) — so the flow never depends on disposable `scratch/` files.
3. **Parameterize and scrub live session data:**
   - Separate constants from per-run inputs (dates, filenames, recipients, and task files placed in `inputs/` or a flow/task subdirectory under `inputs/`).
   - Identify carry-over state under `runs/<flow>/` only if the task genuinely needs multi-day, chunked-volume, or pause-and-resume support.
   - Scrub live session PII, customer records, and secrets into named parameters or placeholders — never copy live task data or secret values into `.manifest/`.
4. **Short gap-filling interview (lightweight, inferred defaults first):**
   - Show the inferred inputs, constants, and clean steps so the user confirms rather than re-explains.
   - Ask one concise batch of 2–5 focused questions (via `AskQuestion`) only for what the session cannot prove:
     - Whether ad-hoc choices made during exploration were one-offs, per-run inputs, or standing rules in the flow.
     - Which external or irreversible steps require human confirmation (and whether they are quick `AskQuestion` checks or stop-and-review pauses).
     - Trigger and cadence (`on-demand`, `schedule`, or `event`).
     - Success checks and starting status (`draft` or `trial`).
5. **Split knowledge into the right manifest homes:**
   - **Process** `library/` **sources into** `.manifest/` **first:** If the exploration relied on a raw SOP or manual in `library/`, extract its reusable facts into `.manifest/reference/*.ref.md` (linking back to `library/`) so the flow references processed manifest docs rather than raw `library/` files whenever possible.
   - Stable external system, connector, account, and env-var facts → `.manifest/reference/*.ref.md` (env-var names only, never secrets).
   - **Keep** `decisions/` **clean:** Only create `.manifest/decisions/NNNN-*.decision.md` (with user confirmation) when all three criteria in [`decisions/README.md`](../decisions/README.md) hold (hard to reverse, surprising without context, real trade-off). Routine rules specific to one procedure belong inside the flow itself.
   - Write `.manifest/flows/<flow>.flow.md` (plus `.manifest/flows/<flow>/` only if companion helpers are needed) and add one discovery row in `.manifest/rules/routing.rule.md`.
6. **Clean-room trial handoff:**
   - Present a concise summary of inputs, steps, confirmation gates, checks, helpers graduated from `scratch/`, and open assumptions.
   - Recommend running the captured flow once via `/flow_run` in `trial` mode inside a **brand-new chat** (with no memory of the exploratory session) to expose missing inputs or implicit assumptions before moving it to `production`.

## Authoring and modifying flows from prompts (`flow_write` / `flow_modify` initial idea)

Not every flow comes from an exploratory session. Users also need to:

- **Create a flow from a verbal description (**`flow_write`**):** Check existing flows and references via `routing.rule.md`, ensure any referenced `library/` SOP is processed into `.manifest/` first, run a brief gap-filling interview for inputs (`inputs/` or parameters), gates, outputs, and checks, write `<flow>.flow.md` (starting as `draft` or `trial`), and register it in `routing.rule.md`.
- **Modify an existing flow from a prompt (**`flow_modify` **or edit mode of** `flow_write`**):** Read the target `<flow>.flow.md` and its linked references, apply the requested change surgically without breaking unrelated steps, update `reference/` or helper files in `.manifest/flows/<flow>/` if affected, and summarize the changes for confirmation.

## Open questions for grilling/spec

- Should `flow_write` (create from verbal description) and `flow_modify` (update an existing flow from a prompt) be combined into a single skill (`flow_write`) or kept as two separate skills?
- Exact YAML frontmatter fields for `*.flow.md`.
- Exact file naming and structure for run records and optional carry-over state under `runs/<flow>/`.
- Exact rules for promoting a flow (`draft` → `trial` → `production`), demoting after an incident, and folding run retro lessons back into the flow.
- Whether `draft` flows can be selected in `/flow_run` with an explicit testing override or must move to `trial` first.
- If unattended scheduled runs are added later, how confirmations should be handled when no user is present in chat.
