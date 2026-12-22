---
name: dexecuteplan
description: Execute a full implementation plan for a project based on a user-provided slug
---

# Full Plan Implementation

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`
- `.agents/plans/{plan-name}/03-plan-check.md`

If either the scope or the implementation artifact do not exist, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The plan MUST have passed validation before any task is executed. The assistant MUST abort and tell the user to run `/dcheckplan` if `03-plan-check.md` is missing, or if its frontmatter `date` is earlier than the `date` of `02-implementation.md`. If `03-plan-check.md` reports any FAIL, the assistant MUST abort and tell the user to run `/dplan` to revise the plan.

The assistant MUST treat `01-scope.md`, `02-implementation.md` and `03-plan-check.md` as immutable (EXCEPT for checkboxes in `02-implementation.md`). Checking a box MUST NOT change the frontmatter `date` of `02-implementation.md`.

## Standard Output Files Independent of Implementation

- If this stage requires ANY temporary scripts, these scripts MUST be written to `.agents/plans/{plan-name}/artifacts/scripts/`.
- If this stage requires ANY temporary data or measurements, these data MUST be written to `.agents/plans/{plan-name}/artifacts/data/`.

## TDD-driven Implementation

The agent MUST respect the ordering constraints defined in the Dependencies section of `02-implementation.md`. Phases MUST be completed sequentially, and tasks within each phase MUST be executed in dependency order.

Tasks already checked in `02-implementation.md` are complete and MUST NOT be executed again. Execution MUST start at the first unchecked task in dependency order. If every task is already checked, the agent MUST report that there is nothing to execute and STOP.

For each implementation task, the agent MUST:

1. Create or identify a failing test.
2. Implement the minimum change required.
3. Verify the test passes.
4. Refactor if appropriate.
5. Verify all relevant tests pass.

If no automated test can reasonably be created, document the reason and perform the smallest possible verification procedure.

After completing a task and verifying all relevant tests pass, the corresponding checkbox in `02-implementation.md` MUST be checked before proceeding to the next task.

## Commits

Each task MUST be committed on its own, once its tests pass and its checkbox is checked, before the next task begins. The commit MUST include the task's changes and the checkbox update in `02-implementation.md`, and nothing else.

Every commit made by this skill MUST have a body. The body MUST be exactly one line naming the plan, the task, and the requirement(s) it satisfies, as listed for that task in `02-implementation.md`:

```
{plan-name}: Tn solves FRm
```

When a task satisfies several requirements, list them all, e.g. `{plan-name}: T4 solves FR2, NFR1`.

The subject line MUST start with a capitalized imperative verb describing the change and MUST be under 60 characters, e.g. `Reject orders older than 14 days`. One blank line MUST separate the subject from the body.

The commit message MUST NOT contain anything beyond the subject and that one body line: no further paragraphs, trailers, or attribution such as `Co-Authored-By`.

## Completion

Implementation is complete when:

- Every checkbox in 02-implementation.md is checked.
- All tests introduced during implementation pass, and all relevant existing tests continue to pass.

## Reporting

When a phase (or the requested scope of work) is finished, the assistant MUST report in this format:

1. A one-line status: which phase finished, the commit(s) made (if any), the overall test result, and whether anything was deployed.

2. One entry per task executed, in execution order, as a Markdown table with these columns:

   | Task | Red | Change | Tests |
   |---|---|---|---|
   | **T4** short task name | how the new test failed before the change (e.g. "module not found", "404", "query had no lower bound") | what was changed, naming the files and the behavior | how many tests cover it and what they assert |

   - **Task**: the task label in bold plus a short name.
   - **Red**: the observed failure, not a restatement of the test. If no automated test was reasonable, write "no automated test" and name the smaller verification performed instead.
   - **Change**: the files touched and the behavior change, in plain words.
   - **Tests**: the number of tests and what they check. For a full-suite run, give the pass count (e.g. "full suite, 14/14").

3. An overall summary of the work completed in the phase: the notable constraints that were honored (e.g. untouched areas, no internal plan IDs in client code), deviations from the plan and their reason, and any open issues or risks discovered.

4. **What's next**: the next phase or task from `02-implementation.md` in one or two sentences, including any go-ahead or input the user must give first.
