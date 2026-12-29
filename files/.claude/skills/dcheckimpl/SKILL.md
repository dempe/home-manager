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

This stage SHALL verify every requirement in `01-scope.md` whose tasks are all complete, run the plan's test commands, and review the changes made in the phase under verification.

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

The Test Baseline section of `02-implementation.md` defines which tests count. If the section is missing, the assistant MUST abort and report that the plan has no test baseline.

The assistant MUST run every command listed there, exactly as written, except those whose suite is created by a task that is still unchecked. This is the only full test run of the phase, so each command MUST be run once; to examine a failure, only the failing tests MAY be run again. The assistant MUST NOT add, drop, or change commands, and excluded suites MUST NOT affect the result.

Each failing test is one of:

- **Known failure**: listed under Known Failures, and failing for the reason recorded there. It does not affect the result.
- **New failure**: anything else, including a listed test that fails for a different reason, and a command that no longer builds, starts, or finishes. Every new failure is a FAIL.

The reason is the exception or error type together with the core of the message. The assistant MUST compare it with the recorded error for every failing test that is listed. Details that vary between runs, such as measured times, temporary paths, line numbers, and generated IDs, MUST be ignored.

A test that fails for a known reason can hide a new bug behind the old error, and an excluded test is not run at all. The assistant MUST therefore list every known failure and every excluded suite under Not Really Tested, with the code it would exercise. This list does not affect the result.

For each new failure, the assistant MUST record the error as printed, with any secret in it masked, and the task that caused it with the requirement(s) that task names. If no task caused it, the assistant MUST say so. A cause MUST NOT be stated unless it was confirmed during this run; otherwise it MUST be written as "cause not confirmed".

## Code Review

The assistant MUST review the changes made in the phase under verification for correctness bugs. The phase's changes are the commits whose message body begins with `{plan-name}: Tn` for a task `Tn` in that phase, found with e.g. `git log --grep "^{plan-name}: T"`.

Each finding MUST include:
- A `file:line` reference.
- A concrete failure scenario: the inputs or state, and the wrong result.
- The task whose commit introduced it, and the requirement(s) that task names in its commit body.

Style, naming, and other matters that do not cause wrong behavior are not findings.

A finding is **blocking** only if both of the following hold. Every blocking finding is a FAIL.

1. The wrong result violates a requirement in `01-scope.md`, or breaks behavior that worked before the phase.
2. The triggering input or state can really occur in this project: it exists in the repository or its data, or it can arrive through an interface the project exposes. Any input an untrusted party can send counts as one that can occur.

For a blocking finding, the assistant MUST state the evidence for the second condition, e.g. the `file:line` where the input occurs or the interface that accepts it. An input that is merely conceivable is not evidence.

Every other finding is **non-blocking**. It is recorded as a note and does not affect the result.

Before writing its own report, the assistant MUST read the Notes in every verification report already in the plan directory, including one it is about to overwrite, and carry over each note that still applies to the current code. The report for the last phase therefore lists every open note of the whole plan.

## Overall Result

The overall result is **PASS** only if no requirement is FAIL, the code review has no blocking findings, and there are no new test failures. Otherwise it is **FAIL**. Pending requirements, notes, and known failures do not affect the overall result. Every FAIL MUST therefore be traceable to an entry in the report that the planning stage can act on. The overall result MUST be recorded in the frontmatter `result` field, the number of Pending requirements in the `pending` field, and the number of notes in the `notes` field.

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
notes: {number of non-blocking findings}
---

## Summary

PASS or FAIL overall, with counts (e.g., "FAIL: 9 pass, 1 fail, 3 pending, 1 blocking finding, 2 notes, 0 new test failures, 3 known failures").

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

PASS if there are no blocking findings, otherwise FAIL.

- [ ] **R1** (FAIL): `{file}:{line}` — {the bug}
  - Failure scenario: {inputs or state → wrong result}
  - Can occur because: {where the input exists, or the interface that accepts it}
  - Introduced by: T5 (FR2)

### Notes

- **O1**: `{file}:{line}` — {the bug}
  - Failure scenario: {inputs or state → wrong result}
  - Not blocking because: {which condition does not hold}
  - Introduced by: T4 (FR1)

## Test Suite

PASS if there are no new failures, otherwise FAIL.

- `{command}`: {n} run, {n} passed, {n} known failures, {n} new failures, {n} skipped

### New Failures

- [ ] **N1** (FAIL): `{full test name}` — {error as printed}
  - Baseline reason: {recorded error, if the test is a known failure that now fails for a different reason}
  - Caused by: T5 (FR2)

### Not Really Tested

- `{test, group of tests with the same reason, or excluded suite}`: {code it would exercise} — {known reason or why it is excluded}
```

## Commit

After writing `04-verification-phase-{phase}.md`, the assistant MUST commit it in a commit of its own that contains nothing else. Other changes in the working tree MUST NOT be staged.

The subject line MUST start with a capitalized imperative verb and MUST be under 60 characters, e.g. `Verify {plan-name} phase A`. The commit MUST NOT have a body, apart from attribution trailers such as `Co-Authored-By`.

## Completion

After writing `04-verification-phase-{phase}.md`, the assistant MUST:

* Confirm the file path.
* State the overall result and the counts.
* List any FAIL requirements, blocking findings, and new test failures, and state the number of notes.
* STOP.

The assistant MUST NOT proceed into implementation or further planning.
