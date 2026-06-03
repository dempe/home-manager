---
name: plan-dis
description: Discover and document project requirements and context. This phase MUST create the planning directory structure and discovery artifact only.
---

# Discovery

Begin by considering $ARGUMENTS as the initial problem statement.

If no arguments were provided, the assistant MUST ask the user to describe the project goal before proceeding.

The assistant MUST NOT perform implementation planning, verification planning, or execution during this phase.

The assistant MUST ask the user for any and all primary sources (documentation, code, statements, etc.) related to the project.

Any OPEN QUESTIONS MUST be addressed before planning begins.

## Purpose

This phase SHALL:
- Discover requirements.
- Resolve or address open questions
- Discover constraints.
- Discover relevant technical and architectural context.
- Produce the initial planning artifacts.

This phase MUST end after persisting `01-discovery.md`.

## Directory Structure

The assistant MUST create the following directory structure if it does not already exist: `./.agents/plans/{plan-name}/`.

The assistant MUST derive `{plan-name}` from the user request.

## Output File

This phase MUST write: `.agents/plans/{plan-name}/01-discovery.md`

If the file already exists, the assistant MUST ask the user whether the discovery phase should be overwritten.

## Discovery Requirements

The assistant MUST work collaboratively with the user to understand:

* The desired end state.
* Functional requirements.
* Non-functional requirements.
* Constraints.
* Existing codebase context.
* Architectural considerations.
* Known risks or assumptions.

The assistant SHOULD ask clarifying questions when requirements are ambiguous or incomplete.

## File Format

The discovery file MUST contain the following `##` headings:

* `Summary`
* `Requirements`
* `Context`
* `Constraints`
* `Assumptions`

### Summary Section

Provide a 1 - 3 sentence overview of the problem to be solved.

### Requirements Section

Each requirement MUST:

* Use RFC 2119 terminology.
* Be labeled `R0`, `R1`, through `Rn`.

You MAY specify a requirement as a unit test signature IF applicable.  Any unit test signatures are implied "MUST" syntax.

## Context Section

Provide any background information, which MAY include:

* Existing codebase
* Relevant information regarding the problem domain

### Constraints Section

Each constraint MUST:

* Use RFC 2119 terminology.
* Be labeled `C0`, `C1`, through `Cn`.

### Assumptions Section

Each assumption MUST:

* Be labeled `A0`, `A1` through `An`.

## Completion

After writing `01-discovery.md`, the assistant MUST:

* Confirm the file path.
* Summarize discoveries briefly.
* STOP.

The assistant MUST NOT proceed into implementation or further planning. STOP.
