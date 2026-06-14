---
name: imp
description: Execute a previously defined scoping and implementation plan for a project based on a user-provided slug
---

# Implementation Phase

Begin by considering $ARGUMENTS as a slug, `{plan-name}`, to the plan directory in `./.agents/plans/{plan-name}/`.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following files exists:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either the scope or the implementation artifact do not exist, the assistant MUST abort and instruct the user to complete the respective phase(s) first.

## Optional Inputs

There MAY exist a file, `.agents/plans/{plan-name}/03-findings.md`.  If that file exists, the agent MUST treat it as an append-only artifact.

## Immutable Inputs

The assistant MUST treat the following input artifacts as immutable:

- `01-scope.md`
- `02-implementation.md` (EXCEPT for checkboxes)

## Standard Output Files Independent of Implementation

- Any discoveries not accounted for in the scope or implementation plan MUST be written to `.agents/plans/{plan-name}/03-findings.md` as a bulleted list.
- If this phase requires ANY temporary scripts, these scripts MUST be written to `./projects/{plan-name}/scripts/`.
- If this phase requires ANY temporary data or measurements, these data MUST be written to `./projects/{plan-name}/data/`.

## Purpose

For each implementation task, the agent MUST:

1. Create or identify a failing test.
2. Implement the minimum change required.
3. Verify the test passes.
4. Refactor if appropriate.
5. Verify all relevant tests pass.

If no automated test can reasonably be created, document the reason and perform the smallest possible verification procedure.

After completing a task and verifying all relevant tests pass, the corresponding checkbox in 02-implementation.md MUST be checked before proceeding to the next task.

## Disoveries

When a discovery is identified, the agent MUST classify it as:

1. Non-actionable
   - Record the finding.
   - Continue implementation.

2. Actionable and required to complete an existing task
   - Record the finding.
   - Perform the work required.
   - Continue implementation.

3. Actionable and outside the approved scope
   - Record the finding.
   - Halt implementation.
   - Request a new scope or implementation phase.

## Completion

Implementation is complete when:

- Every checkbox in 02-implementation.md is checked.
- All tests introduced during implementation pass, and all relevant existing tests continue to pass.
- Any discoveries have been recorded in 03-findings.md.
