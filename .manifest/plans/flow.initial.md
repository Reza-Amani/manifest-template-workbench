# Flow System: Initial Idea

> **Status:** initial idea (updated 2026-12-02). Input for future grilling and planning of the flow format and the `flow-*` skills.

## Core idea and scope

In a target repo built from `workbench-template`, **flows are the repeatable procedures** that do the real domain work. Meta-skills under `.manifest/skills/` operate the workbench itself using the `flow-*` prefix so they group cleanly in autocomplete. The set is [`flow-run`](../skills/flow-run/SKILL.md), `flow-capture`, and [`flow-write`](../skills/flow-write/SKILL.md).

- [`flow-run`](../skills/flow-run/SKILL.md) — execute a flow with consistent safety, confirmations, checks, and live resumable run records.
- `flow-capture` — create a flow from the steps the user and agent followed in the current session, or change an existing flow by learning from that session.
- [`flow-write`](../skills/flow-write/SKILL.md) — create a flow from a verbal description, or change an existing flow from a prompt.

**Current focus:** Tasks that complete in one session (with optional carry-over state when broken up across sessions) and learning or updating flows from the steps followed in that session, rather than large multi-week epic migrations.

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

- `draft` — authoring; `flow-run` warns the user, flags clear risks, and asks permission before running (runs supervised if permitted).
- `trial` — supervised; all actions need human confirmation, and no irreversible real-world change is permitted.
- `production` — trusted; runs supervised by default, and when the user explicitly permits autonomous mode at invocation it skips flow-level `gate` stops (stopping only for `authority.rule.md` limits or unexpected errors).
- `retired` — archived; if the user confirms running it again, it falls back to supervised mode.

### Supervised vs. autonomous execution and human confirmation

- **Mode default and override:** Supervised vs. autonomous execution defaults from the flow's `status` above, and can be explicitly overridden by the user's invocation command.
- **Confirmations happen in chat** (no separate `outputs/review/` queue for normal interactive runs):
  - For **small, quick confirmations**, use `AskQuestion` (or a brief inline confirmation in tools without a picker).
  - For **proposed actions that require time to review** (such as a drafted email, multi-item external change, or complex payload), stop, present the proposed action clearly in chat, and wait for the user's next prompt to continue, revise, or cancel.

### Trigger, run records, and optional carry-over state

- **Trigger:** `on-demand`, `schedule`, or `event`.
- **Run records:** Each execution creates `runs/<flow>/YYYY-MM-DD-HHmm.run.md` at start (`status: in-progress`) and ticks steps off live so one file serves as both the resume checkpoint and the final run record.
- **Carry-over state is optional (stateless by default):** Only maintain carry-over state under `runs/<flow>/` when needed — specifically for multi-day sessions, operations whose volume is large enough to require chunking/breakdown, or when the user chooses to stop mid-run and continue later.

## Flow anatomy and detail level

Keep a lean required core so simple single-session flows stay short, plus optional sections only when needed (the canonical markdown template lives in [`flows/README.md`](../flows/README.md)):

- **YAML frontmatter:** `name`, `description` (one-line summary for picker/discovery), `status` (`draft` | `trial` | `production` | `retired`), `trigger`, and optional `state` (defaults to `none`). There is no split between internal and external state: even when state data live in an external system, `runs/<flow>/` holds the pointer to them and is treated as internal state.
- **Required body sections:**
  1. **Purpose & Manifest Sources:** Short summary of the outcome plus links to processed manifest docs (`.manifest/reference/*.ref.md`, `.manifest/decisions/*.decision.md`). Raw files in `library/` should be processed and documented in `.manifest/` before a flow uses them; source SOPs should be drawn from `.manifest/` rather than raw `library/` files whenever possible.
  2. **Inputs & Preconditions:** Per-run parameters, task data located in `inputs/` (or a flow/task subdirectory under `inputs/`), external sources, quick pre-flight checks, and the exact schedule or event note when `trigger` is `schedule` or `event`.
  3. **Steps & Gates:** Ordered steps with inline confirmation stops before external or irreversible actions, inline failure rules on risky steps (skip the item and log it vs stop the run), plus short pitfalls/guardrails learned during exploration.
  4. **Outputs:** Exact destination and naming pattern in `outputs/` (or an external system).
  5. **Checks:** Verifiable checks to confirm the run succeeded.
- **Optional body section:**
  6. **Carry-over State:** Exact state file (or pointer file) and fields read/written in `runs/<flow>/` when the flow uses carry-over state.

**Detail level ("fresh-session stranger test"):** Write enough concrete detail that a faster/cheaper model in a brand-new chat with no memory of the exploration can execute the flow cleanly — exact tool/connector names, filters, `inputs/` paths (including subdirectories), helper script paths in `.manifest/flows/<flow>/`, confirmation gates, failure handling, and checks — without copying system setup that already belongs in `.manifest/reference/`.

## Execution through `flow-run`

Flows are executed through [`flow-run`](../skills/flow-run/SKILL.md) rather than run raw. `flow-run` acts as the common runtime wrapper so every flow gets consistent safety and discipline without duplicating boilerplate:

1. Read the flow's metadata (`status`, `trigger`, optional `state`) and the target repo's authority rules (when present). Determine supervised vs. autonomous mode from `status` plus any explicit override in the user's invocation.
2. Resolve per-run inputs (parameters, files in `inputs/` or a subdirectory of `inputs/`, external sources). Check `runs/<flow>/` for any unfinished (`in-progress` or `paused`) `*.run.md` to resume, and load carry-over state if the flow uses it.
3. Enforce status rules (`draft` warns, flags risks, and confirms before running supervised; `trial` supervised with no irreversible real-world changes; `production` autonomous only when explicitly permitted at invocation, skipping flow-level gates while keeping `authority.rule.md` limits; `retired` confirms and falls back to supervised) and handle confirmations in chat (`AskQuestion` for quick confirms; stop and report the proposed action for anything needing review time).
4. Start (or resume) `runs/<flow>/YYYY-MM-DD-HHmm.run.md` and tick steps live — immediately after any outside action — while enforcing **run discipline**: follow the flow as written without silently editing it mid-run; log deviations and propose flow improvements afterwards.
5. Run checks, update carry-over state (if used), finalise the run record (`status`, `finished`, retro), clean `scratch/`, and offer plausible post-run options for `inputs/` files (leave untouched, delete, archive, etc.).

### Flow selection mechanisms

Because flows are not linked into `.agents/skills/`, `flow-run` supports three selection mechanisms:

1. **Interactive picker:** Invoking `/flow-run` with no flow specified scans `.manifest/flows/*.flow.md` (and/or `routing.rule.md`), lists flows with their status, and opens a structured picker (`AskQuestion`, or a numbered list in tools without a picker).
2. `@` **mention:** `/flow-run @<flow>.flow.md`, using the IDE's `@` file autocomplete.
3. **Plain name or intent:** `/flow-run <name>` or a natural-language request matched via `routing.rule.md` and `.manifest/flows/*.flow.md` (confirming with the user if ambiguous).

## Learning from a session (`flow-capture` initial idea)

`flow-capture` is one skill with two modes, the session-evidence counterpart of [`flow-write`](../skills/flow-write/SKILL.md). `flow-write` works from a verbal prompt. `flow-capture` works from the steps the user and agent actually followed in the current session. It checks existing flows and references via `routing.rule.md` before it writes anything.

- **Create:** The session worked out a procedure that is not yet a flow. Distill those steps into a new `<flow>.flow.md`.
- **Change:** The session ran or improved a procedure that already has a flow — the user names it, or the session clearly followed it. Read that flow and fold in what the session taught (corrected steps, new pitfalls, better parameters, graduated helpers) without rewriting unrelated steps.

In a target repo, a user often explores how to perform a task interactively with an agent first, and then wants the agent to turn that working process into a flow so future runs succeed cleanly. The same kind of session is how an existing flow gets better: after a run, or after further exploration, `flow-capture` learns from what actually happened and updates the flow.

### Model and context handling before capture

- **Use a strong model** (such as Carbon) to run `flow-capture`, since turning a messy session into a clean parameterized procedure — or judging which session lessons belong in an existing flow — is high-judgment synthesis.
- **Avoid conversation-only compaction when context fits:** Tool calls carry the exact mechanics (tool/connector names, working parameters, CLI flags, query syntax, file paths, and error messages that become guardrails). If the session fits comfortably in context, switch to the stronger model and run `flow-capture` directly without compacting first.
- **Capture-oriented summarization for bloated context:** When the session context is bloated (for example by large raw JSON, CSV, or PDF tool outputs), summarize/compact **in a capture-oriented way** before running `flow-capture`: preserve all exact tool/connector names, final working commands and parameters, file paths (`inputs/`, `outputs/`, `scratch/`, `library/`), errors/pitfalls hit, user decisions, and (when changing a flow) where the session diverged from the written steps, while stripping raw data payloads and abandoned detours.

### Capture steps (roughly proposed, not finalised)

1. **Check existing manifest files first, and choose the mode:**
   - Read `.manifest/rules/routing.rule.md` and inspect existing `.manifest/flows/` and `.manifest/reference/` files before writing anything.
   - Update an existing `.ref.md` rather than duplicating system facts.
   - **Create** when the session's procedure has no flow yet. **Change** when the user names an existing flow, or when the session clearly followed one. If an existing flow overlaps and the target is ambiguous, ask which mode to use before writing.
2. **Distill the session and graduate** `scratch/` **helpers:**
   - Review the session, tool calls, commands run, connectors touched, and files used across `library/`, `inputs/`, `outputs/`, and `scratch/`.
   - Extract the winning sequence, drop dead ends and retries, and turn real pitfalls discovered during the session into short guardrails or checks.
   - When changing a flow, treat the written steps as the baseline and apply only the session lessons that should change them: a step that failed as written, a workaround that should become the step, a pitfall the flow does not mention, or a check the session showed was missing.
   - Actively inspect `scratch/` for useful scripts, queries, or templates built during the session and integrate them into the flow — either inline in `<flow>.flow.md` or as companion helper files under `.manifest/flows/<flow>/` (like skill helper files) — so the flow never depends on disposable `scratch/` files.
3. **Parameterize and scrub live session data:**
   - Separate constants from per-run inputs (dates, filenames, recipients, and task files placed in `inputs/` or a flow/task subdirectory under `inputs/`).
   - Identify carry-over state under `runs/<flow>/` only if the task genuinely needs multi-day, chunked-volume, or pause-and-resume support.
   - Scrub live session PII, customer records, and secrets into named parameters or placeholders — never copy live task data or secret values into `.manifest/`.
4. **Short gap-filling interview (lightweight, inferred defaults first):**
   - Show the inferred inputs, constants, and clean steps so the user confirms rather than re-explains. When changing a flow, show the proposed edits against the written steps.
   - Ask one concise batch of 2–5 focused questions (via `AskQuestion`) only for what the session cannot prove:
     - Whether ad-hoc choices made during the session were one-offs, per-run inputs, or standing rules in the flow.
     - Which external or irreversible steps require human confirmation (and whether they are quick `AskQuestion` checks or stop-and-review pauses).
     - When creating a flow: trigger and cadence (`on-demand`, `schedule`, or `event`), success checks, and starting status (`draft` or `trial`).
     - When changing a flow: which deviations from the written steps are standing updates, one-offs, or per-run inputs, and which new gates or checks the session showed were needed. Leave trigger and status as they are unless the session gave a reason to change them.
5. **Split knowledge into the right manifest homes:**
   - **Process** `library/` **sources into** `.manifest/` **first:** If the exploration relied on a raw SOP or manual in `library/`, extract its reusable facts into `.manifest/reference/*.ref.md` (linking back to `library/`) so the flow references processed manifest docs rather than raw `library/` files whenever possible.
   - Stable external system, connector, account, and env-var facts → `.manifest/reference/*.ref.md` (env-var names only, never secrets).
   - **Keep** `decisions/` **clean:** Only create `.manifest/decisions/NNNN-*.decision.md` (with user confirmation) when all three criteria in [`decisions/README.md`](../decisions/README.md) hold (hard to reverse, surprising without context, real trade-off). Routine rules specific to one procedure belong inside the flow itself.
   - **Create:** Write `.manifest/flows/<flow>.flow.md` (plus `.manifest/flows/<flow>/` only if companion helpers are needed) and add one discovery row in `.manifest/rules/routing.rule.md`.
   - **Change:** Edit the existing `<flow>.flow.md` surgically. Update linked `reference/` docs and helper files in `.manifest/flows/<flow>/` when the session changed them. Do not add a second routing row. Summarize what changed and what stayed as written.
6. **Clean-room trial handoff:**
   - Present a concise summary of inputs, steps, confirmation gates, checks, helpers graduated from `scratch/`, and open assumptions. When changing a flow, summarize the diff against the previous flow and leave unchanged steps out of that summary.
   - For a new flow, or for a change that touches steps, gates, or checks, recommend running the flow once via `/flow-run` in `trial` mode (supervised, if it is already `production`) inside a **brand-new chat** with no memory of this session, to expose missing inputs or implicit assumptions. For a small local edit, a summary the user confirms is enough.

## Authoring and changing flows from a prompt (`flow-write`)

[`flow-write`](../skills/flow-write/SKILL.md) is one skill with two modes, the prompt counterpart of `flow-capture`. It checks existing flows and references via `routing.rule.md` before it writes anything, and follows the canonical template in [`flows/README.md`](../flows/README.md).

- **Create:** The user describes the procedure. Ensure any referenced `library/` SOP is processed into `.manifest/` first, run a brief gap-filling interview for inputs (`inputs/` or parameters), gates, inline failure handling, outputs, and checks, write `<flow>.flow.md` (starting as `draft` or `trial`), and register it in `routing.rule.md`.
- **Change:** The user names an existing flow and the change they want. Read the target `<flow>.flow.md` and its linked references, apply the change surgically without breaking unrelated steps (keeping existing `status` and `trigger` unless asked to change them), update `reference/` or helper files in `.manifest/flows/<flow>/` if affected, and summarize the changes for confirmation.

## Open questions for grilling/spec

- Exact YAML frontmatter fields for `*.flow.md` (if any additions beyond `name`, `description`, `status`, `trigger`, and optional `state` are needed).
- Exact rules for promoting a flow (`draft` → `trial` → `production`) and demoting after an incident. Folding a session's lessons back into an existing flow is `flow-capture`'s change mode.
- If unattended scheduled runs are added later, how confirmations should be handled when no user is present in chat.
