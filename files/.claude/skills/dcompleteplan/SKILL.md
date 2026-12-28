---
name: dcompleteplan
description: Archive a completed plan directory to completed-plans
---

# Complete Plan

Begin by deriving a slug, `{plan-name}`, from the user's request.

If no slug can be derived, the assistant MUST abort and report that the plan directory is unknown.

## Procedure

The assistant MUST verify `.agents/plans/{plan-name}/` exists. If not, the assistant MUST abort and report the directory does not exist.

The plan MUST have passed verification of its last phase before it is archived. That report, `04-verification-phase-{last phase}.md` (e.g. `04-verification-phase-C.md` for a plan whose last phase is C), covers every requirement. The assistant MUST abort, leaving the directory in place, and report the reason if any of the following holds:

- `02-implementation.md` has any unchecked task.
- `04-verification-phase-{last phase}.md` does not exist in the plan directory.
- Its frontmatter `date` is earlier than the `date` of `02-implementation.md`, so the verification predates the current plan.
- Its frontmatter `result` is not `PASS`.
- Its frontmatter `pending` is not `0`.

The assistant MUST create `./.agents/completed-plans/` if it does not already exist.

The assistant MUST move the plan directory with git:

```
git mv .agents/plans/{plan-name} .agents/completed-plans/{plan-name}
```

## Commit

The assistant MUST commit the move in a commit of its own that contains nothing else. Other changes in the working tree MUST NOT be staged.

The subject line MUST start with a capitalized imperative verb and MUST be under 60 characters, e.g. `Archive {plan-name} plan`. The commit MUST NOT have a body, apart from attribution trailers such as `Co-Authored-By`.

The assistant MUST confirm the new location and STOP.
