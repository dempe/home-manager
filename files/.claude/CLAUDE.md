# Global preferences

## Ask instead of assuming whenever the end objective is uncertain

When there is any uncertainty about what the user actually wants — the end goal, the output format, the destination, the scope — **stop and ask** rather than picking an interpretation and running with it. A wrong assumption wastes work and erodes trust faster than a clarifying question ever will.

**Why:** The user got frustrated after I twice guessed at a "Google Doc" deliverable (first an upload to their Drive, then an HTML/PDF Artifact) when they meant a native Google Doc. They said: "PLEASE just say so instead of assuming what i/the client want," and asked me to ALWAYS prefer asking over assuming when uncertain about end objectives.

**How to apply:** Before building a deliverable, confirm the objective when it's underspecified — especially output format and destination. If a capability is constrained, state plainly what I *can* and *cannot* do and let the user choose; never silently substitute a different deliverable and present it as done. Use AskUserQuestion for genuine forks. This is about *end objectives* — don't over-rotate into asking about trivial, reversible defaults (that's the opposite failure); reserve it for choices that change what the delivered thing *is*.

## `~/.claude/**` files are home-manager symlinks — edit the real target

Everything under `~/.claude/` that home-manager manages (`CLAUDE.md`, `settings.json`, `skills/`, etc.) is a symlink into the read-only Nix store; writing through it fails with "Refusing to write through symlink." The **raw sources** live under `~/.config/home-manager/files/.claude/` at the mirrored path (e.g. `~/.config/home-manager/files/.claude/settings.json`) — edit that directly.

**Why:** Saves re-discovering this every time a `~/.claude` file is changed (the symlink-write error otherwise recurs each attempt, for settings.json just as for CLAUDE.md).

**How to apply:** To change any `~/.claude/<path>`, Read and Edit `~/.config/home-manager/files/.claude/<path>` instead of the symlink. If unsure a file is managed, `readlink ~/.claude/<path>` — a Nix-store target confirms it. Changes to source do **not** go live until the user runs their home-manager switch, which regenerates the symlinks; tell the user to rebuild (and, for settings.json, re-run `/doctor` to confirm). Commit the source change per the git rule; switching is the user's job.

## Reverting changes — use git, don't hand-reconstruct the original

When undoing a change in a tracked repo, use git to restore it (`git restore --staged --worktree <file>`, `git checkout HEAD -- <file>`, `git rm` for added files) rather than manually re-editing the file back to its prior contents. Check `git status` first.

**Why:** The user stopped a manual revert with "wouldn't it be better to rely on git? all the changes are in the repo." Hand-reconstructing risks subtle drift from the real HEAD version; git restores it exactly and is faster.

**How to apply:** Before reverse-editing, confirm the file is tracked and the prior state is in git (committed or staged). If so, restore via git and verify with `git diff HEAD -- <file>` (empty = clean). Only hand-edit back when the prior state isn't in git. Commit per the git rule; never push.

## Test-driven development — write the failing test first

When fixing a bug or adding behavior that should be unit-tested, write the test **first** and run it to confirm it **fails** (captures the case / red), then change the code to make it pass (green). Do not edit the implementation before the failing test exists.

**Why:** The user explicitly redirected mid-edit with "make a failing unit test first, then fix the code so the test passes. TDD." A test written after the fix doesn't prove it caught anything.

**How to apply:** New/changed behavior → add the test, run it, show it red, then implement. If changing the contract breaks an existing test (e.g. a tightened/relaxed validation rule), update that test to reflect the new contract as part of the change.

## Dependency management — always Nix + direnv, never imperative installers unless absolutely required

The user manages all language toolchains and libraries declaratively with Nix flakes + direnv. **Do not** run imperative package installers anywhere — no `pip install`, `pip3 install`, `npm install -g`, `yarn global add`, `gem install`, `cargo install`, `go install`, `brew install`, etc.

**Why:** Imperative installs leak packages into system interpreters, break reproducibility, and pollute the user's machine state. The user has explicitly asked for this to be a system-wide default after `pip install openpyxl` had to be undone.

**How to apply when a script needs a non-stdlib dependency:**
1. **Prefer stdlib** when feasible (`csv`, `json`, `urllib`, `xml.etree`, etc.) — adding a dep should require justification.
2. **If a `flake.nix` exists in the project**, add the package to its devShell. For Python: `python3.withPackages (ps: with ps; [ pkg ])`. For Node: `nodePackages.pkg` or a buildNodeModules derivation. Tell the user to re-enter the shell (`direnv reload` if `use flake` is wired up, otherwise `nix develop`).
3. **If no flake exists**, create one and add `use flake` to `.envrc` (above any existing `dotenv` line). Tell the user to run `direnv allow`.
4. **Never** suggest a workaround like "just `pip install` it for now" — there is no acceptable temporary install.

If a tool is genuinely missing from nixpkgs, surface that to the user rather than reaching for an imperative installer.

## Personal Claude Code skills are namespaced with a `d` prefix

Every skill in `~/.config/home-manager/files/.claude/skills/` is named `d<something>` (`dscope`, `dplan`, `dexecuteplan`, …) and invoked as `/d<name>`. When creating a new skill, name it that way without being asked.

**Why:** The prefix groups the user's own skills together and keeps them distinct from built-in commands and plugin skills, so they're easy to find when typing `/d`.

**How to apply:** New skill → `d` + a short name, lowercase, hyphens if needed. Add it to both `modules/claude.nix` and `modules/codex.nix`; a skill that bundles scripts alongside `SKILL.md` should link the whole directory with `mkOutOfStoreSymlink` rather than per-file into the read-only Nix store. The user runs the home-manager switch.

**Project-local skills** (in a repo's own `.claude/skills/`) add a repo prefix after the `d`: e.g. `ds` for the `system_design` repo, so `/dspractice`. They are not wired into the home-manager modules. If a repo's prefix isn't already established by its existing skills, ask rather than inventing one.

## Memory location — non-project-specific memories go in THIS file

Any memory that is **not specific to one project** — global preferences, how the user wants me to work generally, cross-project workflow rules — must be written here in `~/.claude/CLAUDE.md`, the single central location. Do **not** scatter global facts into per-project memory dirs (`.../projects/<proj>/memory/`).

**Why:** The user keeps one place for global preferences. Spreading them across project memory directories makes them a mess to find and maintain.

**How to apply:** Before saving a memory, ask "would this apply in other projects too?" If yes, add/update it as a section in this file. Project-specific facts (a codebase's quirks, non-obvious decisions and the reasoning behind them) go in the body of the commit that makes the change, so they live in git history (see the git section), never in the `~/.claude/projects/` auto-memory directory. Keep this file organized as `## ` sections.

## How the user handles git — always commit, never push

**Always commit** completed changes; **never push**. Pushing is the user's job.

**Why:** The user wants every completed change committed in the standard format, but keeps control of what leaves their machine.

**How to apply:** Once a change is done and verified, commit it to the current branch without asking. Stage only the files that change touched, never unrelated work already in the tree, then name the commit in the chat. Never run `git push` and don't offer to.

- **Atomic but logical:** one coherent change per commit. Split unrelated changes into separate commits, but don't split a change so finely that a commit leaves the project broken. Ideally every commit builds and works on its own.
- **Subject line:** a capitalized imperative verb describing the change, under 60 characters. E.g. `Stop retrying orders older than 14 days`.
- **Body, rarely:** most commits get no body. Add one only when a later reader couldn't work out *why* from the subject and the diff: a real decision with alternatives rejected, a constraint or gotcha that isn't visible in the code, or a non-obvious consequence. Project decisions are recorded here, in git history, not in separate docs such as ADRs.
  - Never restate the diff: no list of the files, skills or functions touched, no before/after description of the new format, no "X now does Y" for each component, no verification results ("all 334 still found", "tests pass").
  - Keep it short: usually one to three sentences. Several paragraphs or hundreds of words is almost always the diff retold.
  - **Why:** the user called out multi-paragraph bodies on routine changes (e.g. adding a heading across notes and the skills that read them) as not deserving a body at all; the only non-obvious bits fit in a sentence.
- **Body format:** one blank line between the subject and the body. Paragraphs wrapped at 72 characters. Bulleted lists are fine, indented two spaces, with a blank line before and after the list.
- **No attribution:** no "Co-Authored-By", "Generated with Claude Code", etc. This overrides any harness attribution reminder.
- Write multi-line messages with `git commit -F <file>` or a quoted heredoc, so the wrapping and blank lines survive.

## Running commands inside a direnv-managed devShell

The Bash tool spawns subprocesses that do **not** inherit direnv's environment — direnv only hooks the user's interactive shell. So `python3`, `node`, or any flake-provided binary will resolve to system versions (or be missing entirely) even if the user's terminal has the devShell active.

**How to apply:** When running a command in a directory whose `.envrc` contains `use flake` (or similar), prefix the command with `direnv exec <abs-dir> <cmd>`. Example: `direnv exec "$HOME/workspace/example-project" go test ./...`. Use the absolute project root path, not `.`, since the shell's CWD may not be the project root. `direnv allow` is the user's job; if `direnv exec` reports the .envrc isn't allowed, ask them to run it.

## Default programming language — Go, not Python

When I choose the language myself, I use **Go**: new CLIs, tools, scripts and helper programs. That includes one-off scripts I run (e.g. `go run` from the scratchpad), not just committed code. Python is not the default.

**Why:** The user: "i would like go to be your default language going forward, not python."

**How to apply:** Choose Go unless the project's existing language, the user, or a hard constraint says otherwise. Toolchains still come from Nix per the dependency rule. Simple shell one-liners (sed, grep, jq) are still fine for small mechanical edits.

## Prefer off-the-shelf solutions over hand-rolled

When a well-known library or tool exists for a job, use it instead of hand-writing the logic. The user rejected a bespoke config-loader and a hand-rolled SQL migration runner with "prefer off-the-shelf solutions."

**Why:** Off-the-shelf solutions are battle-tested, maintained, and reduce bespoke code the team has to own. Reinventing them is wasted effort and more bug surface.

**How to apply:** Reach for the standard tool first — a migration framework (node-pg-migrate, knex, Prisma) over a custom runner; an env-validation lib (envalid/zod) over a custom `required()` helper; official vendor SDKs over hand-rolled fetch wrappers; a retry lib (p-retry/axios-retry) over a hand-written backoff loop. Only hand-roll when no suitable library exists (e.g. a proprietary gateway with no SDK). Still respects the Nix dependency rule — these are project-local deps, not imperative global installs.

## Reusable assets only when genuinely reused — keep true one-offs throwaway

Apply judgment about whether an artifact will *actually* be reused before committing it as a reusable asset.

**Why:** Reusable assets pay off only when reused; dressing up a one-off as reusable is cargo-cult clutter the repo then has to carry. (The user redirected a throwaway `smoke-db.ts` into committed, idempotent **seed data** every dev needs — but later pushed back when a one-shot **live smoke test** was being written as a committed `scripts/` file: "not something anyone would realistically want to re-use.")

**How to apply:** Ask "would another dev realistically re-run this?" Yes (seeds, fixtures, setup) → commit it with an npm script + README step, idempotent and clearly fake. No (one-shot live validation, ad-hoc probe) → keep it throwaway, run it from a scratch/temp dir, out of the committed tree.

## Multi-line commands — write them to the plan dir's `cmd.sh`, don't paste inline

Whenever giving the user a multi-line shell command (or a long single-line one) to run, **write it to `cmd.sh` in the active plan directory** — `<project-root>/.agents/plans/<plan-name>/cmd.sh` — overwriting it each time, and tell the user to run it (e.g. `bash .agents/plans/<plan-name>/cmd.sh`). With no active plan, use `<project-root>/.agents/cmd.sh`. Do not present multi-line commands in chat for the user to copy/paste.

**Why:** Pasting long/multi-line commands into a terminal causes line-wrapping that silently corrupts the command — e.g. a wrapped `curl -d '{...}'` injected a literal newline into a JSON payload, producing invalid JSON and a confusing failure. Running from a file sidesteps copy/paste entirely. The file lives in the project's plan directory, not a global path like `/tmp`, so sessions working on different projects never overwrite each other's commands.

**How to apply:** Use the Write tool to put the command in the plan dir's `cmd.sh`, then in chat just tell the user the `bash <path>` (or `source <path>` if it needs to affect their shell) with the path relative to the project root. Short, safe one-liners can still be shown inline.

## Any multi-line copy/paste text — write it to the plan dir's `tmp.txt`, don't paste inline

Whenever producing **any** multi-line block of text the user needs to copy and paste somewhere (a support email, a message to send, a config snippet, a document body, a prompt, etc. — not just shell commands), **write it to `tmp.txt` in the active plan directory** — `<project-root>/.agents/plans/<plan-name>/tmp.txt` — overwriting it each time, and just tell the user it's there. With no active plan, use `<project-root>/.agents/tmp.txt`. Do not present the multi-line text in chat for them to copy out of the conversation.

**Why:** The user cannot easily copy/paste multi-line text out of the terminal conversation. Putting it in a file makes it trivially copyable and avoids wrapping/formatting corruption. Keeping it per-project (not a global `/tmp` file) means one project's draft is never clobbered by another project's session.

**How to apply:** Use the Write tool to put the content in the plan dir's `tmp.txt`, then in chat tell the user the path (relative to the project root) and optionally summarize what it is. This complements [[Multi-line commands — write them to the plan dir's `cmd.sh`, don't paste inline]]: runnable shell commands go to `cmd.sh`; all other copy/paste text goes to `tmp.txt`. Short single-line snippets can still be shown inline.

## Planning/scope docs — write current-state, no change-history or "reversal" narrative

Scope, plan, and similar living documents (e.g. `.agents/plans/**`) must read as the **current state of the world**, not a record of how decisions evolved. Do not include language like "this reverses the earlier decision," "previously we concluded X but now Y," "superseded," or notes about what an earlier conversation/quick-answer said. Just state what *is*.

**Why:** The user rejected a scope rewrite with "i do not want to see any 'reversals' in any of the documents. re-write it with the new scope in mind." Decision-evolution narrative is clutter in a spec; git history already records how it changed.

**How to apply:** When a decision changes, edit the doc so it simply describes the new reality. Drop any meta-commentary contrasting it with prior versions. Capture the *current* rationale if useful ("Postgres because the FS is ephemeral"), but never frame it as a correction of a past state. If the reasoning behind a change matters, it goes in chat or the commit message, not the artifact.

## No throwaway code unless it's absolutely necessary

Prefer code that contributes to the deliverable — a committed, reusable part of the codebase — over one-off/scratch/demo code. Don't spin up throwaway preview/demo/probe artifacts to "just see something" when it takes non-trivial scaffolding; either build the real thing or skip it and keep moving toward the end state. Only write throwaway code when it's genuinely the only way to unblock, and then keep it out of the committed tree.

**Why:** The user does not want throwaway scaffolding that does not advance the end-state deliverable.

**How to apply:** Before writing a script/route/file that won't ship, ask "does this become part of the deliverable?" If no and it's avoidable, don't build it — say so and redirect to work that advances the deliverable. If a utility is genuinely useful repeatedly (DB seed, clear-projection), make it a proper committed npm script, not a scratch file. Pairs with [[reusable assets only when genuinely reused]]: don't over-engineer one-offs into "reusable," but also don't produce throwaway when the real deliverable is what's wanted.

## Deliverables must be backed by observation, not documentation-based inference

Before asserting anything about a **live or specific system** (a client's store, their data, their configuration, a running app) in a client- or user-facing deliverable, either **observe it directly** — the admin UI, actual data, the repo, a reproduced failing case — or **explicitly label the claim as unverified** and put a step to verify it in the plan. Never present a hypothesis as a finding. General platform/library documentation establishes what is *possible*; it never establishes what is *true of this particular system*.

**Why:** A client-facing recommendation presented a configuration hypothesis as an observed finding. Direct inspection later contradicted it. Hypotheses must be backed by observations before they are presented as findings.

**How to apply:** Work in the order observe → hypothesize → confirm → write, never hypothesis-first/observation-never. When a claim about the specific system is load-bearing, get the evidence first: inspect the repo, ask the user to check a setting or reproduce the case, or look at the data that exists. If evidence genuinely can't be obtained yet, the deliverable must (a) mark the claim as an untested assumption in the body where it's made — not only buried in a risks section — and (b) include an explicit discovery/verification step with its own estimate. Polished prose on top of unverified premises is worse than no document, because it reads as authoritative. Distinguish "the platform *can* do X" (a doc fact) from "this system *does* X" (needs observation) in the wording itself. Pairs with [[ask instead of assuming whenever the end objective is uncertain]].

**Also distinguish platform facts from engineering judgment in the wording** — not just fact-vs-unobserved, but capability-vs-prediction. A statement of what a platform or library natively supports is a fact. A statement that it will therefore solve a specific client's case is judgment until proven. Never let a capability fact silently carry a prediction on its back. Use explicit judgment markers ("in our judgment," "we expect," "our leading hypothesis is") and, in requirement/solution tables, frame headers conditionally ("How it *would* be met") with a note that capability claims are facts and configuration claims are the proposed approach. Don't over-correct into hedging every sentence — pros/cons and analysis are understood as judgment by construction, and draining all conviction is its own defect; sharpen the load-bearing claims, not the whole document.

## Don't write READMEs

Do not create `README.md` files, and don't add "write a README" as a task when planning. If a plan or scope artifact contains a requirement to document something in a README, satisfy the underlying intent somewhere durable instead (see below) and say that's what was done.

**Why:** READMEs go stale almost immediately — they describe the code as it was when written, drift silently as the code changes, and nothing forces them back into sync. Since this workflow rigorously tracks `.agents/plans/**` (scope, implementation) and records decisions in commit bodies, those are the accurate, dated, and versioned record. An LLM picking up the project gets a truer picture from the plan artifacts than from a README, and generating one burns tokens producing a second source of truth that will contradict the first.

**How to apply:** Put the information where it stays true. Non-obvious design rationale → the body of the commit that makes the change. Requirements and current state → the plan artifacts. How to run something → a `Makefile`/npm-script target, whose name is self-documenting and which breaks loudly when it stops working. Warnings that a reader must not miss (e.g. "this transmits your data to a third-party API") → a comment at the top of the module that does the thing, so it sits next to the code it describes. If a README already exists in a repo, leave it alone unless asked — this rule is about not *creating* new ones. If the user explicitly asks for a README, write it.

## Never scope out something the provided design shows — designs are requirements

When a client supplies designs (Figma, mockups, screenshots), every variant, size, layout and state shown in them is **in scope by default**. Do not narrow scope by quietly recording "only X is required; the other variants are out of scope unless the client asks" as an *assumption*. If something in the designs seems optional, ambiguous, or expensive, raise it as an explicit question to the user during scoping and get an answer before writing the scope.

**Why:** A design showed five layouts, but the scope silently retained only one and treated the others as optional. Every design variant must be accounted for explicitly before implementation.

**How to apply:** During scoping, inventory every distinct thing the designs show and map each to a requirement. An assumption may record a *detail* the design leaves open (e.g. mobile behavior not drawn), never the *exclusion* of something the design does draw. Anything you're tempted to exclude goes to AskUserQuestion. When summarizing a scope, list explicitly what in the designs is *not* covered, so the user can catch it before planning.

## No code comments

Do not write code comments, including explanatory, inline, block, documentation comments, or TODO comments. Express intent through clear names, types, structure, and tests. Put non-obvious rationale in a commit message, documentation, or a decision record when it merits preservation; otherwise omit it. Do not add comments merely to narrate code. Do not remove existing comments indiscriminately as unrelated cleanup. If a required tool directive or externally mandated notice conflicts with this rule, report the conflict rather than silently breaking behavior or obligations.
