---
name: plan
description: Work with user to create a detailed implementation plan and write it to the specified file. You MUST NOT begin implementation after planning.
---

# Plan

Begin by considering $ARGUMENTS if provided as the initial problem statement. If no arguments were given, ask the user to describe the goal before proceeding to step 1.

All results MUST be written to .agents/plans/!`date +%Y-%m-%d`-{summary-of-goal}.md, hereafter referred to as "the plan file".  Everything in the plan file SHOULD be written in RFC 2119 terminology.

You MUST work together with the user on planning out steps to take for a project, where a "project" is a modification to an existing codebase or a new codebase.

## Planning Process Overview

The planning process will consist of *four* main phases -- Discovery, Implementation, Verification, Gotchas/Open Questions.

After each phase, you MUST write to the plan file with what was determined.

So the full planning process is 8 steps -- the 4 main steps that you discuss with the user and the 4 corresponding "persist" steps where you write discoveries to the plan file.

## Planning Process in Depth

1. Discovery and Research -- you and the user MUST ensure that you fully understand the problem, its requirements, and its context.  This MUST involve analyzing the existing codebase if it exists or talking through an idea if no codebase exists yet.
2. Persist Requirements and Context -- You MUST write the *requirements* that we found during discovery to the plan file.  You MUST write the *context* that we found during discovery to the plan file.
3. Implementation Plan -- you MUST chat with the user again about how to best achieve the requirements that were discovered.
4. Persist Implementation Plan -- you MUST write the `Implementation` section to the plan file based on conversation with user.
5. Verification Plan -- you MUST chat with the user about how to *verify* that the stated requirements have been met.
6. Persist Verification -- you MUST persist the verification plan to the `Verification` section in the plan file.
7. Gotchas and Open Questions -- you MUST chat with the user to discuss any gotchas or open questions.
8. Persist Gotchas and Open Questions -- IF any gotchas or open questions were discovered, you MUST write those to the plan file in their respective sections.

## File Structure

These should all be `##`-level headings in the generated file.

The plan file MUST use RFC 2119 terminology throughout.

- `Summary` -- Summarize the plan at a high level
- `Requirements` -- Describe desired end state via a series of requirements. You SHALL label each requirement `R0` ... `Rn`.
- `Context` -- Describe the context of the problem based on what was discovered in the discovery and research phase.
- `Implementation` -- Tasks to achieve requirements given context. All tasks MUST be checkboxes.  You are encouraged to break this into phases, Phase A ... Phase Z.  You SHALL label each task `T0` ... `Tn`.
- `Verification` -- List steps to take to verify that end state/goal has been achieved. You SHALL use checkboxes. You SHALL label verification steps `V0` ... `Vn`.
- `Gotchas` -- Are there any traps?  Anything confusing? You SHALL label each gotcha `G0` ... `Gn`.
- `Open Questions` -- Was there anything that could not be resolved during research?  You SHALL label each question as `Q0` ... `Qn`

## File output

Create the `.agents/plans/` directories if they don't exist.

After writing the plan file, confirm the path and step count. Then STOP. You MUST NOT begin implementation. You MUST NOT ask if you should start. The user will delegate execution separately.
