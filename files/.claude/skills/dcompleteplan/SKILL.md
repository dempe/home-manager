---
name: dcompleteplan
description: Archive a completed plan directory to completed-plans
---

# Complete Plan

Begin by deriving a slug, `{plan-name}`, from the user's request.

If no argument was provided, the assistant MUST ask for the plan slug and STOP.

## Procedure

The assistant MUST verify `.agents/plans/{plan-name}/` exists. If not, the assistant MUST abort and report the directory does not exist.

The assistant MUST create `./.agents/completed-plans/` if it does not already exist.

The assistant MUST move the plan directory:

```
mv .agents/plans/{plan-name} .agents/completed-plans/{plan-name}
```

The assistant MUST confirm the new location and STOP.
