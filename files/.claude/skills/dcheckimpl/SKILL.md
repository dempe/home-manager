---
name: dcheckimpl
description: Verify each requirement from the scope artifact is satisfied by the implementation. MUST NOT make code changes.
---

# Verification Stage

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either artifact is missing, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The assistant MUST treat `01-scope.md` and `02-implementation.md` as immutable.

The assistant MUST NOT make code changes, write new tests, or modify any implementation artifacts.

## Purpose

This stage SHALL verify that every requirement in `01-scope.md` is satisfied by the implementation described in `02-implementation.md`.

This stage MUST end after persisting `04-verification.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/04-verification.md`

If the file already exists, the assistant MUST ask whether it should be overwritten.

## Verification Procedure

For each requirement (`FR0`..`FRn`, `NFR0`..`NFRn`) in `01-scope.md`, the assistant MUST:

1. Identify every task in `02-implementation.md` that references the requirement. If any of them is unchecked, the requirement is FAIL.
2. Gather evidence, observed during this run, that the implementation satisfies the requirement. Each piece of evidence MUST be one of:
   - **Test:** the name and location of a test that exercises the requirement, which the assistant ran and saw pass.
   - **Code:** a `file:line` reference to the code that implements the requirement, with a short statement of what it does.
   - **Command:** a command the assistant ran and the relevant part of its output, for requirements best shown by running something (e.g. a measurement or a CLI invocation).

A checked task, a commit message, a plan entry, or a report from another stage is never evidence.

The assistant MUST run the project's full test suite and record the results. If the project has no test suite, the assistant MUST state that in the Test Suite section.

The assistant MUST classify each requirement as:

- **PASS** — every referencing task is checked and at least one piece of evidence directly demonstrates the requirement.
- **FAIL** — otherwise, including when no evidence could be found.

For each FAIL, the assistant MUST describe:
- What is missing or incorrect.
- Which task(s) in `02-implementation.md`, if any, were intended to satisfy it.

## File Format

The verification artefact MUST conform to the following format:

```
---
stage: verify
name: {plan-name}
date: YYYY-MM-DD HH:mm:ss
---

## Summary

Summary of verification results (e.g., "12/14 requirements pass, 2 fail").

## Requirements

Each requirement will detail its status of the verification.

### Functional

- [x] **FR0** (PASS): {description of requirement}
  - Evidence (Test): `{test name}` in `{file}` — passed
  - Evidence (Code): `{file}:{line}` — {what the code does}
- [ ] **FR1** (FAIL): {description of requirement} — {description of what is missing}
  - Intended task(s): T4
  - Evidence: {what was examined and what it showed}

### Non-Functional

- [x] **NFR0** (PASS): {description of requirement}
  - Evidence (Command): `{command}` — {relevant output}
- [ ] **NFR1** (FAIL): {description of requirement} — {description of what is missing}
  - Intended task(s): T7
  - Evidence: {what was examined and what it showed}

## Test Suite

Summary of test execution results:

- Total tests run: {n}
- Passed: {n}
- Failed: {n}
- Skipped: {n}
```

## Completion

After writing `04-verification.md`, the assistant MUST:

* Confirm the file path.
* Summarize the pass/fail count.
* List any FAIL requirements and tell the user to run `/dplan` to append tasks that address them, or `/dscope` if a requirement itself is defective.
* STOP.

The assistant MUST NOT proceed into implementation or further planning.
