---
name: plan-imp
description: Produce a detailed implementation plan from an existing discovery artifact. This phase MUST NOT modify discovery artifacts and MUST NOT begin implementation.
---

# Implementation Planning Phase

Begin by considering $ARGUMENTS as a slug, `{plan-name}` to the plan directory in `./.agents/plans/{plan-name}/`.

If no argument was provided, the assistant MUST ask for the plan directory path before proceeding.

## Required Inputs

The assistant MUST verify that the following file exists: `.agents/plans/{plan-name}/01-discovery.md`.

If the discovery artifact does not exist, the assistant MUST abort and instruct the user to complete the discovery phase first.

## Immutable Inputs

The assistant MUST treat `01-discovery.md` as immutable.

The assistant MUST NOT:

* Rewrite requirements.
* Rewrite constraints.
* Rewrite assumptions.
* Modify discovery artifacts in any way.

If discovery defects are identified, the assistant MUST ask the user to revisit the discovery phase separately.

## Purpose

This phase SHALL:

* Design a tenable implementation strategy.
* Break work into phases and tasks.
* Identify dependencies and risks.
* Produce implementation sequencing.

This phase MUST end after persisting `02-implementation.md`.

## Output File

This phase MUST write: `.agents/plans/{plan-name}/02-implementation.md`.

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

The implementation file MUST contain the following `##` headings:

* `Summary`
* `Architecture`
* `Implementation Phases`
* `Tasks`
* `Dependencies`
* `Risks`

### Summary Section

A 1 - 3 sentence overview of the proposed solution.


### Phases Section

A list of major implementation phases. It MAY be only one phase if the project is sufficiently simple.

All phases MUST:

* Be labeled with a letter (e.g., `Phase A` for the first phase).
* Include a brief description of the phase's goal.
* Be checkboxes.

### Tasks Section

A task is anything required to meet the stated requirements in `01-discovery.md`. A task MAY be a dependency, code change, artefact, etc.

All implementation tasks MUST:

* Be checkboxes.
* Be labeled `T0` through `Tn`.
* Be grouped according to phase where each phase is a separate subheading.

### Risks Section

A bulleted list of risks, such that each risk MUST:

* Be labeled `K0`, `K1`, through `Kn`.

## Completion

After writing `02-implementation.md`, the assistant MUST:

* Confirm the file path.
* Summarize the implementation approach briefly.
* STOP.

The assistant MUST NOT proceed into verification planning or execution.
