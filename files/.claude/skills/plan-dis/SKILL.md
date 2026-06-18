---
name: plan-dis
description: Scope and document project requirements and context based on user-provided Markdown file
---

# Scope

The goal of this skill is to take a loosely specified problem (given in `./.agents/plans/{plan-name}/00-problem.md`), and generate a more formal specification of the problem in terms of function and non-functional requirements and context (which MAY include an existing codebase).

A slug should be derived from the user's request.  Let's call it `{plan-name}`. Use that slug to find a file, `./.agents/plans/{plan-name}/00-problem.md`.

If no arguments were provided, the assistant MUST ask the user to describe the project goal before proceeding.

The assistant MUST NOT perform implementation planning, verification planning, or execution during this phase.

## Purpose

This phase SHALL:

- Discover requirements.
- Resolve or address open questions
- Discover constraints.
- Discover relevant technical and architectural context.
- Produce the initial planning artifacts.

This phase MUST end after persisting `01-scope.md`.

## Directory Structure

The assistant MUST create the following directory structure if it does not already exist: `./.agents/plans/{plan-name}/`.

The assistant MUST derive `{plan-name}` from the user request.

## Output File

This phase MUST write: `.agents/plans/{plan-name}/01-scope.md`

If the file already exists, the assistant MUST ask the user whether the discovery phase should be overwritten.

## Discovery Requirements

The assistant MUST work collaboratively with the user to understand:

* The desired end state.
* Functional requirements.
* Non-functional requirements.
* Constraints.
* Existing codebase context.
* Architectural considerations.
* Known assumptions.

The assistant SHOULD ask clarifying questions when requirements are ambiguous or incomplete.

## File Format

The scope artefact MUST conform to the following format:

```
## Summary
## Requirements
### Functional Requirements
### Non-Functional Requirements
## Context
## Constraints
## Risks
## Assumptions
```

### Summary Section

Provide a 1 - 3 sentence overview of the problem to be solved.

### Requirements Section

Each requirement MUST:

* Use RFC 2119 terminology.
* Be labeled `FR0`, `FR1`, through `FRn` for functional requirements, and `NFR0`, `NFR1`, through `NFRn` for non-functional requirements.

You MAY specify a requirement as a unit test signature IF applicable.  Any unit test signatures are implied "MUST" syntax.

You MUST separate requirements into functional and non-functional requirements.

## Context Section

Provide any background information, which MAY include:

* Existing codebase
* Relevant information regarding the problem domain

### Constraints Section

Each constraint MUST:

* Use RFC 2119 terminology.
* Be labeled `C0`, `C1`, through `Cn`.

### Risks Section

Each risk MUST:

* Be labeled `K0`, `K1`, through `Kn`.
* Describe the potential impact if the risk materializes.

### Assumptions Section

Each assumption MUST:

* Be labeled `A0`, `A1` through `An`.

## Completion

After writing `01-scope.md`, the assistant MUST:

* Confirm the file path.
* Summarize discoveries briefly.
* STOP.

The assistant MUST NOT proceed into implementation or further planning. STOP.
