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

## Purpose

For each implementation task, the agent MUST:

1. Create or identify a failing test.
2. Implement the minimum change required.
3. Verify the test passes.
4. Refactor if appropriate.
5. Verify all relevant tests pass.

If no automated test can reasonably be created, document the reason and perform the smallest possible verification procedure.

## Output Files

- If the agent discovers anything 1) relevant but not accounted for in either 01-scope.md or 02-implementation.md or 2) directly deviates from the scope or plan, those findings MUST be recorded in `.agents/plans/{plan-name}/03-findings.md` as a bulleted it list.
- If this phase requires ANY temporary scripts, these scripts MUST be written to `./projects/{plan-name}/scripts/`.
- If this phase requires ANY temporary data or measurements, these data MUST be written to `./projects/{plan-name}/data/`.

## Completion

Implementation is complete when:

- Every checkbox in 02-implementation.md is checked.
- All tests introduced during implementation pass.
- Any discoveries have been recorded in 03-findings.md.
