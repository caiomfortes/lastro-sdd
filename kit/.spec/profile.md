# Project profile

> Filled in once, at `/start`. Adjustable with `/prefs`.
> Replaces detecting the environment again every session.

## Identity

- **Flow:** Lastro SDD Lite 4.3.0
- **Project:** —
- **What it is:** _(one sentence)_
- **Platform:** _(web | mobile | desktop | cli | api | lib | embedded | data | other)_
- **Stack:** —

## Canonical commands

> `scripts/verify.sh` uses these. Fill in what exists; leave empty what does not apply.

| Role | Command |
|---|---|
| Install | — |
| Run | — |
| Tests | — |
| Lint | — |
| Types | — |
| Build | — |

> Only if the tests are in a folder whose name does not say so. E.g.: `qa`, `tools/check.py`

- **Test folders:** —

## Environment preconditions

> One line per check. E.g.: `venv active: python -c "import sys;print(sys.prefix)" contains .venv`

- —

## Stack-specific conventions

> Only what differs from AGENTS.md. Empty is a valid answer.

- —

## Tools

- **Git:** _(yes | no)_ — branches: `task/NNN-name`
- **GitHub:** _(off | gh-cli | mcp)_ — prefer `gh-cli`: no schema cost in the context
- **MCP servers on by default:** _(none recommended; connect per session when needed)_

## Modes

> Filled in at the first `/start`. To change them, use `/prefs`: it does the work, not only the edit.

| Mode | Value | What changes |
|---|---|---|
| Collaboration | `solo` | `team` creates `SESSION.local.md`, `CODEOWNERS` and prunes `state.md` |
| Multi-agent | `off` | `on` enables the `handoff` skill and the agents table below |
| Teaching | `off` | `on` adds "new terms" and a test script at the end of each task |
| Code writing | `session` | `sonnet` or `opus` makes `/task` hand the writing to a subagent on that model |
| Push | `approval` | `approval` lets the agent commit and push, asking each time; `blocked` leaves the push to the person |

## Collaborating agents

| Agent | Role | Scope (files/folders) |
|---|---|---|
| Claude Code | spec, architecture, review | — |
| — | — | — |
