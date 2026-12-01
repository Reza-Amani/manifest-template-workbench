# AGENTS.md

Entry point for all AI agents and contributors working in this repository.

> _Target repos: replace this line with one sentence describing what this workbench does._

The workspace has two areas:

- **Top level** (`library/`, `inputs/`, `outputs/`, `runs/`, `scratch/`) — files people bring
  in, take away, review, or inspect, plus local temporary work.
- **`.manifest/`** — tracked agent context: rules, decisions, references, flows,
  skills, personas, plans, findings, and manifest scripts.
- **`.agents/skills/`** — gitignored discovery shim holding one junction (on
  Windows; relative symlink on macOS/Linux) per discoverable skill. Nothing else
  lives there. After adding, renaming, or removing a skill folder, rebuild it
  with `.manifest/scripts/sync-skill-links.ps1` (Windows) or `.sh`
  (macOS/Linux).

**Before acting, read
[`.manifest/rules/routing.rule.md`](.manifest/rules/routing.rule.md) and follow
its routing.** Read only what the current task needs; do not bulk-read
`.manifest/`.

## Generic rules

- **Read decisions first.** `.manifest/decisions/` holds the durable policies
  and choices of this repo and overrides generic conventions.
- **Keep docs in sync.** If your change makes a reference, flow, or rule wrong, or you discover a flaw in any of them,
  fix it in the same session and notify the user. See
  [`.manifest/rules/manifest-structure.rule.md`](.manifest/rules/manifest-structure.rule.md).
- **Do not hard-wrap Markdown prose.** Write each paragraph (or each sentence) on one line, and never reflow existing text you didn't change.
- **Domain terms and vocabulary.** Follow
  [`.manifest/rules/terms.rule.md`](.manifest/rules/terms.rule.md).
- **Respect authority limits.** Never take irreversible or external actions
  without following the repo's authority rules and approval gates.
