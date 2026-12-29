---
name: start
description: Opens the session from the saved state.
disable-model-invocation: true
model: inherit
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh --check *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /start

`AGENTS.md` and `.spec/state.md` are already in context. **Do not read them again.**

## First time

If the **Project** field (`Projeto`) in `.spec/profile.md` is still `—`, the flow was never configured.
**Do not continue and do not ask whether the user wants to configure it.** Run `/setup` now and
follow those instructions to the end. In a new project, configuration always comes first.

## Later sessions

Present in up to 8 lines: active feature, active task, where work stopped, next step and
pending decisions. Ask whether to continue or whether there is something new.

If `.spec/profile.md` lists environment preconditions, check them with **one** combined
command, not one at a time.

Do not read specs, features or the archive here. That is the job of `/task`.
