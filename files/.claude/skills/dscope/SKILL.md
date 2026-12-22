---
name: dscope
description: Scope and document project requirements and context based on user-provided Markdown file
---

# Scope

The goal of this skill is to take a loosely specified problem, and generate a more formal specification of the problem in terms of function and non-functional requirements and context (which MAY include an existing codebase).

A slug should be derived from the user's request.  Let's call it `{plan-name}`. Use that slug to find a file, `./.agents/plans/{plan-name}/00-problem.md`. Alternatively, there may be a `resources` directory with the problem description in the plan directory.

If no arguments were provided, the assistant MUST STOP and ask the user to describe the project goal before proceeding.

The assistant MUST NOT perform implementation planning, verification planning, or execution during this stage.

## Purpose

This stage SHALL:

- Discover requirements.
- Resolve or address open questions
- Discover relevant technical and architectural context.
- Produce the initial planning artifacts.

This stage MUST end after persisting `01-scope.md`.

## Directory Structure

The assistant MUST create the following directory structure if it does not already exist: `./.agents/plans/{plan-name}/`.

The assistant MUST derive `{plan-name}` from the user request.

## Output File

This stage MUST write: `.agents/plans/{plan-name}/01-scope.md`

If the file already exists, the assistant MUST ask the user whether the scoping stage should be overwritten.

## Discovery Requirements

The assistant MUST work collaboratively with the user to understand:

* The desired end state.
* Functional requirements.
* Non-functional requirements.
* Existing codebase context.
* Architectural considerations.
* Known assumptions.

The assistant SHOULD ask clarifying questions when requirements are ambiguous or incomplete.

## File Format

The scope artefact MUST conform to the following format:

```
--- 
stage: scope
name: {plan-name}
date: YYYY-MM-DD HH:mm:ss 
--- 

## Summary

Provide a 1 - 3 sentence overview of the problem to be solved.

## Requirements

Each requirement MUST:

* Use RFC 2119 terminology.
* Be labeled `FR0`, `FR1`, through `FRn` for functional requirements, and `NFR0`, `NFR1`, through `NFRn` for non-functional requirements.
* Be as **atomic** as possible. This makes them individually testable, traceable, and can be accepted/rejected independently; bundled requirements hide scope and make verification ambiguous. Be very wary of the word "and" in your stated requirement.
* Be separated cleanly into functional and non-functional.

### Functional

### Non-Functional

## Context

Provide any background information, which MAY include:

* Existing codebase
* Relevant information regarding the problem domain

## Risks

Each risk MUST:

* Be labeled `K0`, `K1`, through `Kn`.
* Describe the potential impact if the risk materializes.

## Assumptions

Each assumption MUST:

* Be labeled `A0`, `A1` through `An`.
```

## Commit

After writing `01-scope.md`, the assistant MUST commit it in a commit of its own that contains nothing else. Other changes in the working tree MUST NOT be staged.

The subject line MUST start with a capitalized imperative verb and MUST be under 60 characters, e.g. `Scope {plan-name}`. The commit MUST NOT have a body, trailers, or attribution such as `Co-Authored-By`.

## Completion

After writing `01-scope.md`, the assistant MUST:

* Confirm the file path.
* Summarize discoveries briefly.
* STOP.

The assistant MUST NOT proceed into implementation or further planning. STOP.
