---
name: dcompleteplan
description: Archive a completed plan directory to completed-plans
---

# Complete Plan

Begin by deriving a slug, `{plan-name}`, from the user's request.

If no argument was provided, the assistant MUST ask for the plan slug and STOP.

## Procedure

The assistant MUST verify `.agents/plans/{plan-name}/` exists. If not, the assistant MUST abort and report the directory does not exist.

The plan MUST have passed verification before it is archived. The assistant MUST abort, leaving the directory in place, and report the reason if any of the following holds:

- `04-verification.md` does not exist in the plan directory.
- The frontmatter `date` of `04-verification.md` is earlier than the `date` of `02-implementation.md`, so the verification predates the current plan.
- `04-verification.md` reports any requirement as FAIL.

The assistant MUST create `./.agents/completed-plans/` if it does not already exist.

The assistant MUST move the plan directory:

```
mv .agents/plans/{plan-name} .agents/completed-plans/{plan-name}
```

The assistant MUST confirm the new location and STOP.
