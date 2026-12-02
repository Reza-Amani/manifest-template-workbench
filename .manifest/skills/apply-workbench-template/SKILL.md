---
name: apply-workbench-template
description: >-
  Bootstraps or upgrades a workbench manifest in a *target* repository using this workbench template as the source of truth. Works for both empty/semi-empty repos and existing repos with real content: explores existing files, interviews the user about the repo's goal, flows, systems, and limits, moves existing files into the new scaffolding (mostly `library/`), and creates a tailored `.manifest/` structure and discovery shim. Use when the user opens a target repo alongside this template in one workspace and asks to "apply the workbench template", "set up a workbench manifest", "scaffold .manifest for this repo", or "turn this repo into a workbench".
---

# Apply Workbench Template

This skill installs a working workbench manifest into **another repository** in the same workspace, using this template as the pattern. It handles both brand-new repos and existing repos full of documents or notes, producing real files tailored to the target repo instead of copying template examples.

**Persona:** Run this skill as the [`manifester`](../../personas/manifester.agent.md) — plain English, one fact in one place, correct placement and links, and no hard-wrapped Markdown prose.

## The Scenario

1. The user has their own repository (the **target repo**) open in a VS Code or Cursor workspace.
2. They add **this template repo** (`workbench-template`) as another folder in the same workspace.
3. They invoke this skill from the template repo.
4. The agent inspects the target repo, interviews the user for what files cannot reveal, moves approved existing files into the workbench layout, creates or upgrades `.manifest/` and top-level folders, and builds the `.agents/skills/` discovery shim.

## Inputs You Must Resolve First

- **Template repo (source):** the folder that contains this skill. This is the *pattern*, never the edit target.
- **Target repo (destination):** the other workspace folder where the workbench scaffolding is written.

If the workspace has exactly two folders, the one that is **not** this template is the target. If there are more than two folders, or it is ambiguous, **ask the user** which folder is the target before writing anything. If only this template folder is open, stop and tell the user to add their target repo to the workspace first.

> **Safety:** Never edit files in this template repo. Every create, move, edit, and script run in this skill targets the destination repo.

Unlike the coding template, a workbench has **one `.manifest/` tree** and no `solo` / `team` split. The agent creates the target folders directly and runs the target's `sync-skill-links` script to build the gitignored `.agents/skills/` shim.

## Procedure

Copy this checklist into your working notes and track progress:

```
Task progress:
- [ ] 1. Identify source (this template) and target repo
- [ ] 2. Read the template conventions and rules
- [ ] 3. Inspect the target repo and classify it (new/semi-empty vs. existing with content, and whether a manifest already exists)
- [ ] 4. If existing: study files, infer the goal, and prepare a file-disposition plan
- [ ] 5. Interview the user (tailored to new vs. existing repo) and confirm any file moves
- [ ] 6. Move or merge approved existing files into the new scaffolding without losing content
- [ ] 7. Create or upgrade the target manifest, top-level folders, and `.gitignore`
- [ ] 8. Build the discovery shim (`sync-skill-links`) and verify links, placement, and safety
- [ ] 9. Report a clear summary and next steps
```

### 1. Identify the Repos

Resolve source and target per **Inputs You Must Resolve First**. Confirm the target folder with the user if there is any doubt.

### 2. Learn the Template Structure

Read these template files so the output matches the workbench conventions exactly:

- [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md) — top-level folders, `.manifest/` folders, naming suffixes, placement rules, ignored paths, and folders left out on purpose.
- [`routing.rule.md`](../../rules/routing.rule.md) — single discovery map layout.
- [`terms.rule.md`](../../rules/terms.rule.md) — canonical workbench vocabulary.
- [`AGENTS.md`](../../../AGENTS.md) — root entry point shape.
- Folder guides: [`decisions/README.md`](../../decisions/README.md), [`reference/README.md`](../../reference/README.md), [`reference/setup.ref.md`](../../reference/setup.ref.md), [`flows/README.md`](../../flows/README.md), [`findings/README.md`](../../findings/README.md), [`library/README.md`](../../../library/README.md), [`inputs/README.md`](../../../inputs/README.md), [`outputs/README.md`](../../../outputs/README.md), [`runs/README.md`](../../../runs/README.md), and [`plans/backlog.plan.md`](../../plans/backlog.plan.md).

Never recreate coding-template folders left out of a workbench (`.team_manifest/`, `.local_manifest/`, `.manifest/AGENTS.md`, `adr/`, `learning/`, `actions/`, `guides/`, top-level `flows/`, `inbox/`, `state/`, or `.manifest/scratch/`).

### 3. Inspect and Classify the Target Repo

Scan the target repo's files (excluding `.git/`) and classify it into one of two paths:

- **Path A — New, empty, or semi-empty repo:** the repo is empty or holds only minimal boilerplate (such as a short `README.md`, `.gitignore`, or `LICENSE`) with no extensive valuable content.
- **Path B — Existing repo with real content:** the repo already holds documents, spreadsheets, PDFs, notes, scripts, deliverables, SOPs, agent prompts/rules (for example in `.github/`, `.cursor/`, `docs/`, or root `*.md`), or a partial/existing `.manifest/`.

Also note whether the target already has `.manifest/` or `AGENTS.md`:

- **No manifest yet:** build the full workbench scaffolding cleanly.
- **Partial or existing manifest:** upgrade in place. Keep good content, fill gaps, fix broken links or suffixes, and treat existing accepted decisions (`*.decision.md`) as authoritative — never silently rewrite a decision; only add or flag it.

### 4. Study an Existing Repo (Path B)

Before asking questions or moving anything, do a read-only survey of the target repo to understand:

- **Goal and domain:** what work this repo supports, who uses it, and whether it looks like a never-ending routine, a one-time mission, or a series of flows.
- **Available files and their role:** raw source files (PDFs, scans, images, diagrams, spreadsheets, contracts, exports, process manuals), finished deliverables, logs/state, scripts, and any existing agent instructions or markdown notes.
- **Systems, sources, accounts, and tools** mentioned in the files (record env-var names only; flag any accidental secrets or sensitive data immediately).
- **Vocabulary, settled policies, and repeatable procedures** already written down.
- **Open work or todos** that belong in `.manifest/plans/backlog.plan.md`.

Build a **proposed file-disposition plan** for every existing file or folder outside the workbench layout:

| What you found | Default recommendation |
| --- | --- |
| Source documents, PDFs, diagrams, process manuals, contracts, reference spreadsheets, or general reference notes brought from outside (lasting knowledge) | **Move to `library/`** (keep untouched as source material; extract reusable agent-ready facts into `.manifest/reference/*.ref.md` and link back) |
| Data files waiting to be processed for a current or upcoming task (customer lists, exports, batches) | **Move to `inputs/`** (its contents are gitignored, so moving drops them from git tracking; confirm with the user, and delete them when the task is done) |
| Finished deliverables or reports already produced | **Move to `outputs/`** (or keep in place if external tools depend on the path) |
| Existing execution logs or carry-over state | **Move to `runs/<flow>/`** (or flag for `runs/` placement once flow names are settled) |
| Existing agent mandates, authority limits, or data-handling rules (e.g. in `.cursor/`, `.github/`, or `docs/`) | **Move/merge into `.manifest/rules/<category>.rule.md`** |
| Settled policies, vendor/tool choices, thresholds, or cadences | **Capture in `.manifest/decisions/NNNN-short-title.decision.md`** |
| System, connector, account, or new-PC setup instructions | **Move/extract into `.manifest/reference/*.ref.md`** (or `reference/setup.ref.md`) |
| Step-by-step repeatable procedures written for agents | **Move to `.manifest/flows/<flow>.flow.md`** (if derived from a human SOP/PDF, keep the original in `library/` and link back) |
| Reusable agent meta-skills | **Move to `.manifest/skills/<skill>/SKILL.md`** |
| Role instructions | **Move to `.manifest/personas/<role>.agent.md`** |
| Roadmaps, task lists, or multi-session plans | **Move/seed into `.manifest/plans/`** (`backlog.plan.md` or mission plans) |
| Dated analyses or investigations | **Move to `.manifest/findings/YYYY-MM-DD-topic.md`** |
| Duplicate documents | **Merge** unique valid content into the canonical home and delete the duplicate |
| Temporary or obsolete files | **Delete** or move to `scratch/` (only with user approval) |

Never lose content: delete an existing file only after its useful content has been moved or merged into the new scaffolding, or the user explicitly approves deleting it.

### 5. Interview the User

Ask concise, focused questions for what the repo cannot tell you. Use a structured question tool (`AskQuestion`) when helpful, or short grouped questions in chat. Never ask for secret values.

**For Path A (new, empty, or semi-empty repo), ask:**

1. **Goal of the workbench:** in one or two sentences, what is this repo for?
2. **Types of work and flows (if known):** is this a recurring routine, a one-time mission, or a series of flows? Which flows or recurring procedures do you already expect to build (and roughly how they trigger — schedule, event, or on demand)? It is fine if you do not know yet.
3. **External systems and tools (if known):** which mailboxes, drives, SaaS tools, or CLIs will this workbench touch?
4. **Authority and sensitive data:** are there obvious boundaries right away (what the agent may do alone, what needs human approval, what it must never do), and should `runs/` be tracked in git or gitignored?
5. **Settled choices or vocabulary (optional):** any fixed policies, vendor choices, thresholds, or domain terms the agent should know from day one?

**For Path B (existing repo with real content), share what you found first, then ask:**

1. **Confirm your inferred goal** (offer a one-sentence draft so the user can confirm or tweak it).
2. **Confirm the proposed file moves / merges / deletions** from step 4 — show a clear table of source path → proposed destination (mostly `library/` for raw content, or `.manifest/...` for instructions/knowledge) and reason. If the user disagrees with moving a file, keep it where it is and note it instead.
3. **Fill the gaps files could not answer:** planned or known flows (if not obvious from the repo), external systems or credentials (env-var names only), authority limits and approval gates, sensitive-data rules and whether `runs/` should be tracked or gitignored, and any unwritten decisions or domain terms.

Keep the interview brief; offer sensible defaults inferred from the repo so the user can just confirm.

### 6. Move and Merge Approved Existing Files (Path B)

Once the user approves the disposition plan:

- Create destination folders as needed and move files cleanly (prefer `git mv` when the target is a git repo and the file is tracked, so git history is preserved).
- Keep originals moved into `library/` untouched — do not rewrite them to look like manifest files. Extract agent-ready facts into `.manifest/reference/*.ref.md` with a link back to the original in `library/`.
- Merge duplicates into their single canonical home before removing the redundant copy, and repair any links that pointed to moved files.
- Never silently rewrite existing accepted decisions (`*.decision.md`), `library/` originals, or `runs/` records.
- If you discover accidental secret values or personal/financial data inside files being moved into `.manifest/`, do **not** copy them into `.manifest/` — record credentials by env-var name only, point to sensitive files where they belong, and alert the user.

### 7. Create or Upgrade the Target Manifest

Write into the **target** repo, following [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md) and keeping Markdown prose unwrapped.

**Always produce (required core):**

- `AGENTS.md` — based on the template's [`AGENTS.md`](../../../AGENTS.md), replacing the placeholder quote with the target's real one-sentence purpose. Keep any valid existing target mandates.
- `README.md` — if missing or empty, write a short human overview (purpose, layout, how to get started). If the target already has a real `README.md`, preserve its content and only add or update a brief pointer to the workbench structure if helpful.
- `.gitignore` — ensure `.agents/`, `scratch/`, and `inputs/*` (with `!inputs/README.md`) are ignored (never ignore `.manifest/`). Merge cleanly with any existing `.gitignore` entries; add `runs/` if the user decided to gitignore run records, and add `.env` / `.env.*` / Office lock rules if starting fresh.
- `.vscode/extensions.json` — copy or merge from the template's [`.vscode/extensions.json`](../../../.vscode/extensions.json) without dropping target extensions.
- Top-level area READMEs — copy [`library/README.md`](../../../library/README.md), [`inputs/README.md`](../../../inputs/README.md), [`outputs/README.md`](../../../outputs/README.md), and [`runs/README.md`](../../../runs/README.md) if missing (do not overwrite tailored ones). Do not create on-demand folders (`outputs/review/`, `.manifest/plans/archive/`) until they have real files, and do not add empty placeholder files.
- `.manifest/rules/manifest-structure.rule.md` — copy from the template's [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md).
- `.manifest/rules/routing.rule.md` — write a real discovery map pointing only to files that actually exist in the target repo. Remove template-only rows (such as `apply-workbench-template`, `sync-workbench-template`, `create-github-repo`, and `plans/flow.initial.md`).
- `.manifest/rules/terms.rule.md` — keep the workbench layout and work-concept terms (`manifest`, `discovery shim`, `library`, `raw inputs` / `inputs folder`, `mission`, `flow`, `run`, `gate`, `trigger`, `status`) and add the target's real domain terms. Remove the template-authoring terms (`workbench-template`, `coding-template`, `target repo`) unless the target needs them.
- Folder READMEs — copy [`decisions/README.md`](../../decisions/README.md), [`reference/README.md`](../../reference/README.md), [`flows/README.md`](../../flows/README.md), and [`findings/README.md`](../../findings/README.md) if missing.
- `.manifest/reference/setup.ref.md` — fill with the target's real prerequisites, tools, connectors, env-var names (never secret values), verify checks, and the discovery-shim commands. Remove the template placeholder quote; where details are not known yet, keep a brief clearly marked `_(to be filled in)_` note rather than inventing fake tools.
- `.manifest/personas/` — copy `manifester.agent.md`, `plain-speaker.agent.md`, and `delegator.agent.md` from the template (plus any target-specific persona the user asked for).
- `.manifest/skills/` — copy the **target-usable** workbench meta-skills from this template (such as `flow-run`, `flow-capture`, `flow-write`, `manifest-capture`, `re-pitch`, `sanitise-manifest`, `sanitise-decision`, `sanitise-ref`, and any other runtime/workflow meta-skills present in the template). Preserve any existing target skills. **Never copy template-side workspace tools** (`apply-workbench-template`, `sync-workbench-template`, `create-github-repo`) into the target.
- `.manifest/scripts/sync-skill-links.ps1` and `.manifest/scripts/sync-skill-links.sh` — copy both verbatim from the template.
- `.manifest/plans/backlog.plan.md` — write a real backlog for the target repo with its purpose, active context, and any immediate tasks or flows the user wants to build (never leave template `_(example)_` items).

**Produce as the target warrants (real content only, never template examples):**

- `.manifest/rules/authority.rule.md` — create when the user gives real authority boundaries (what the agent may do alone, what needs approval gates, what it must never do), and add a row in `routing.rule.md`.
- `.manifest/rules/data-handling.rule.md` — create when the user gives real sensitive-data, redaction, binary-output, or `runs/` tracking rules, and add a row in `routing.rule.md`.
- `.manifest/decisions/NNNN-short-title.decision.md` — write one per real settled choice (starting at `0001` or continuing existing numbering), and list each in `routing.rule.md`.
- `.manifest/reference/<topic>.ref.md` — document real systems, connectors, accounts, people, or extracted facts from `library/` (linking back to `library/`), and list each in `routing.rule.md`.
- `.manifest/flows/<flow>.flow.md` — create only when an existing repeatable procedure is being migrated or the user provided concrete steps (start at `draft` status and link to any source doc in `library/`). If the user only named flow ideas they want to build later, list those in `.manifest/plans/backlog.plan.md` instead of writing empty flows.
- `.manifest/plans/` — include only real target missions or plans. **Never** copy the template's own design notes (such as `plans/flow.initial.md`) into the target.

**Never copy template-only files into the target:**
- `apply-workbench-template`, `sync-workbench-template`, `create-github-repo`
- This template's `README.md`, `plans/flow.initial.md`, `sibling-templates.code-workspace`, or `LICENSE` (unless the user explicitly asks for a license)

### 8. Build the Discovery Shim and Verify

From the **target repo root**, run the shim script so IDEs and agent tools discover the target's skills:

- Windows: `.\.manifest\scripts\sync-skill-links.ps1`
- macOS/Linux: `bash .manifest/scripts/sync-skill-links.sh`

Then verify:

- Every skill in `.manifest/skills/<name>/SKILL.md` appears at `.agents/skills/<name>/SKILL.md` with no warnings, and **no flow** is linked under `.agents/skills/`.
- All internal relative links in `AGENTS.md`, `routing.rule.md`, and created/edited manifest files resolve.
- Every file sits in the right folder with the right suffix from `manifest-structure.rule.md`.
- No template-only files, template-authoring placeholders, or example text leaked into the target.
- `.gitignore` ignores `.agents/` and `scratch/` and does **not** ignore `.manifest/`.
- No secret values or copied personal/financial data were written into `.manifest/`.
- Existing accepted decisions, `library/` originals, and `runs/` records were preserved intact.

### 9. Report a Summary

Give the user a concise closing summary:

- Target path and path taken (new/semi-empty vs. existing repo, create vs. upgrade).
- Files created, updated, moved, merged, or deleted.
- Decisions, rules, references, flows, and backlog items seeded.
- Anything left as `_(to be filled in)_` or flagged for human review (for example, `authority.rule.md` or `data-handling.rule.md` if still to be defined, or sensitive files found in the repo).
- Reminder to run `sync-skill-links` on any other machine after cloning (pointing to the target's `.manifest/reference/setup.ref.md`) and to restart or reload the editor if newly linked skills do not appear immediately.

## Decision Tree

```
Workspace folders?
├─ Only this template open ............... STOP: ask user to add target repo
├─ Exactly two ........................... target = the other folder
└─ More than two / ambiguous ............. ASK which folder is the target

Target repo state?
├─ New, empty, or semi-empty (Path A) .... ASK about goal, flows (if known), systems, limits
└─ Existing with content (Path B) ........ READ repo → build move plan → ASK to confirm goal, moves, and gaps
    └─ Has existing .manifest/?
        ├─ No ............................ CREATE manifest + move approved files + run sync-skill-links
        └─ Yes ........................... UPGRADE in place (preserve decisions/records) + move approved files + run sync-skill-links
```

## Completion Checks

- Target has `AGENTS.md`, `.gitignore` (with `.agents/`, `scratch/`, and `inputs/*`), `library/README.md`, `inputs/README.md`, `outputs/README.md`, `runs/README.md`, `.manifest/rules/manifest-structure.rule.md`, `.manifest/rules/routing.rule.md`, `.manifest/rules/terms.rule.md`, `.manifest/reference/setup.ref.md`, `.manifest/plans/backlog.plan.md`, `.manifest/scripts/sync-skill-links.*`, core personas, and target-usable meta-skills.
- Every substantive file reflects the target's real goal and content; no template-only skills, design notes, or example items leaked in.
- Existing files were moved only with user approval (mostly to `library/` or matching `.manifest/` homes) and no valuable content was lost.
- `.agents/skills/` shim was built with `sync-skill-links` and verified.
- Summary lists changes, open items, and next steps.
