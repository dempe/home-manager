---
name: dcheckplan
description: Validate an implementation plan against its scope for requirement coverage, task traceability and dependency correctness, and record the changes the plan needs. MUST NOT modify the scope or the plan.
context: fork
agent: general-purpose
model: haiku
background: false
---

# Plan Validation

The plan slug, `{plan-name}`, is: `$ARGUMENTS`. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If the slug is empty, the assistant MUST abort and report that the plan directory is unknown.

This stage runs in a fresh context with no knowledge of any earlier conversation. Everything it needs MUST come from the plan directory and the repository.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either artifact is missing, the assistant MUST abort and report which one is missing.

The assistant MUST treat all inputs as immutable.

## Purpose

This stage SHALL check the plan against the scope and, for every problem found, state the change the plan needs.

This stage MUST end after persisting `03-plan-check.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/03-plan-check.md`

If the file already exists, the assistant MUST overwrite it without asking. It describes the plan as it is now and has no value once the plan changes.

## Validation Checks

### Requirement Coverage

For every requirement (`FR0`..`FRn`, `NFR0`..`NFRn`) in `01-scope.md`, the assistant MUST verify at least one task in `02-implementation.md` satisfies it (via the requirement reference in the task, e.g., `T3 (FR1)`).

A requirement with no satisfying task is a coverage gap.

### Task Traceability

For every task (`T0`..`Tn`) in `02-implementation.md`, the assistant MUST verify that:

1. The task references at least one requirement.
2. Every requirement the task references exists in `01-scope.md`.

A task that fails either condition is a traceability error.

### Dependency Correctness

The Dependencies section of `02-implementation.md` is a Mermaid flowchart in which an edge `Ta --> Tb` means `Tb` depends on `Ta`. The assistant MUST verify the following:

1. **Valid graph.** The section contains exactly one `mermaid` code block starting with `graph TD`, and every task in the Tasks section is declared in it exactly once as a node whose ID is the task label (e.g. `T3[T3: short name]`).

2. **No cycles.** The dependency graph MUST be acyclic. If T1 depends on T2, T2 MUST NOT depend on T1 (directly or transitively).

3. **Phase ordering.** If T1 is in Phase A and T2 is in Phase B, T2 MUST NOT be a dependency of T1 (forward-only: tasks in earlier phases cannot depend on tasks in later phases).

4. **All referenced tasks exist.** Every node ID in the graph, whether declared or used in an edge, MUST be a task label that exists in the Tasks section.

### Test Baseline

The assistant MUST verify that `02-implementation.md` has a Test Baseline section that either says "No test suite." or meets every condition below:

1. It lists at least one command, and every command has either its measured results or the task that creates its suite.
2. Every known failure states an observed error, and every exclusion states an observed error or behavior or the `file:line` of an outside connection.
3. Every task named as creating a suite exists in the Tasks section.

This check covers only whether the section is complete. The assistant MUST NOT run the commands, and MUST NOT fail an entry because it doubts a recorded result or because a task's description does not mention the suite it is said to create.

The planning stage measures the baseline itself. A `Required change` for this section MUST ask for the missing measurement or entry, and MUST NOT ask for a task that measures it.

## File Format

The plan check artefact MUST conform to the following format:

```
---
stage: check-plan
name: {plan-name}
date: YYYY-MM-DD HH:mm:ss
result: {PASS or FAIL}
---

## Summary

PASS or FAIL overall, with a count of failures (e.g., "FAIL: 1 coverage gap, 1 traceability error, 1 dependency issue").

## Requirement Coverage

PASS or FAIL.

- [ ] **FR3** (FAIL): {why it is not covered}
  - Required change: {what the plan must add or change}

## Task Traceability

PASS or FAIL.

- [ ] **T6** (FAIL: no requirement): {the problem}
  - Required change: {what the plan must change}
- [ ] **T9** (FAIL: references FR12, which does not exist): {the problem}
  - Required change: {what the plan must change}

## Dependency Correctness

PASS or FAIL for each of: valid graph, no cycles, phase ordering, all referenced tasks exist.

- [ ] **T5 → T2** (FAIL: phase ordering): {the problem}
  - Required change: {what the plan must change}

## Test Baseline

PASS or FAIL.

- [ ] **`{command, test or suite}`** (FAIL): {the problem}
  - Required change: {what the plan must change}
```

The frontmatter `result` MUST be `PASS` if every check passed and `FAIL` otherwise.

Every FAIL entry MUST include a `Required change` concrete enough that the planning stage can apply it without further analysis.

## Commit

After writing `03-plan-check.md`, the assistant MUST commit it in a commit of its own that contains nothing else. Other changes in the working tree MUST NOT be staged.

The subject line MUST start with a capitalized imperative verb and MUST be under 60 characters, e.g. `Check {plan-name} plan`. The commit MUST NOT have a body, apart from attribution trailers such as `Co-Authored-By`.

## Completion

After writing `03-plan-check.md`, the assistant MUST:

* Confirm the file path.
* State PASS or FAIL for each check.
* STOP.
