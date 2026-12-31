---
name: close
description: "Closes the session: rewrites the state, prunes the board and prepares the git commands."
argument-hint: "[--full]"
disable-model-invocation: true
model: inherit
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(git status *), Bash(git log *)
---

# /close

## Default: quick close (use it almost always)

1. Rewrite `.spec/state.md` **entirely** (overwrite, do not append), within the 40-line limit. Whatever
   no longer fits goes to `.spec/archive/log.md`.
2. Move finished tasks from `.spec/board.md` to `.spec/archive/tasks-done.md`.
3. New technical decisions: one line in `.spec/archive/decisions.md`. Only those that still constrain the
   next step stay in `state.md`.
4. If Git is active: show the complete block of commands at once and follow rule 4 of `AGENTS.md`: run them after the user's
   approval. With Push on `blocked`, leave the push for the user.
5. Final report in up to 10 lines.

Do not reread specs, do not compare plan and implementation again, do not regenerate documentation. That is
`--full`.

## `/close --full` (end of a feature, or every 5 sessions or so)

In addition to the above:

- Run `./scripts/req-trace.sh NNN`. Compare what was implemented with the feature's REQs. A requirement that is
  not met, or has no test citing its ID, becomes a new task.
- Update the feature's spec if reality differs from the intention. The next agent relies on it.
- Update the living documentation (`docs/`) only for what changes external behavior: API contracts, data
  models, decisions. Do not document what the code already says.
- Mark the feature as `delivered` in the index.

## Writing rule

These files are loaded at the start of the next session. Before writing anything in `state.md`, ask: "without
this, would the next session get something wrong?" If not, it goes to the archive.
