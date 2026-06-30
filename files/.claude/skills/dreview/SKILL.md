---
name: dreview
description: Review changes against the current plan for alignment, constraint violations, and creep. Accepts an optional commit reference. MUST NOT make code changes.
---

# Diff Review

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

The user MAY provide an optional commit reference (branch, tag, commit hash, or `HEAD~n`). If provided, the diff compares the working tree against that reference. If omitted, the diff captures unstaged changes in the working tree.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following files exist:

- `.agents/plans/{plan-name}/01-scope.md`
- `.agents/plans/{plan-name}/02-implementation.md`

If either artifact is missing, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The assistant MUST also read `.agents/plans/{plan-name}/03-findings.md` if it exists.

The assistant MUST treat all inputs as immutable.

## Procedure

The assistant MUST run `git diff <ref>` if a commit reference was provided, or `git diff` (unstaged changes) otherwise. The diff scope covers the working tree against the specified base.

For each changed file, the assistant MUST:

1. Identify which task(s) from `02-implementation.md` the change is most likely associated with (all tasks, checked or unchecked).
2. Identify which requirement(s) each implicated task satisfies.
3. If a change cannot plausibly be mapped to any task, flag it as potential creep.

The assistant MUST NOT demand certainty in change-to-task mappings. "Likely maps to T3 (FR1)" is sufficient.

## Review Checks

### Change Alignment

The assistant MUST report:

- Each changed file and the tasks/requirements it likely satisfies.
- Any files changed that cannot be mapped to any known task (potential creep).
- Any tasks in `02-implementation.md` that have no corresponding changes (may indicate incomplete work).

### Constraint Compliance

For each constraint (`C0`..`Cn`) in `01-scope.md`, the assistant MUST assess whether any change in the diff appears to violate it. If a constraint is clearly domain-specific and cannot be assessed from the diff alone (e.g., "no data leaves the EU"), note it as unchecked rather than assuming compliance.

### Finding Resolution

If `03-findings.md` exists, the assistant MUST check whether any recorded finding is addressed by the diff. Report each finding as resolved, partially addressed, or unresolved.

## Output

The assistant MUST produce a review report in the conversation. The report MUST include:

- **Change-to-task mapping** — file → likely task(s) → requirement(s)
- **Creep** — files with no plausible task mapping
- **Gaps** — tasks with no corresponding changes
- **Constraint violations** — any diff content that breaches a constraint
- **Finding resolution** — status of each finding from `03-findings.md`

The report MUST end with a one-line verdict: **ALIGNED**, **MOSTLY ALIGNED**, or **MISALIGNED**.

The assistant MUST NOT persist the report to a file.
