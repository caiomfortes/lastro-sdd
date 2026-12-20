# Multi-agent protocol

> Applies to any AI agent working in this repository.
> Coordination happens through files, never through conversation.

## 1. One owner per task

`.spec/board.md` has the `owner` column. Before working, an agent **reserves** the task by writing its
own name there. No agent touches a file within the scope of a task that has another owner.

## 2. Physical isolation

Each active task runs in its own worktree and branch:

```
git worktree add ../proj-NNN-01 -b task/NNN-01
```

Two agents in the same working folder cause stale reads and silent overwrites.

## 3. A handoff is a file

Work is passed through `.agents/handoff/NNN-01.md`, in the format of `TEMPLATE.md`. The file is
self-contained: the receiver does not need the sender's conversation.

## 4. Division of roles

Divide by role, not by territory:

| Role | Good fit | Why |
|---|---|---|
| Architect / spec | strongest model | a wrong decision here affects everything after it |
| Implementer | cheaper model or another provider | a well-specified task is mechanical work |
| Reviewer | an agent **other** than the implementer | nobody validates their own code |

Division by territory ("one does the front end, the other the back end") fails at the boundary, which is
where the shared contracts are.

## 5. What never to parallelize

- A build coupled file by file.
- A schema migration together with the code that consumes it.
- Two tasks that edit the same file, even in different branches.

## 6. Source of truth

`AGENTS.md` applies to everyone. `CLAUDE.md` only imports AGENTS.md and adds what is specific to Claude
Code. If another agent needs its own file (`.cursorrules`, `GEMINI.md`), point it to AGENTS.md; never
duplicate the content.
