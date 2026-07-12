---
name: dexecute
description: Execute a task from a defined scoping and implementation plan for a project based on a user-provided slug
---

# Implementation Stage

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

The assistant MUST also derive a task number (e.g., `T0`, `T3`) from the user's request.

If either the plan name or the task number is missing, the assistant MUST ask the user to provide both and STOP.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either the scope or the implementation artifact do not exist, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The assistant MUST treat both `01-scope.md` and `02-implementation.md` as immutable (EXCEPT for checkboxes in `02-implementation.md`).

## Standard Output Files Independent of Implementation

- If this stage requires ANY temporary scripts, these scripts MUST be written to `.agents/plans/{plan-name}/artifacts/scripts/`.
- If this stage requires ANY temporary data or measurements, these data MUST be written to `.agents/plans/{plan-name}/artifacts/data/`.

## TDD-driven Implementation

The agent MUST locate the specified task in `02-implementation.md` and identify which requirement(s) it satisfies and which phase it belongs to. The agent MUST respect dependency ordering — all prerequisite tasks for this task MUST already be checked before implementation begins.

For the specified task, the agent MUST:

1. Create or identify a failing test.
2. Implement the minimum change required.
3. Verify the test passes.
4. Refactor if appropriate.
5. Verify all relevant tests pass.

If no automated test can reasonably be created, document the reason and perform the smallest possible verification procedure.

After completing the task and verifying all relevant tests pass, the agent MUST run:

```
opencode --model deepseek/deepseek-v4-pro --prompt '/dcheckchange {plan-name} {task-id}'
```

The agent MUST substitute `{plan-name}` with the plan slug and `{task-id}` with the task number derived from the user's request.

The agent MUST read the output of the command to determine the verdict.

If the output reports **FAIL**:
- Address each concern raised (misalignment, creep, gaps, or unsatisfied requirements).
- Re-run the command until it reports **PASS**.

If the output reports **PASS**, the corresponding checkbox in `02-implementation.md` MUST be checked.

The agent MUST NOT check the task's checkbox before the command reports PASS.

## Code and internal planning references

The agent MUST ask the user if this code is being shipped to a client.

IF the code is for a client, it (and any comments) MUST NOT reference internal planning documents or their identifiers — requirement IDs (`FR0`/`NFR5`), risks (`K5`), task numbers (`T12`). The client owns the code but has no knowledge of those documents (which often aren't even in source control).

**Why:** Those references are meaningless and confusing to the client who receives the code. Traceability is for the developer and the user, not the deliverable.

**How to apply:** Write comments that explain behavior on its own terms ("persist the mapping before redirecting so it survives a dyno restart" — not "persist the mapping (R2)"). Keep requirement traceability in the planning docs, never in source.

On the other hand, IF the code is NOT for a client, but is a personal project for the user, then the agent MUST use planning references (inlcuding the plan slug as there may be other plans). For example, `improve-page-loading-speed T1: obtain PSI API key`.

These references are very useful to the user, but not at all useful to a client. That is why it's imperative that the agent ASK if the project is for a client or for the user, and use internal planning references accordingly.

## Architecture Decision Records 

This is the final step before completion.

Create the directory, `./.agents/docs/adrs/` (relative to the project root), if it does not yet exist.

Each file here records one **non-obvious** design decision — the kind of choice whose rationale isn't apparent from the code alone and that a future maintainer would otherwise have to reverse-engineer (or worse, "fix" by reverting).

Records are immutable once accepted: to change a decision, add a new ADR that supersedes the old one (note it in both).

### ADR File Format:

```
---
title: {title}
status: {proposed, accepted, rejected, deprecated, superseded}
superseded_by: {NNNN}
---

# Context

What motivates this decision?

# Decision

What are we proposing and/or implementing?

# Consequences

What becomes easier or more difficult to do because of this change?
```

### ADR Filename Convention

Each ADR filename MUST

- Start with 4 digits that indicate its number.
- Use all lowercase letters.
- Be joined by hyphens.
- Use the `.md` file extension.

E.g.,

- `0001-successurl-as-proof-of-payment.md`
- `0002-draft-order-creation.md`

## Completion

The task is complete when:

- The task's checkbox in 02-implementation.md is checked.
- All tests introduced for this task pass, and all relevant existing tests continue to pass.
- ADRs have been created for any discoveries or design decisions made during this task.
