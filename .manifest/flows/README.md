# Flows

**Repeatable procedures the agent can run.** In a workbench, flows are the source code and the agent is what runs them.

## Intention

A workbench does more than store notes—it builds repeatable operational capabilities. Instead of re-explaining the same task in every chat, you can explore a task once with an agent (or describe it in plain language) and turn the winning procedure into a durable flow. Once captured, any fresh session can run that flow reliably, safely, and with a lighter model.

Examples: "process this morning's supplier invoices", "send the weekly status report", "reconcile the bank statement each month".

## How flows are created and run

Flows are operated through the `flow_*` meta-skills in [`.manifest/skills/`](../skills/):

- **`flow_run`** — executes a flow with status checks, in-chat human confirmations, verification checks, run records, and optional carry-over state.
- **`flow_capture`** — learns a flow from a successful exploratory session by distilling the winning steps, parameterizing inputs, graduating reusable scripts or templates from `scratch/`, and placing system facts in `reference/`.
- **`flow_write`** (and modifying flows from a prompt) — creates a flow from a verbal description or updates an existing flow from a prompt.

Flows are **not** linked into `.agents/skills/`. Running them through `flow_run` keeps the `/` skill menu focused on workbench tools and prevents a `draft` or `retired` flow from running by accident.

## Lifecycle

Each flow has a single **`status`** that controls how safely it runs:

- **`draft`** — not operational; authoring and testing only.
- **`trial`** — supervised; all actions need human confirmation, and no irreversible real-world change is permitted.
- **`production`** — trusted; can act autonomously when the user explicitly permits it at invocation time (otherwise runs supervised).
- **`retired`** — archived; if the user wants to run it again, it falls back to supervised mode.

Supervised vs. autonomous execution defaults from `status` and can be overridden explicitly by the user when invoking `flow_run`.

Human confirmations happen in chat: quick confirmations use `AskQuestion`, while proposed actions that need time to review stop and report the proposed action so the user can continue, revise, or cancel in the next prompt.

## What a flow holds

- **Metadata** — `status`, `trigger` (`on-demand`, `schedule`, or `event`), and optional `state` (stateless by default).
- **Purpose and manifest sources** — what outcome the flow produces, linking to processed docs in [`.manifest/reference/`](../reference/) and [`.manifest/decisions/`](../decisions/).
- **Inputs and preconditions** — per-run parameters, task data placed in [`inputs/`](../../inputs/) (or a subdirectory inside `inputs/`), external sources, and quick pre-flight checks.
- **Steps and gates** — ordered steps with named confirmation stops before external or irreversible actions, plus pitfalls learned during exploration.
- **Outputs and checks** — where deliverables land (usually [`outputs/`](../../outputs/) or an external system) and how to verify the run succeeded.
- **Optional carry-over state** — only when a run spans multiple days, breaks large volume into chunks, or is paused by the user to continue later.

The detailed design is tracked in [`flow.initial.md`](../plans/flow.initial.md).

## Rules

- **One file per flow by default:** `<flow>.flow.md`. Add a companion folder `<flow>/` next to it only when the flow genuinely needs helper scripts, templates, or extra files (just like skill helper files).
- **Run flows through `flow_run`.** Never link flows into `.agents/skills/` or run them raw without safety checks.
- **Do not change a flow during a run.** Log deviations in the run record under [`runs/<flow>/`](../../runs/) and update the flow afterwards.
- **Process `library/` files into `.manifest/` first.** Raw SOPs and reference files in [`library/`](../../library/) should be extracted and documented in [`.manifest/reference/`](../reference/) (or [`.manifest/decisions/`](../decisions/)) before a flow uses them. Flows should point to those processed manifest docs rather than reading raw `library/` files directly whenever possible.
- **Keep task data and secrets out of flows.** Per-run files belong in [`inputs/`](../../inputs/) (or a subdirectory of `inputs/`) and are never copied into `.manifest/`. Never store secret values or live personal/financial data in a flow.
- **Keep `decisions/` clean.** Put rules specific to one flow inside the flow itself; only add a decision record in [`.manifest/decisions/`](../decisions/) for durable, hard-to-reverse repo-level trade-offs.
- **List each flow** in [`routing.rule.md`](../rules/routing.rule.md).

## What does not belong here

- Records of each run, and optional carry-over state → [`runs/<flow>/`](../../runs/)
- Short-lived task data for a run → [`inputs/`](../../inputs/)
- Raw lasting source documents and SOPs → [`library/`](../../library/) (extract into `reference/` first)
- How a system, connector, or account works → [`reference/`](../reference/)
- Repo-wide durable policies and trade-offs → [`decisions/`](../decisions/)
- How the agent operates the workbench (`flow_run`, `flow_capture`, `flow_write`, etc.) → [`skills/`](../skills/)
- Disposable temporary work → `scratch/` (graduate reusable helpers into `.manifest/flows/<flow>/` when capturing a flow)
- A one-time outcome → a mission in [`plans/`](../plans/)
