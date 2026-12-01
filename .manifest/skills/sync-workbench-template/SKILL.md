---
name: sync-workbench-template
description: >-
  Brings recent advances from this workbench template into an existing *target* workbench repo's `.manifest/` and top-level scaffolding without undoing any changes the user applied to their manifest. Compares template history and structure against the target repo, applies clean structural/skill/convention updates surgically, skips template-only content, and asks the user with a clear recommendation whenever a logical conflict or ambiguity arises. Use when the user opens their workbench repo alongside this template in one workspace and asks to "sync the workbench template", "bring in recent workbench updates", "update my workbench from the template", or "pull workbench-template changes".
---

# Sync Workbench Template

Bring **recent structural, convention, script, persona, and meta-skill advances** from this `workbench-template` into an existing target workbench repo, while keeping every user customization and all real target content intact.

This is the counterpart to [`apply-workbench-template`](../apply-workbench-template/SKILL.md): that skill bootstraps a new or un-scaffolded repo; this one upgrades an existing workbench without undoing the user's work.

**Persona:** Run this skill as the [`manifester`](../../personas/manifester.agent.md) — plain English, smallest surgical edit, correct placement and links, and no hard-wrapped Markdown prose.

## When to Use

- Both this `workbench-template` and the target workbench repo are open in the same workspace.
- The target repo already has a `.manifest/` workbench structure.
- This template has recent improvements the user wants to pull into the target.

Do **not** use this on a repo that has no `.manifest/` yet — use [`apply-workbench-template`](../apply-workbench-template/SKILL.md) instead.

## Hard Rules

1. **Never edit this `workbench-template` repo.** It is the read-only source.
2. **Never undo user changes to the target manifest.** Preserve the target's purpose wording, domain rules (`authority.rule.md`, `data-handling.rule.md`), accepted decisions, references, flows, custom personas, custom skills, routing rows, and deliberate edits to shared files.
3. **Ask with a recommendation on every logical conflict or ambiguity.** If a template advance clashes with a user edit, an accepted decision, a domain rule, or an existing flow convention — or if you are not sure whether a difference is an intentional user customization or just an older template version — **do not guess**. Explain the conflict, give your recommended resolution, and ask the user to choose.
4. **Make the smallest surgical edit.** Adapt each incoming change to fit the target's existing wording, tone, and relative links instead of overwriting whole files (except uncustomized scripts like `sync-skill-links.*` or brand-new meta-skills).
5. **Never touch protected records.** Do not edit `library/` originals, `inputs/` data, `runs/` records or carry-over state, or `outputs/`.
6. **Respect flow safety.** Never change what a flow does (its steps, inputs, gates, checks, trigger, status, or autonomy level) without explicit user agreement, and never edit a flow while a run is in progress.
7. **Never hand-edit `.agents/skills/`.** Rebuild the discovery shim only with the target's `.manifest/scripts/sync-skill-links.ps1` / `.sh`. Never link flows into `.agents/skills/`.
8. **Never recreate coding-template folders left out of a workbench** (`.team_manifest/`, `.local_manifest/`, `.manifest/AGENTS.md`, `adr/`, `learning/`, `actions/`, `guides/`, top-level `flows/`, `inbox/`, `state/`, `.manifest/scratch/`).

## Procedure

Copy this checklist into your working notes and track progress:

```
Task progress:
- [ ] 1. Identify source (this template) and target repo, and check target git status
- [ ] 2. Scope recent template advances from git history (and tree diff if deep sync)
- [ ] 3. Map shared structural files, personas, scripts, and skills by role
- [ ] 4. Classify every diff: bring cleanly, skip, or flag as a logical conflict
- [ ] 5. Ask the user to resolve any logical conflicts or ambiguities (with recommendations)
- [ ] 6. Apply approved updates surgically without undoing user edits
- [ ] 7. Rebuild the discovery shim if needed, verify links and rules, and report a summary
```

### 1. Identify the Two Repos

- **Source:** this `workbench-template` repo (read-only).
- **Target:** the user's workbench repo with `.manifest/`. Ask if more than two workspace folders are open or the target is ambiguous. If only this template is open, stop and ask the user to add the target repo to the workspace.
- If the target has no `.manifest/` yet, stop and direct the user to [`apply-workbench-template`](../apply-workbench-template/SKILL.md).
- Check `git -C <target> status --short` so you see any uncommitted user work and preserve it.

### 2. Scope Recent Updates from Template Git History

Inspect this template's recent commits first so you know what actually advanced (do not overwrite files blind):

```bash
git -C <template> log --oneline -30
git -C <template> show <commit> --name-status
git -C <template> show <commit> -- <path>
```

If the target repo already has a change (or a more advanced local version), skip it.

**Deeper sync:** if the user asks for a full/deep sync, or the target predates the last 30 template commits, compare the shared files directly across both repos by role (step 3) in addition to checking git history. Always distinguish true template advances from template-only content and target-specific edits.

### 3. Map Common Structural Files by Role

Inspect and compare these counterparts between source and target:

- Root `AGENTS.md` — sync structural/rule updates while keeping the target's purpose sentence and any target-specific rules.
- `.gitignore` — sync missing workbench ignore entries (`.agents/`, `scratch/`, `inputs/*` with `!inputs/README.md`); preserve target choices (such as whether `runs/` is ignored).
- `.vscode/extensions.json` — merge new recommended extensions without removing target ones.
- Top-level area READMEs (`library/README.md`, `inputs/README.md`, `outputs/README.md`, `runs/README.md`).
- `.manifest/rules/manifest-structure.rule.md` — layout, naming suffixes, placement, and ignore conventions.
- `.manifest/rules/routing.rule.md` — routing discipline and section headings only; keep every target routing row intact.
- `.manifest/rules/terms.rule.md` — workbench work-concept and layout terms only; preserve all target domain terms.
- Folder READMEs (`decisions/README.md`, `reference/README.md`, `flows/README.md`, `findings/README.md`).
- `.manifest/reference/setup.ref.md` — sync only the shared Discovery Shim section and generic guidance; leave the target's real prerequisites, credentials, and verify checks untouched.
- `.manifest/personas/` — `manifester.agent.md`, `plain-speaker.agent.md`, `delegator.agent.md` (and any new shared personas).
- `.manifest/skills/` — target-usable workbench meta-skills (such as `re-pitch`, `sanitise-manifest`, `sanitise-decision`, `sanitise-ref`, and any newly added workbench skills like flow/run/lifecycle skills).
- `.manifest/scripts/sync-skill-links.ps1` and `.sh` — copy whole files if the target has not customized them; if the target customized a script, treat it as a conflict (step 4).
- `.manifest/plans/backlog.plan.md` — structural format updates only if needed; never touch real backlog items.

### 4. Classify Each Change — Bring, Skip, or Ask

Use this table to classify every difference you find:

| Bring across cleanly (logical workbench progress, no conflict) | Skip (template-only or target-specific) | Ask the user with a recommendation (logical conflict or ambiguity) |
| --- | --- | --- |
| New folder types, naming suffixes, placement rules, or lifecycle conventions | Template-side workspace tools (`apply-workbench-template`, `sync-workbench-template`, `create-github-repo`) | A template rule/convention conflicts with an accepted decision or target domain rule (`authority.rule.md`, `data-handling.rule.md`) |
| New target-usable workbench meta-skills (e.g. `run-flow`, `capture-flow`, `trial-run`, `promote-flow`, `review-runs`, `sanitise-*`) | Template's own `README.md`, `plans/flow.initial.md`, `sibling-templates.code-workspace`, `LICENSE`, and `_(example)_` placeholders | A shared file (rule, persona, skill, README, or script) has **both** a new template advance **and** local user edits that touch overlapping logic |
| Improvements to existing unmodified shared skills, personas, or folder READMEs | Template-authoring placeholders ("Target repos: replace this line...") | Unsure whether a target difference is an intentional customization or an outdated copy of the template |
| `sync-skill-links.*` fixes and `.gitignore` workbench entries (`.agents/`, `scratch/`, `inputs/*`) | Target's real decisions, references, flows, missions, plans, findings, `library/`, `inputs/`, `outputs/`, `runs/` | Adopting a new convention would require renaming, moving, or changing existing target files or flows |
| Workbench concept terms in `terms.rule.md` and routing discipline wording | Changes the target already has or improved upon locally | A newly added template skill overlaps with a custom skill the target already has |

### 5. Resolve Logical Conflicts with the User

Before applying any conflicting or ambiguous change, present each one clearly to the user:

1. **What advanced in the template** (concise summary and template file path).
2. **What is in the target today** (and why it conflicts or looks like a user customization).
3. **Clear options** (for example: merge both, keep the target's version, or adopt the template's version).
4. **Your recommendation and why**, favoring safety and preserving the user's intent.

Use `AskQuestion` when available (with your recommended option first and marked `(Recommended)`), or numbered items in chat. Wait for the user's decision on those items before editing the affected files.

### 6. Apply Surgically

- Apply all non-conflicting advances and the user's chosen conflict resolutions in the **target** repo only.
- Match the target's existing tone, phrasing, and relative link style.
- Add routing rows in `.manifest/rules/routing.rule.md` for any newly added target-usable skills, rules, or references, while preserving every existing target row.
- If an incoming template snippet links to a file the target does not have yet (such as an optional rule or future skill), adjust or omit the dead link rather than leaving a broken link.
- Keep existing target decisions, references, flows, backlog items, and domain terms intact.
- Do not copy template-only wording or example items.

### 7. Rebuild Shim, Verify, and Report

- **Rebuild the discovery shim** if any skill was added, renamed, or removed, or if `sync-skill-links.*` was updated. Run from the **target repo root**:
  - Windows: `.\.manifest\scripts\sync-skill-links.ps1`
  - macOS/Linux: `bash .manifest/scripts/sync-skill-links.sh`
  Confirm each skill appears as `.agents/skills/<name>/SKILL.md`, report any warnings, and remind the user to run the script on other machines and reload the editor if needed.
- **Verify the diff:**
  - Review `git -C <target> diff` to confirm no user edits, domain rules, decisions, or flows were accidentally undone.
  - Check all edited and added files for broken relative links, correct naming suffixes, valid skill frontmatter (`name` matching folder), and unwrapped Markdown prose.
  - Confirm no protected records (`library/`, `runs/`, `outputs/`) were modified, no flows were linked into `.agents/skills/`, and no template-only files or secrets were introduced.
- **Report a concise summary:**
  - Advances brought across (with file paths).
  - Conflicts discussed and how each was resolved.
  - Template changes deliberately skipped and why.
  - Shim status and any follow-up actions for the user.

## Decision Heuristic

Ask of every template diff: *"Is this a general advance that makes any workbench better, or is it content about this template itself / specific to the target?"* Only general workbench advances cross over. Then ask: *"Does this undo or clash with something the user changed in the target?"* If yes — or if unsure — stop and ask the user with a clear recommendation.
