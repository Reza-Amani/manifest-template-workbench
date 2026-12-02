# Routing Guide

Single discovery map for the whole repository. Scan the sections below for the
row that matches your task, then open only the file it names.

**Context discipline:** Do not bulk-read `.manifest/`. Open a file only when the
current task touches its domain. Decisions override reference notes.

For project-wide mandates, see root [`AGENTS.md`](../../AGENTS.md).

## Task → Rules

- Project vocabulary and template terms → [`terms.rule.md`](terms.rule.md)
- Folder layout, naming suffixes, and placement rules (including `library/` vs `inputs/` for files people bring in) → [`manifest-structure.rule.md`](manifest-structure.rule.md)
- _(target repo: add domain rules here, such as `authority.rule.md` and `data-handling.rule.md`)_

## Task → Decisions

- How decisions are recorded, and what belongs in one → [`decisions/README.md`](../decisions/README.md)
- _(add durable policies and choices under `decisions/NNNN-short-title.decision.md`)_

## Task → Reference

- What belongs in a reference doc, and what does not → [`reference/README.md`](../reference/README.md)
- Set up the environment on a new PC → [`reference/setup.ref.md`](../reference/setup.ref.md)
- _(target repo: add system, connector, and lifecycle docs under `reference/*.ref.md`)_

## Task → Flows

- What a flow is, its lifecycle, and the rules for writing one → [`flows/README.md`](../flows/README.md)
- _(target repo: list repeatable procedures under `flows/<flow>.flow.md` here)_

## Task → Skills

- Run, resume, or test a flow with status checks, gates, and a run record → [`skills/flow-run`](../skills/flow-run/SKILL.md)
- Create a flow from the steps in the current session, or update a flow from a session or run record → [`skills/flow-capture`](../skills/flow-capture/SKILL.md)
- Create a flow from a verbal description, or change an existing flow from a prompt → [`skills/flow-write`](../skills/flow-write/SKILL.md)
- Capture new manifest docs or update existing ones (`reference/`, `rules/`, `decisions/`, `findings/`) from `library/`, a prompt, or a session → [`skills/manifest-capture`](../skills/manifest-capture/SKILL.md)
- Re-pitch an unclear reply with brief context, plain language, and file links → [`skills/re-pitch`](../skills/re-pitch/SKILL.md)
- Clean up, deduplicate, or de-bloat the whole manifest → [`skills/sanitise-manifest`](../skills/sanitise-manifest/SKILL.md)
- Review and clean up one decision → [`skills/sanitise-decision`](../skills/sanitise-decision/SKILL.md)
- Review and clean up one reference doc → [`skills/sanitise-ref`](../skills/sanitise-ref/SKILL.md)
- Create a new private GitHub repo, optionally as a workbench → [`skills/create-github-repo`](../skills/create-github-repo/SKILL.md)
- Apply this workbench template to an empty or existing target repo → [`skills/apply-workbench-template`](../skills/apply-workbench-template/SKILL.md)
- Sync recent workbench template advances into an existing target repo → [`skills/sync-workbench-template`](../skills/sync-workbench-template/SKILL.md)
- _(add workbench meta-skills under `skills/<skill>/SKILL.md` here)_

## Task → Personas

- `plain-speaker` — short, complete replies in plain English →
  [`personas/plain-speaker.agent.md`](../personas/plain-speaker.agent.md)
- `manifester` — manifest keeper who writes and fixes manifest docs in plain
  English → [`personas/manifester.agent.md`](../personas/manifester.agent.md)
- `delegator` — user-invoked when a heavy model orchestrates a mission or
  flow-building session and hands volume work to cheaper subagents →
  [`personas/delegator.agent.md`](../personas/delegator.agent.md)

## Task → Plans

- Flow design rationale and open questions → [`plans/flow.initial.md`](../plans/flow.initial.md)
- Backlog: immediate work, flows to build, and deferred ideas → [`plans/backlog.plan.md`](../plans/backlog.plan.md)
- _(add active missions and flow-building plans here)_

## Task → Findings

- What a finding is and how to write one → [`findings/README.md`](../findings/README.md)
- _(add dated investigations under `findings/YYYY-MM-DD-topic.md` when created)_
