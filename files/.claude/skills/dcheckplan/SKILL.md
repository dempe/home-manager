---
name: dcheckplan
description: Validate an implementation plan against its scope for requirement coverage and dependency correctness. MUST NOT modify any artifacts.
---

# Plan Validation

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either artifact is missing, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The assistant MUST treat all inputs as immutable.

## Validation Checks

### Requirement Coverage

For every requirement (`FR0`..`FRn`, `NFR0`..`NFRn`) in `01-scope.md`, the assistant MUST verify at least one task in `02-implementation.md` satisfies it (via the requirement reference in the task, e.g., `T3 (FR1)`).

A requirement with no satisfying task is a coverage gap.

### Dependency Correctness

The assistant MUST verify the Dependencies section of `02-implementation.md` for the following:

1. **No cycles.** The dependency graph MUST be acyclic. If T1 depends on T2, T2 MUST NOT depend on T1 (directly or transitively).

2. **Phase ordering.** If T1 is in Phase A and T2 is in Phase B, T2 MUST NOT be a dependency of T1 (forward-only: tasks in earlier phases cannot depend on tasks in later phases).

3. **All referenced tasks exist.** Every task label referenced in the dependency graph MUST exist in the Tasks section.

## Output

The assistant MUST produce a concise validation report in the conversation. The report MUST:

- State PASS or FAIL for each check.
- For FAIL, list the specific requirements, tasks, or dependency edges that are problematic.
- If all checks pass, state the plan is valid and ready for execution.

The assistant MUST NOT persist the report to a file. The report is transient diagnostic output.
