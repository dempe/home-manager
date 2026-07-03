---
name: dcheckchange
description: Validate the unstaged diff for a specific task against the plan. Requires a task number (e.g., T3). MUST NOT make code changes.
---

# Task Diff Check

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

The assistant MUST also derive a task number (e.g., `T0`, `T3`) from the user's request.

If either the plan name or the task number is missing, the assistant MUST halt and ask the user to provide both before proceeding.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either artifact is missing, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The assistant MUST also read `.agents/plans/{plan-name}/03-findings.md` if it exists.

The assistant MUST treat all inputs as immutable.

## Procedure

The assistant MUST run `git diff` to capture all unstaged changes in the working tree.

The assistant MUST locate the specified task in `02-implementation.md` and identify which requirement(s) it satisfies and which phase it belongs to.

The assistant MUST then evaluate whether the unstaged diff is consistent with the task's stated goal and the requirement(s) it satisfies. The evaluation MUST address:

1. **Alignment** — do the changes look like they serve the task's described goal?
2. **Containment** — do the changes stay within the scope of this task, or is there unrelated work mixed in (creep)?
3. **Completeness** — does the diff plausibly cover what the task describes, or is significant work missing?
4. **Bugs** — do the changes introduce any apparent bugs, logic errors, or regressions?

The assistant MUST NOT demand certainty. "Likely aligned" / "Possible creep" is sufficient.

## Output

The assistant MUST produce a report in the conversation. The report MUST include:

- **Task** — the task label, description, and a requirements table:

  | Requirement | Satisfied | Files |
  |-------------|-----------|-------|
  | FR0         | true      | src/a.ts, src/b.ts |
  | NFR1        | false     | — |

  The `Satisfied` column MUST be derived from the diff, not from checkboxes in `02-implementation.md`. If the diff contains code addressing a requirement, mark it `true` regardless of the checkbox state. If no diff content plausibly addresses the requirement, mark it `false`.

- **Alignment** — ALIGNED, PARTIALLY ALIGNED, or MISALIGNED, with a brief explanation.
- **Creep** — any changed files in the diff that do not appear to relate to the task.
- **Gaps** — any apparent work the task describes that is not visible in the diff.
- **Bugs** — any apparent bugs, logic errors, or regressions found in the diff.

The report MUST end with a one-line verdict: **PASS** or **FAIL**.

If bugs, creep, or gaps are reported, the verdict MUST be **FAIL**.

## Persistence

The assistant MUST persist the report to `.agents/plans/{plan-name}/task-checks/task-{task-id}-{n}.md`, where `{n}` is an auto-incrementing integer starting at 1.

To determine `{n}`, the assistant MUST inspect the `.agents/plans/{plan-name}/task-checks/` directory for existing files matching `task-{task-id}-*.md` and pick the next available number.

The assistant MUST create the `task-checks/` directory if it does not already exist.
