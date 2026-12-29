---
name: dexecuteplan
description: Execute the current phase of an implementation plan for a project based on a user-provided slug
---

# Phase Implementation

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If no slug can be derived, the assistant MUST abort and report that the plan directory is unknown.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`
- `.agents/plans/{plan-name}/03-plan-check.md`

If either the scope or the implementation artifact does not exist, the assistant MUST abort and report which one is missing.

The plan MUST have passed validation before any task is executed. The assistant MUST abort and report the reason if `03-plan-check.md` is missing, if its frontmatter `date` is earlier than the `date` of `02-implementation.md`, or if its frontmatter `result` is not `PASS`.

The assistant MUST treat `01-scope.md`, `02-implementation.md` and `03-plan-check.md` as immutable (EXCEPT for checkboxes in `02-implementation.md`). Checking a box MUST NOT change the frontmatter `date` of `02-implementation.md`.

## Current Phase

Each run of this skill executes exactly one phase: the **current phase**, which is the first phase in `02-implementation.md` with an unchecked task. If every task is already checked, the agent MUST report that there is nothing to execute and STOP.

If the current phase is not the first phase and none of its tasks is checked yet, the previous phase MUST have passed verification before the current phase starts. The assistant MUST abort and report the reason if `04-verification-phase-{previous phase}.md` is missing, if its frontmatter `date` is earlier than the `date` of `02-implementation.md`, or if its frontmatter `result` is not `PASS`.

When every task in the current phase is checked, the agent MUST check the phase's own checkbox in the Phases list of `02-implementation.md`, report, and STOP. The agent MUST NOT start the next phase.

## Standard Output Files Independent of Implementation

- If this stage requires ANY temporary scripts, these scripts MUST be written to `.agents/plans/{plan-name}/artifacts/scripts/`.
- If this stage requires ANY temporary data or measurements, these data MUST be written to `.agents/plans/{plan-name}/artifacts/data/`.

## TDD-driven Implementation

The agent MUST respect the ordering constraints defined in the Dependencies section of `02-implementation.md`. Tasks within the current phase MUST be executed in dependency order.

Tasks already checked in `02-implementation.md` are complete and MUST NOT be executed again. Execution MUST start at the first unchecked task of the current phase in dependency order.

For each implementation task, the agent MUST:

1. Create or identify a failing test.
2. Implement the minimum change required.
3. Verify the test passes.
4. Refactor if appropriate.
5. Run every `fast` command in the Test Baseline section of `02-implementation.md` whose suite exists, and verify that nothing fails except the known failures listed there. A known failure MUST NOT be worked on unless a task calls for it.

The `slow` commands MUST NOT be run in this stage. They run once per phase, during verification. If a task adds or changes tests in a slow suite, or changes the code they exercise directly, only those tests are run, selected with a filter. A command without a label counts as fast until it is seen to take more than 30 seconds, and as slow after that.

If no automated test can reasonably be created, document the reason and perform the smallest possible verification procedure.

After completing a task and its test runs as described above, the corresponding checkbox in `02-implementation.md` MUST be checked before proceeding to the next task.

## Commits

Each task MUST be committed on its own, once its tests pass and its checkbox is checked, before the next task begins. The commit MUST include the task's changes and the checkbox update in `02-implementation.md`, and nothing else. The phase checkbox, once checked, MUST be included in the commit for the phase's last task.

Every commit made by this skill MUST have a body. The body MUST be exactly one line naming the plan, the task, and the requirement(s) it satisfies, as listed for that task in `02-implementation.md`:

```
{plan-name}: Tn solves FRm
```

When a task satisfies several requirements, list them all, e.g. `{plan-name}: T4 solves FR2, NFR1`.

The subject line MUST start with a capitalized imperative verb describing the change and MUST be under 60 characters, e.g. `Reject orders older than 14 days`. One blank line MUST separate the subject from the body.

The commit message MUST NOT contain anything beyond the subject, that one body line, and any attribution trailers such as `Co-Authored-By`. One blank line MUST separate the body line from the trailers.

## Completion

The run is complete when:

- Every task in the current phase is checked, and so is the phase's own checkbox.
- All tests introduced during the phase pass, and no test in the fast Test Baseline commands fails that is not a known failure. The report MUST name the slow commands left for verification.

## Reporting

When the phase is finished, the assistant MUST report in this format:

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
