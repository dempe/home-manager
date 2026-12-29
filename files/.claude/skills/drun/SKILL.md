---
name: drun
description: Run the whole plan pipeline (scope, plan, check, execute and verify each phase, archive) unattended for a plan slug and a problem
disable-model-invocation: true
---

# Run the Plan Pipeline

The arguments are: `$ARGUMENTS`

The first argument is the plan slug. Everything after it is the problem: either the path to a file describing it, or the problem text itself. With no problem, an existing plan is resumed from its current state.

If no arguments were given, the assistant MUST abort and report that a plan slug is required.

The assistant MUST start the pipeline from the repository root by running this command as a background command:

```
bash "${CLAUDE_SKILL_DIR}/drun.sh" '<slug>' '<problem>'
```

The slug and the problem MUST each be passed as a single, correctly shell-quoted argument, with the problem text unchanged. With no problem, the second argument is omitted.

The assistant MUST NOT run any pipeline stage itself, and MUST NOT edit the plan files while the run is in progress.

Once the command has started, the assistant MUST report that the run is in progress and where its logs are (the directory printed on the first line of its output), and STOP. When the command exits, the assistant MUST report its last lines: either that the plan is complete, with any non-blocking findings left to review, or the reason it stopped, including the stage's own explanation, and the log to look at.

Each run keeps two records:

- The full event stream of every stage, in `${XDG_STATE_HOME:-~/.local/state}/drun/{repository}/{slug}/{run}/`. These files can contain anything a stage read or printed, including secrets, and MUST NOT be committed.
- A summary with one JSON line per stage (models, session, duration, tokens, cost, status, check verdict, commits, stream path), appended to `run-log.jsonl` in the plan directory and committed when the run exits.

The pipeline runs every stage with `--permission-mode bypassPermissions`. It is meant for sandboxed or disposable machines.
