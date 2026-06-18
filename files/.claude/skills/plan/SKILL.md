---
name: plan
description: Produce a detailed implementation plan from an existing discovery artifact. This stage MUST NOT modify discovery artifacts and MUST NOT begin implementation.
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
* Identify dependencies and risks.
* Produce implementation sequencing.

This stage MUST end after persisting `02-implementation.md`.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/02-implementation.md`.

If the file already exists, the assistant MUST ask whether it should be overwritten.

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
stage: execution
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

- [ ] **Phase A**: {description}
- [ ] **Phase B**: {description}
... etc.

## Tasks

A task is anything required to meet the stated requirements in `01-scope.md`. A task MAY be a dependency, code change, artifact, etc.

All implementation tasks MUST:

* Be checkboxes.
* Be labeled `T0` through `Tn`.
* Be grouped according to phase where each phase is a separate subheading.
* Include a brief description of the work to be done.
* Reference the requirement(s) it satisfies (e.g., `FR0`, `NFR1`).

### Phase A

- [ ] **T0** (satisfies FR0): {description}
- [ ] **T1** (satisfies NFR1): {description}

### Phase B 

- [ ] **T2** (satisfies FR22): {description}
- [ ] **T3** (satisfies NFR11): {description}

## Dependencies

A dependency graph describing the inter-task ordering constraints. Each entry MUST reference task labels (`T0`, `T1`, etc.) and describe the blocking relationship.

Installing software dependencies (packages, libraries, toolchains) MUST be captured as tasks in the Tasks section, not here.

## Risks

A bulleted list of risks, such that each risk MUST:

* Be labeled `IR0`, `IR1`, through `IRn`.
* Describe the potential impact if the risk materializes.
```

## Completion

After writing `02-implementation.md`, the assistant MUST:

* Confirm the file path.
* Summarize the implementation approach briefly.
* STOP.

The assistant MUST NOT proceed into verification planning or execution of the proposed plan.
