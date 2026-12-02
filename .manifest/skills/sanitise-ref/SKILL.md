---
name: sanitise-ref
description: "Critically review and sanitise (sanitize) a single user-specified reference doc (*.ref.md) with an open mind: check against decisions (violations), the systems and sources it describes (drifts and important omissions), other manifest files (duplications and conflicts), and placement (wrong file, mixed irrelevant content, unnecessary topic splits); demonstrate each problem with fix options; and apply approved edits following manifester standards. Use when asked to review, audit, verify, clean up, or sanitise a specific reference file."
---

# Sanitise Ref

Critically review one reference document (`*.ref.md`) chosen by the user, demonstrate every finding with concrete options, and apply the approved changes cleanly.

## Mindset: Treat the Reference Doc as Unverified Notes

While this skill runs, **do not assume the reference doc is right.**

- Read the target `*.ref.md` with an open, critical mind. Question every claim, system name, account, access level, env-var name, path, and step in it.
- Follow manifest authority: **decisions govern intended choices** (decisions > reference notes), and **the systems themselves establish current mechanics** (what a source, connector, or account actually does today).
- If the ref doc disagrees with a decision or with how a system actually works, flag the mismatch plainly. If a flow or current practice appears to break an accepted decision, report that gap honestly rather than hiding it or changing the decision.

## Inputs and Scope

- **Target ref file:** the `*.ref.md` file, path, or title given by the user. If none is given or several files match (including across repositories in a workspace), ask the user to pick one before reviewing.
- **Read context narrowly:** before auditing, read the target repo's root `AGENTS.md`, [`routing.rule.md`](../../rules/routing.rule.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), and the [`manifester`](../../personas/manifester.agent.md) persona.
- **No edits before approval:** do not edit any file until the user chooses what to do. Never edit `library/` originals, run records in `runs/`, or `outputs/`.
- **Read-only verification:** never write to an outside system, send anything, or change an account to check a claim. Follow the target's authority rule; if a check would need more than read access, list the claim as unverified instead.

## Procedure

### 1. Audit Against Decisions (Violations)

Find decisions relevant to the ref doc's domain using routing and `.manifest/decisions/` listings. Read only the relevant decisions and check for:

- **Direct violations:** guidance, setup, access levels, or defaults in the ref doc that contradict an accepted decision.
- **Silent overrides:** wording that softens, reinterprets, or adds exceptions to a decision without authority.
- **Practice-vs-decision gaps:** places where the ref doc accurately describes current practice that appears to diverge from an accepted decision. Distinguish a wrong ref doc from a real gap.

### 2. Audit Against the Systems It Describes (Drifts and Important Omissions)

Verify concrete claims and look for high-value gaps using the evidence available:

- the `library/` originals the ref doc was extracted from;
- flows that rely on the ref doc, and recent run records under `runs/` (deviations and failures often show drift);
- scripts and config in the repo;
- read-only checks against the source itself, when access exists and the authority rule allows.

Look for:

- **Stale mechanics:** outdated system names, URLs, folders, mailboxes, accounts, owners or contacts, access levels (read vs. write), env-var names, or setup steps.
- **Drift from the original:** facts that no longer match the `library/` original, or an original that is itself out of date.
- **Wrong behaviour:** steps, limits, caveats, or edge cases that no longer match how the system actually behaves.
- **Important omissions:** facts that genuinely matter for running or fixing flows and are missing (for example, rate limits, cut-off times, approval paths, failure modes, or a new connector). Skip trivial or self-evident detail so the ref doc stays concise.
- **Sensitive content:** secret values (record credentials by env-var name only), or personal or financial data that should be pointed to rather than copied. Follow the target's data-handling rule when present.
- **Unverifiable claims:** statements about outside systems that cannot be checked from here; note them as unverified rather than guessing.

Cite the exact files, run records, or read-only checks you used as evidence.

### 3. Audit Against Other Manifest Files (Duplications and Conflicts)

Check routing and related manifest files in the same domain (other `reference/*.ref.md`, `rules/`, `decisions/`, `flows/`, `skills/`). Look for:

- **Duplications:** facts, rules, canonical terms, or procedure steps copied from another manifest file that already owns them.
- **Conflicts:** statements that disagree with `terms.rule.md`, another reference doc, a rule, a flow, or a skill.

### 4. Audit Placement and Structure (Incorrect Placing)

Check whether every part of the file belongs in this `*.ref.md`:

- **Wrong document type or folder:** content that does not belong in `reference/` at all:

| Non-reference content found | Best manifest home |
| --- | --- |
| Durable policies, vendor or tool choices, thresholds | `.manifest/decisions/*.decision.md` (only with explicit user approval) |
| Workbench-wide laws (such as authority limits or data handling) or canonical terms | `.manifest/rules/<category>.rule.md` |
| Steps of a repeatable domain procedure (unless explicitly marked as a non-automated or reference routine kept by user choice) | `.manifest/flows/<flow>.flow.md` (with the user's agreement) |
| Procedures that operate the workbench | `.manifest/skills/<skill>/SKILL.md` |
| Point-in-time investigation or measurement evidence | `.manifest/findings/YYYY-MM-DD-<topic>.md` |
| Future ideas, TODOs, or deferred work | `.manifest/plans/backlog.plan.md` or a new plan under `.manifest/plans/` |
| Raw source material (pasted exports, full documents) | `library/`, with the ref doc keeping only what agents need |
| Revision history or changelog blocks | Remove (version control tracks history) |

- **Mixed with irrelevant content:** unrelated topics bundled into this file that hurt narrow context loading.
- **Unnecessary topic split:** one coherent topic split across multiple reference files when keeping it in one file is simpler and clearer.

Prefer removing stale or low-value text, or merging into an **existing** manifest file, before proposing a new file.

### 5. Demonstrate Problems and Ask for Direction

Before making any edits, present every finding clearly, grouped by category:

1. **Decision violations**
2. **System drifts and important omissions**
3. **Manifest duplications and conflicts**
4. **Placement and structure issues**

For **each** item:

- **Demonstrate the problem:** quote or cite the section in the ref file (or note where the topic is silent for an omission), show the concrete evidence (decision passage, `library/` original, run record, read-only check, other manifest file, or placement rule), and explain why it matters.
- **Provide fix options** with one marked **(Recommended)** — for example:
  - Update the ref doc to match verified evidence,
  - Add a missing high-value fact to the ref doc (name the target section),
  - Align with the decision (or document a practice-vs-decision gap explicitly),
  - Replace duplicated text with a short relative link to the canonical owner,
  - Merge split files into one canonical ref file (name the exact path),
  - Move misplaced content to an existing or new manifest file (give exact path, suffix, and section),
  - Remove stale or low-value text,
  - Keep as-is / skip.

Ask the user to pick an option for each item (or approve all recommended options with any overrides). If a category has no issues, say so plainly.

### 6. Apply Approved Changes (Manifester Standards)

Apply **only** what the user chose. Follow the [`manifester`](../../personas/manifester.agent.md) persona and [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md):

- **Plain English:** short sentences, common words, no jargon, no fluff. A new team member should understand every line on the first read.
- **One fact, one place:** do not copy moved content. Leave a short relative link only where a reader needs it.
- **Smallest edit:** change only what the user approved; leave sound parts untouched.
- **No revision history:** do not add changelog blocks inside manifest files.
- **Verify written facts:** ensure every updated or moved detail matches the evidence you checked.
- **Respect decision authority:** never edit or create a decision unless the user explicitly chose that option.
- **Correct placement and naming:** use the right folder, suffix (`*.ref.md`, `*.decision.md`, `*.rule.md`, `*.flow.md`, etc.), and frontmatter (only when required).
- **Keep discovery in sync:** update `routing.rule.md` for any new, renamed, merged, or removed file, and fix any affected relative links or incoming references. If a skill was created or renamed, run `.manifest/scripts/sync-skill-links.ps1` (or `.sh`) or remind the user to run it.

### 7. Verify and Summarise

- Review your diff to confirm every change matches the user's choices, no records in `library/`, `runs/`, or `outputs/` were edited, and no broken links or duplicate facts remain.
- Confirm the ref doc is accurate, focused on one coherent topic, free of secret values, and reads clearly.
- Give a short, plain-English summary covering:
  - Changes applied to the ref file,
  - Content updated, added, merged, moved, removed, or placed in new files (with exact paths),
  - Routing or link updates made,
  - Any items the user chose to keep, defer, or note as follow-up (such as practice-vs-decision gaps or unverified claims).
