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

The assistant MUST treat `01-scope.md`, `02-implementation.md`, and `03-findings.md` as immutable.

The assistant MUST NOT make code changes, write new tests, or modify any implementation artifacts.

## Purpose

This stage SHALL verify that every requirement in `01-scope.md` is satisfied by the implementation described in `02-implementation.md`.

This stage MUST end after persisting `04-verification.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/04-verification.md`

If the file already exists, the assistant MUST ask whether it should be overwritten.

## Verification Procedure

For each requirement (`FR0`..`FRn`, `NFR0`..`NFRn`) in `01-scope.md`, the assistant MUST:

1. Identify every task in `02-implementation.md` that satisfies the requirement.
2. Verify each such task's checkbox is checked.
3. If the requirement was specified as a unit test signature, verify the corresponding test exists and passes.
4. Where feasible, run the project's test suite to confirm no regressions.
5. If a requirement cannot be verified through code or tests alone, inspect the relevant implementation artefacts and document the evidence.
6. Check `03-findings.md` (if it exists) for any unresolved findings that affect the requirement.

The assistant MUST classify each requirement as:

- **PASS** — the requirement is demonstrably satisfied.
- **FAIL** — the requirement is not met.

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

- [x] **FR0** (PASS): {description of requirement and what verified it}
- [ ] **FR1** (FAIL): {description of requirement} — {description of what is missing}
  - Intended task(s): T4
  - Details: {specific evidence}

### Non-Functional

- [x] **NFR0** (PASS): {description of requirement and what verified it}
- [ ] **NFR1** (FAIL): {description of requirement} — {description of what is missing}
  - Intended task(s): T7
  - Details: {specific evidence}

## Findings

If `03-findings.md` exists, summarize any findings relevant to verification. Note any type-3 findings that must be addressed in a new planning cycle.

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
* Highlight any FAIL requirements that require a new planning cycle.
* STOP.

The assistant MUST NOT proceed into implementation or further planning.
