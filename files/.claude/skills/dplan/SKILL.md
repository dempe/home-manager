---
name: dplan
description: Produce a detailed implementation plan from an existing discovery artifact, revise it to fix problems found by plan validation, or extend it with tasks for requirements that failed verification. This stage MUST NOT modify discovery artifacts and MUST NOT begin implementation.
---

# Planning Stage

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If no slug can be derived, the assistant MUST abort and report that the plan directory is unknown.

## Required Inputs

The assistant MUST verify that the following file exists: `.agents/plans/{plan-name}/01-scope.md`.

If the discovery artifact does not exist, the assistant MUST abort and report that it is missing.

## Immutable Inputs

The assistant MUST treat `01-scope.md` as immutable.

The assistant MUST NOT modify scope in any way.

If defects in the scope are identified, the assistant MUST report them and STOP.

## Purpose

This stage SHALL:

* Design a viable implementation strategy.
* Break work into phases and tasks.
* Identify dependencies.
* Produce implementation sequencing.

This stage MUST end after persisting `02-implementation.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/02-implementation.md`.

If the file already exists, the assistant MUST check the modes below in order: Revision Mode, then Fix-up Mode. If neither applies, the assistant MUST NOT overwrite the plan. It MUST abort and report that the plan already exists and no revision or fix-up applies.

In either mode, the assistant MUST update the `date` in the frontmatter of `02-implementation.md` to the current time.

## Revision Mode

Revision Mode applies when `03-plan-check.md` exists, its frontmatter `result` is `FAIL`, and its frontmatter `date` is later than the `date` of `02-implementation.md`.

If the `result` of `03-plan-check.md` is `FAIL` but its `date` is earlier than that of `02-implementation.md`, the check is out of date. The assistant MUST NOT change the plan. It MUST report that the check is out of date, and STOP.

In Revision Mode, the assistant:

* MUST treat `03-plan-check.md` as immutable, like `01-scope.md`.
* MUST apply every `Required change` in `03-plan-check.md` to `02-implementation.md`, editing it in place.
* MUST NOT change tasks that are already checked, since they have been executed. Unchecked tasks, phases with no checked tasks, and graph edges between unchecked tasks MAY be added, changed, or removed.
* MUST keep the plan describing the work as it now stands, with no notes about what was revised or why.

If a `Required change` cannot be applied without changing a checked task or `01-scope.md`, the assistant MUST NOT apply it. It MUST report which change is blocked and why, and STOP.

## Fix-up Mode

The plan directory holds one verification report per phase, `04-verification-phase-{phase}.md` (e.g. `04-verification-phase-A.md`). The newest report is the one with the latest frontmatter `date`; its `phase` is called phase X below.

Fix-up Mode applies when the newest report's frontmatter `result` is `FAIL` and its `date` is later than the `date` of `02-implementation.md`.

If those conditions hold but phase X still has unchecked tasks, the failures have already been planned for. The assistant MUST NOT append tasks or offer to overwrite the plan. It MUST report that phase X has unchecked tasks, and STOP.

In Fix-up Mode, the assistant:

* MUST treat the verification reports as immutable, like `01-scope.md`.
* MUST NOT change any existing task or graph edge in `02-implementation.md`, or any checkbox other than phase X's own. Changes are otherwise append-only.
* MUST append tasks to the end of phase X's task list that together address every FAIL requirement and every code review finding in the report.
* MUST label the new tasks continuing from the highest existing task number, in the same task format. Each task MUST reference the requirement(s) it addresses; for a code review finding, these are the requirement(s) the finding names.
* MUST declare the new tasks as labeled nodes in the Mermaid graph, with edges for their dependencies, which MAY be on existing tasks in phase X or earlier phases.
* MUST uncheck phase X's own checkbox in the Phases list, since the phase has work again.

If a FAIL stems from a defective requirement in `01-scope.md` rather than from missing or incorrect implementation, the assistant MUST NOT append tasks for it. It MUST instead report the defective requirement and why it is defective, and STOP.

## Planning Requirements

The assistant MUST work without asking the user anything. It MUST decide the following itself, from `01-scope.md` and the existing codebase, and state the decisions in the Architecture section:

* Architectural approach.
* Technology choices.
* Task sequencing.
* Risk tradeoffs.
* Migration considerations.
* Operational concerns.

## File Format

The implementation file MUST conform to the following example format:

````
--- 
stage: plan
name: {plan-name}
date: YYYY-MM-DD HH:mm:ss
--- 

## Summary

A 1 - 3 sentence overview of the proposed solution.

## Architecture

High-level overview of the proposed architecture.

## Phases

A list of major implementation phases. It MAY be only one phase if the project is sufficiently simple.

All phases MUST:

* Be labeled with a letter (e.g., `Phase A` for the first phase).
* Include a brief description of the phase's goal.
* Be checkboxes.

- [ ] **Phase A**: {name} -- {description}
- [ ] **Phase B**: {name} -- {description}
... etc.

## Dependencies

The inter-task ordering constraints, as a single Mermaid flowchart in a `mermaid` code block. The graph MUST:

* Start with `graph TD`.
* Declare every task as a node exactly once, with the task label as the node ID and a short label: `T0[T0: Add test project]`. Tasks with no dependencies MUST be declared too. Labels MUST be under 40 characters and MUST NOT contain brackets, quotes, or `|`.
* Contain one edge `Ta --> Tb` for each blocking relationship, using node IDs only, meaning `Tb` depends on `Ta` and cannot start until `Ta` is complete.
* Contain nothing else: no subgraphs, styling, or edge labels.

```mermaid
graph TD
  T0[T0: Add test project]
  T1[T1: Characterize predicates]
  T2[T2: Characterize data server]
  T3[T3: Remove placeholder tests]
  T0 --> T1
  T0 --> T2
  T1 --> T3
  T2 --> T3
```

Installing software dependencies (packages, libraries, toolchains) MUST be captured as tasks in the Tasks section, not here.

## Tasks

A task is anything required to meet the stated requirements in `01-scope.md`. A task MAY be a dependency, code change, artifact, etc.

All implementation tasks MUST:

* Be checkboxes.
* Be labeled `T0` through `Tn`.
* Be grouped according to phase where each phase is a separate subheading.
* Include a brief description of the work to be done.
* Reference the requirement(s) it satisfies (e.g., `FR0`, `NFR1`).

### Phase A: {name}

- [ ] **T0** (FR0): {description}
- [ ] **T1** (NFR1): {description}

### Phase B: {name}

- [ ] **T2** (FR22): {description}
- [ ] **T3** (NFR11): {description}

````

## Commit

After writing `02-implementation.md`, the assistant MUST commit it in a commit of its own that contains nothing else. Other changes in the working tree MUST NOT be staged.

The subject line MUST start with a capitalized imperative verb and MUST be under 60 characters, e.g. `Plan {plan-name}`, `Revise {plan-name} plan`, or `Add fix-up tasks to {plan-name} phase B`. The commit MUST NOT have a body, apart from attribution trailers such as `Co-Authored-By`.

## Completion

After writing `02-implementation.md`, the assistant MUST:

* Confirm the file path.
* Summarize the implementation approach briefly.
* STOP.

In Fix-up Mode, the assistant MUST instead confirm the file path, list the tasks appended to phase X, and STOP.

In Revision Mode, the assistant MUST instead confirm the file path, list each change made to the plan, and STOP.

The assistant MUST NOT proceed into verification planning or execution of the proposed plan.
