---
name: Workbench Backlog
overview: The canonical multi-session backlog for this workbench. Immediate work, longer-term items, and active context for agents and people. Decisions in decisions/ remain authoritative when a backlog item conflicts with them.
todos:
  - id: example-done
    content: Example of a completed item (kept to show the format)
    status: completed
  - id: example-pending
    content: Example of a pending item an agent could pick up next
    status: pending
isProject: true
---

# Workbench Backlog

> **Multi-session tracker.** This file is the canonical backlog. Keep the YAML `todos` block and the checklists below in sync. Decisions remain authoritative when a backlog item conflicts with them.

When you finish an item, check it off **and** update its status in the YAML `todos` block above so tools and agents stay in sync.

## Purpose

- **Role:** One-line description of what this workbench does.
- **Tracking scope:** Near-term work, flows to build or improve, and deferred ideas broader than a single mission or flow-building plan.

## Immediate Work

- [x] _(example)_ A finished task, kept to show the checked format.
- [ ] _(example)_ The next task an agent should pick up.

## Long-Term Backlog

- [ ] _(example)_ A deferred idea, with a link to the reference, flow, or finding it relates to.

## Active Context

- **Primary goal:** What the current focus is.
- **Related plan:** Link to the active mission or flow-building plan under `plans/`.
