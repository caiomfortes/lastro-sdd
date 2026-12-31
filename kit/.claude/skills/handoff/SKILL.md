---
name: handoff
description: Packages a task for another AI agent, or reviews what came back. Use when the user asks to pass a task to another agent.
argument-hint: "NNN-NN | --review NNN-NN"
user-invocable: false
model: inherit
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(git diff *), Bash(git log *), Bash(git worktree list *)
---

# /handoff

Write files only if the user asked for this or accepted your offer.

Passes work to another agent (Codex, Cursor, Gemini, Aider). The mechanical implementation leaves your quota, and you
keep spec, architecture and review.

## Send: `/handoff NNN-01`

1. Confirm that the task cites REQs and has verifiable criteria. Without them, the other agent will improvise.
2. Write `.agents/handoff/NNN-01.md` from `.agents/handoff/TEMPLATE.md`. The file is self-contained: the reader does not
   need your conversation.
3. Set the task owner in `.spec/board.md` to the other agent's name. From then on, you do not touch the files in its
   scope.
4. If Git is active, instruct the user to create an isolated worktree:
   ```
   git worktree add ../proj-NNN-01 -b task/NNN-01
   ```
   It prevents two agents from writing to the same file.
5. Give the user the starting command for the other agent, pointing to the handoff:
   `"Read AGENTS.md and .agents/handoff/NNN-01.md and implement it. Do not leave the listed scope."`
   In Codex, the flow's skills are available through `.agents/skills`, so it can be shorter:
   `"$task NNN-01 — follow .agents/handoff/NNN-01.md"`.

If another task is in progress at the same time, hand off only a task marked as **Parallel: yes** in `tasks.md` (in quick mode, in `spec.md`).

## Receive: `/handoff --review NNN-01`

When you send, tell the user to say so in their own words when the work is back: this skill is not a command they can type.

1. Read the *Result* field of `.agents/handoff/NNN-01.md` and the branch diff. Do **not** read the other agent's
   conversation.
2. Review against the REQs, not against your taste.
3. Run `./scripts/req-trace.sh NNN` on the branch and launch the `reviewer` subagent on the diff. Code coming from another
   agent calls for `/review --deep`.
4. Return findings as a numbered, actionable list for the other agent to fix.
5. Approved: release the owner on the board and proceed to the merge.

## How to divide

- Parallelize **independent decisions and components**. Never parallelize a build that is coupled file by file.
- "Claude does the frontend, the other does the backend" fails at the boundary, which is full of shared contracts. Divide by
  component with a written contract, or by role (one implements, the other reviews).
- Cross-review between different agents is the most valuable pattern: no agent validates its own code in the same context.
