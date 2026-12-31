---
name: start
description: Opens the session from the saved state.
disable-model-invocation: true
model: inherit
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh --check *)
---

# /start

`AGENTS.md` and `.spec/state.md` are already in context. **Do not read them again.**

## First time

If the **Project** field (`Projeto`) in `.spec/profile.md` is still `—`, the flow was never configured.
**Do not continue and do not ask whether the user wants to configure it.** Invoke the `setup` skill now and
follow those instructions to the end. In a new project, configuration always comes first.

## Later sessions

Present in up to 8 lines: active feature, active task, where work stopped, next step and
pending decisions. Ask whether to continue or whether there is something new.

Run `./scripts/verify.sh --check` and show its warnings, if any. When this worktree does not have the personal preferences, offer to copy
them with the command it shows, only after the user says yes. A command that takes a file out of Git is also the user's decision.

If `.spec/profile.md` lists other environment preconditions, check them with **one** combined
command, not one at a time.

Do not read specs, features or the archive here. That is the job of `/task`.
