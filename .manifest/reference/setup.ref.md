# New PC Setup

Dedicated instructions for setting up this workbench environment on a new PC.

> _Target repos: replace the template placeholders below with the real tools,
> accounts, connectors, and environment variables required to run this repo._

## Prerequisites

- Required software, CLIs, runtimes, or IDE extensions:
  - _(list exact tools and minimum versions)_
  - VS Code offers the recommended extensions in [`.vscode/extensions.json`](../../.vscode/extensions.json) when the repo is opened.

## Credentials and Environment Variables

Here, we record how to obtain credentials and set environment variables.

## Discovery Shim (`.agents/skills/`)

`.agents/skills/` is gitignored and starts empty on a fresh clone. It uses
directory junctions on Windows (no Developer Mode or admin elevation needed) and
relative symlinks on macOS/Linux, pointing only to `.manifest/skills/<skill>/`.
The same scripts also link `.claude/skills` (gitignored) to `.agents/skills` so
Claude Code detects the skills automatically. Rebuild it from the repo root after cloning and after adding, renaming, or
removing a skill:

```powershell
.\.manifest\scripts\sync-skill-links.ps1
```

```bash
bash .manifest/scripts/sync-skill-links.sh
```

See [`manifest-structure.rule.md`](../rules/manifest-structure.rule.md) for the
full layout and ignore rules.

## Verify Setup

- _(list a safe read-only check that confirms tools and connectors work on this PC)_
