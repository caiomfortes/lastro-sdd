# 5. Multi-agent

> This is ready but turned off. If you use only Claude, skip this guide. To enable it, use `/prefs`.

## Two levels

### Level 1: subagents inside Claude (already active)

Five agents in `.claude/agents/`. Claude decides when to call them.

| Agent | What for | Model |
|---|---|---|
| `explorer` | finding where things are in the code | Sonnet |
| `reviewer` | reviewing against the requirements, in a clean context | Opus |
| `security-auditor` | checking the security controls of the areas touched | Opus |
| `verifier` | running tests and returning a short verdict | Sonnet |
| `implementer` | writing the code of `/task`, only if the project chose so (guide 04) | chosen |

They keep long output out of the main session, and the review independent. Each one spends tokens of its own to rebuild its context, so
something short is better read in the session. Only `implementer` edits files.

### Level 2: another AI program (off by default)

Codex, Cursor, Gemini CLI, Aider. This is where the `handoff` skill is used.

## What a handoff is

A written work order. The other program did not see your conversation with Claude. The `handoff` skill writes a self-contained `.md` file with the goal,
requirements with ID, files it may change, forbidden files, decisions already made and how to know it is finished.

Two reasons to use it:

- **Quota.** The work done there does not use your Claude quota.
- **Cross-review.** When it comes back, Claude reviews code it did not write.

## How to use it

**1. Prepare.** In `.spec/profile.md`, the agents table:

| Agent | Role | Scope |
|---|---|---|
| Claude Code | spec, architecture, review | everything |
| Codex | implementation of closed tasks | `src/components/`, `src/api/` |

**2. Package.** Ask Claude: "hand over task 007-03 to Codex". It writes `.agents/handoff/007-03.md` and sets the owner in `.spec/board.md`.

**3. Isolate.** A worktree is a second folder linked to the same repository, on another branch:

```bash
git worktree add ../calendar-007-03 -b task/007-03
```

Without it, the two programs overwrite the files the other is reading. When finished: `git worktree remove ../calendar-007-03`.

**4. Execute in the other program.**

```bash
cd ../calendar-007-03
codex     # or cursor, gemini, aider
```

> Read `AGENTS.md` and `.agents/handoff/007-03.md` and implement it. Do not leave the listed scope.

Codex reads the same skills through `.agents/skills`: `$task 007-03`, `$review`, `$verify`. It ignores the `model` and `disallowed-tools` fields.

**Windows:** the symbolic link requires developer mode or `git config core.symlinks true`. Without it, the installer copies the folder, and you have
to reinstall after changing a skill.

**5. Receive it back.** Ask: "review what came back in 007-03". It reads the branch diff and the *Result* field. It returns numbered findings for the other agent to fix.

## How to divide

By **role**, not by territory:

| Role | Who | Why |
|---|---|---|
| Spec and architecture | strongest model | a wrong decision here affects everything |
| Implementation | cheaper model or another provider | a closed task is mechanical work |
| Review | an agent **other** than the implementer | nobody validates their own code |

Never parallelize a build coupled file by file, a database migration together with the code that consumes it, or two tasks that edit the same file.

## In a team of people

1. Version in `.spec/state.md` only what belongs to the project; personal state goes in `SESSION.local.md`, outside Git.
2. The `owner` column of the board is a convention. The real owner is the person assigned to the issue on GitHub.
3. Use the issue number as the feature ID, to avoid collisions.
