---
name: dcheckimpl
description: Verify the most recently completed phase of a plan, checking every requirement completed so far and reviewing the phase's changes. MUST NOT make code changes.
context: fork
agent: general-purpose
model: haiku
background: false
---

# Phase Verification Stage

The plan slug, `{plan-name}`, is: `$ARGUMENTS`. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If the slug is empty, the assistant MUST abort and report that the plan directory is unknown.

This stage runs in a fresh context with no knowledge of any earlier conversation. Everything it needs MUST come from the plan directory and the repository.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either artifact is missing, the assistant MUST abort and report which one is missing.

The assistant MUST treat `01-scope.md` and `02-implementation.md` as immutable.

The assistant MUST NOT make code changes, write new tests, or modify any implementation artifacts.

## Phase Under Verification

The phase under verification is the last phase in `02-implementation.md` whose tasks are all checked. If no phase has all of its tasks checked, the assistant MUST abort and report that there is no completed phase to verify.

## Purpose

This stage SHALL verify every requirement in `01-scope.md` whose tasks are all complete, run the full test suite, and review the changes made in the phase under verification.

Because the check covers every completed requirement, not only those touched by the phase, the report for the last phase is the verification of the whole plan.

This stage MUST end after persisting `04-verification-phase-{phase}.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/04-verification-phase-{phase}.md`, where `{phase}` is the letter of the phase under verification (e.g. `04-verification-phase-A.md`).

If the file already exists, the assistant MUST overwrite it without asking.

## Requirement Verification

For each requirement (`FR0`..`FRn`, `NFR0`..`NFRn`) in `01-scope.md`, the assistant MUST identify every task in `02-implementation.md` that references the requirement. If any of them is unchecked, the requirement is **Pending** and is not verified in this run.

For every other requirement, the assistant MUST gather evidence, observed during this run, that the implementation satisfies the requirement. Each piece of evidence MUST be one of:

- **Test:** the name and location of a test that exercises the requirement, which the assistant ran and saw pass.
- **Code:** a `file:line` reference to the code that implements the requirement, with a short statement of what it does.
- **Command:** a command the assistant ran and the relevant part of its output, for requirements best shown by running something (e.g. a measurement or a CLI invocation).

A checked task, a commit message, a plan entry, or a report from another stage is never evidence.

The assistant MUST classify each such requirement as:

- **PASS** — at least one piece of evidence directly demonstrates the requirement.
- **FAIL** — otherwise, including when no evidence could be found.

For each FAIL, the assistant MUST describe:
- What is missing or incorrect.
- Which task(s) in `02-implementation.md` were intended to satisfy it.

## Test Suite

The assistant MUST run the project's full test suite and record the results. If the project has no test suite, the assistant MUST state that in the Test Suite section.

## Code Review

The assistant MUST review the changes made in the phase under verification for correctness bugs. The phase's changes are the commits whose message body begins with `{plan-name}: Tn` for a task `Tn` in that phase, found with e.g. `git log --grep "^{plan-name}: T"`.

Each finding MUST include:
- A `file:line` reference.
- A concrete failure scenario: the inputs or state, and the wrong result.
- The task whose commit introduced it, and the requirement(s) that task names in its commit body.

Every finding is a FAIL. Style, naming, and other matters that do not cause wrong behavior are not findings.

## Overall Result

The overall result is **PASS** only if no requirement is FAIL, the code review has no findings, and the test suite passes. Otherwise it is **FAIL**. Pending requirements do not affect the overall result. The overall result MUST be recorded in the frontmatter `result` field, and the number of Pending requirements in the `pending` field.

## File Format

The verification artefact MUST conform to the following format:

```
---
stage: verify
name: {plan-name}
phase: {phase}
date: YYYY-MM-DD HH:mm:ss
result: {PASS or FAIL}
pending: {number of Pending requirements}
---

## Summary

PASS or FAIL overall, with counts (e.g., "FAIL: 9 pass, 1 fail, 3 pending, 1 review finding, suite 42/42").

## Requirements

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

### Pending

- **FR5**: unchecked task(s) T9, T10

## Code Review

PASS if there are no findings, otherwise FAIL.

- [ ] **R1** (FAIL): `{file}:{line}` — {the bug}
  - Failure scenario: {inputs or state → wrong result}
  - Introduced by: T5 (FR2)

## Test Suite

Summary of test execution results:

- Total tests run: {n}
- Passed: {n}
- Failed: {n}
- Skipped: {n}
```

## Commit

After writing `04-verification-phase-{phase}.md`, the assistant MUST commit it in a commit of its own that contains nothing else. Other changes in the working tree MUST NOT be staged.

The subject line MUST start with a capitalized imperative verb and MUST be under 60 characters, e.g. `Verify {plan-name} phase A`. The commit MUST NOT have a body, apart from attribution trailers such as `Co-Authored-By`.

## Completion

After writing `04-verification-phase-{phase}.md`, the assistant MUST:

* Confirm the file path.
* State the overall result and the counts.
* List any FAIL requirements and review findings.
* STOP.

The assistant MUST NOT proceed into implementation or further planning.
