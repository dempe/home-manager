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

If either the scope or the implementation artifact do not exist, the assistant MUST abort and instruct the user to complete the respective stage(s) first.

The assistant MUST treat both `01-scope.md` and `02-implementation.md` as immutable (EXCEPT for checkboxes in `02-implementation.md`).

## Standard Output Files Independent of Implementation

- If this stage requires ANY temporary scripts, these scripts MUST be written to `.agents/plans/{plan-name}/artifacts/scripts/`.
- If this stage requires ANY temporary data or measurements, these data MUST be written to `.agents/plans/{plan-name}/artifacts/data/`.

## TDD-driven Implementation

The agent MUST respect the ordering constraints defined in the Dependencies section of `02-implementation.md`. Phases MUST be completed sequentially, and tasks within each phase MUST be executed in dependency order.

For each implementation task, the agent MUST:

1. Create or identify a failing test.
2. Implement the minimum change required.
3. Verify the test passes.
4. Refactor if appropriate.
5. Verify all relevant tests pass.

If no automated test can reasonably be created, document the reason and perform the smallest possible verification procedure.

After completing a task and verifying all relevant tests pass, the corresponding checkbox in `02-implementation.md` MUST be checked before proceeding to the next task.

## Code and internal planning references

The agent MUST ask the user if this code is being shipped to a client.

IF the code is for a client, it (and any comments) MUST NOT reference internal planning documents or their identifiers — requirement IDs (`FR0`/`NFR5`), risks (`K5`), task numbers (`T12`). The client owns the code but has no knowledge of those documents (which often aren't even in source control).

**Why:** Those references are meaningless and confusing to the client who receives the code. Traceability is for the developer and the user, not the deliverable.

**How to apply:** Write comments that explain behavior on its own terms ("persist the mapping before redirecting so it survives a dyno restart" — not "persist the mapping (R2)"). Keep requirement traceability in the planning docs, never in source.

On the other hand, IF the code is NOT for a client, but is a personal project for the user, then the agent MUST use planning references (including the plan slug as there may be other plans). For example, `improve-page-loading-speed T1: obtain PSI API key`.

These references are very useful to the user, but not at all useful to a client. That is why it's imperative that the agent ASK if the project is for a client or for the user, and use internal planning references accordingly.

## Architecture Decision Records 

Create the directory, `./.agents/docs/adrs/` (relative to the project root), if it does not yet exist.

Each file here records one **non-obvious** design decision — the kind of choice whose rationale isn't apparent from the code alone and that a future maintainer would otherwise have to reverse-engineer (or worse, "fix" by reverting).

Records are immutable once accepted: to change a decision, add a new ADR that supersedes the old one (note it in both).

### ADR File Format:

```
---
title: {title}
status: {proposed, accepted, rejected, deprecated, superseded}
superseded_by: {NNNN}
---

# Context

What motivates this decision?

# Decision

What are we proposing and/or implementing?

# Consequences

What becomes easier or more difficult to do because of this change?
```

### ADR Filename Convention

Each ADR filename MUST

- Start with 4 digits that indicate its number.
- Use all lowercase letters.
- Be joined by hyphens.
- Use the `.md` file extension.

E.g.,

- `0001-successurl-as-proof-of-payment.md`
- `0002-draft-order-creation.md`

## Completion

Implementation is complete when:

- Every checkbox in 02-implementation.md is checked.
- All tests introduced during implementation pass, and all relevant existing tests continue to pass.
- ADRs have been created for any discoveries or design decisions made during implementation.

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
