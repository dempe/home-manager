---
name: dplan
description: Produce a detailed implementation plan from an existing discovery artifact, revise it to fix problems found by plan validation, or extend it with tasks for requirements that failed verification. This stage MUST NOT modify discovery artifacts and MUST NOT begin implementation.
---

# Planning Stage

Begin by deriving a slug, `{plan-name}`, from the user's request. Use it to locate the plan directory at `./.agents/plans/{plan-name}/`.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following file exists: `.agents/plans/{plan-name}/01-scope.md`.

If the discovery artifact does not exist, the assistant MUST abort and instruct the user to complete the scoping stage first.

## Immutable Inputs

The assistant MUST treat `01-scope.md` as immutable.

The assistant MUST NOT modify scope in any way.

If defects in the scope are identified, the assistant MUST ask the user to revisit the scoping stage separately.

## Purpose

This stage SHALL:

* Design a viable implementation strategy.
* Break work into phases and tasks.
* Identify dependencies.
* Produce implementation sequencing.

This stage MUST end after persisting `02-implementation.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/02-implementation.md`.

If the file already exists, the assistant MUST check the modes below in order: Revision Mode, then Fix-up Mode. If neither applies, the assistant MUST ask whether `02-implementation.md` should be overwritten.

In either mode, the assistant MUST update the `date` in the frontmatter of `02-implementation.md` to the current time.

## Revision Mode

Revision Mode applies when `03-plan-check.md` exists, reports at least one FAIL, and its frontmatter `date` is later than the `date` of `02-implementation.md`.

If `03-plan-check.md` reports a FAIL but its `date` is earlier than that of `02-implementation.md`, the check is out of date. The assistant MUST NOT change the plan. It MUST tell the user to run `/dcheckplan` again, and STOP.

In Revision Mode, the assistant:

* MUST NOT ask whether to overwrite `02-implementation.md`.
* MUST treat `03-plan-check.md` as immutable, like `01-scope.md`.
* MUST apply every `Required change` in `03-plan-check.md` to `02-implementation.md`, editing it in place.
* MUST NOT change tasks that are already checked, since they have been executed. Unchecked tasks, phases with no checked tasks, and dependency entries between unchecked tasks MAY be added, changed, or removed.
* MUST keep the plan describing the work as it now stands, with no notes about what was revised or why.

If a `Required change` cannot be applied without changing a checked task or `01-scope.md`, the assistant MUST NOT apply it. It MUST tell the user which change is blocked and why, and STOP.

## Fix-up Mode

Fix-up Mode applies when `02-implementation.md` and `04-verification.md` both exist in the plan directory and `04-verification.md` lists at least one requirement as FAIL.

If those conditions hold but `02-implementation.md` still has unchecked tasks, the FAILs have already been planned for. The assistant MUST NOT append tasks or offer to overwrite the plan. It MUST tell the user to run `/dexecuteplan` and then `/dcheckimpl`, and STOP.

In Fix-up Mode, the assistant:

* MUST NOT ask whether to overwrite `02-implementation.md`.
* MUST treat `04-verification.md` as immutable, like `01-scope.md`.
* MUST NOT change any existing phase, task, checkbox, or dependency entry in `02-implementation.md`. Changes are append-only.
* MUST append exactly one new phase, labeled with the letter after the last existing phase, whose tasks together address every FAIL requirement.
* MUST label the new tasks continuing from the highest existing task number, in the same task format, each referencing the requirement(s) it addresses.
* MUST append dependency entries for the new tasks, which MAY depend on existing tasks.
* MUST describe the new phase by what it accomplishes, not as a correction of earlier work.

If a FAIL stems from a defective requirement in `01-scope.md` rather than from missing or incorrect implementation, the assistant MUST NOT append tasks for it. It MUST instead tell the user to revisit the scope with `/dscope`, and STOP.

## Planning Requirements

The assistant MUST collaborate with the user regarding:

* Architectural approach.
* Technology choices.
* Task sequencing.
* Risk tradeoffs.
* Migration considerations.
* Operational concerns.

## File Format

The implementation file MUST conform to the following example format:

```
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

## Dependencies

A dependency graph describing the inter-task ordering constraints. Each entry MUST reference task labels (`T0`, `T1`, etc.) and describe the blocking relationship.

Installing software dependencies (packages, libraries, toolchains) MUST be captured as tasks in the Tasks section, not here.

```

## Completion

After writing `02-implementation.md`, the assistant MUST:

* Confirm the file path.
* Summarize the implementation approach briefly.
* STOP.

In Fix-up Mode, the assistant MUST instead confirm the file path, list the appended phase and its tasks, and STOP.

In Revision Mode, the assistant MUST instead confirm the file path, list each change made to the plan, tell the user to run `/dcheckplan` again, and STOP.

The assistant MUST NOT proceed into verification planning or execution of the proposed plan.
