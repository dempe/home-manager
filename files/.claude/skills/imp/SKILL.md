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

The assistant MUST treat `01-scope.md` as immutable.

The assistant MUST treat `02-implementation.md` as immutable EXCEPT for checkboxes. The agent MUST check the boxes as it completes them.

If discovery or implementation defects are identified, the assistant MUST:

1. Append these discoveries to `.agents/plans/{plan-name}/03-findings.md` as a bulleted it list.  The assisstant MUST create this file if it does not exist yet.
2. Ask the user to revisit the respective phase separately.

## Purpose

This phase SHALL:

* Complete the work laid out in `.agents/plans/{plan-name}/02-implementation.md`.
* Use red/green/refactor TDD to implement each task.
* Each task's test MUST pass before moving on to the next test/task combo.
* This phase MAY produce or append to a file with a bulleted list of findings, `.agents/plans/{plan-name}/03-findings.md`, IF it discovers things not present in either `01-scope.md` or `02-implementation.md`.
* End after all tasks for all phases in `02-implementation.md` are complete.

## Output Files

If this phase requires ANY temporary scripts, these scripts MUST be written to `./projects/{plan-name}/scripts/`.

If this phase requires ANY temporary data or measurements, these data MUST be written to `./projects/{plan-name}/data/`.
