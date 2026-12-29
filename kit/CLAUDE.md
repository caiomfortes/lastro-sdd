# CLAUDE.md

@AGENTS.md
@.spec/state.md

> AGENTS.md has all the project rules and is read by any agent.
> This file has only what is specific to Claude Code. Limit: 30 lines.

## Model per phase

Open the session with `claude --model opus` and stay on it: switching models rereads the whole conversation without cache.

- `/setup`, `/spec`, `/clarify`, `/plan`, `/fix`, `/review`, `/analyze`, `/security` → Opus. The header covers only the first answer
- Subagents: `explorer`, `verifier` → Sonnet
- Subagents: `reviewer`, `security-auditor` → Opus
- The other commands → session model. In `/task`, Code writing in `.spec/profile.md` says who writes the code

## Subagents

Each one spends tokens to rebuild its context. Use one for long output, a broad search or an independent review; otherwise, read it yourself.

- `explorer` — maps code and returns a summary.
- `reviewer` — reviews correctness, tests and minimum security in an isolated context.
- `security-auditor` — audits security areas in `/review --deep` and `/security`.
- `verifier` — runs `./scripts/verify.sh` and returns a short verdict.
- `implementer` — writes the code of a `/task`, when the project chose so.

A change to CLAUDE.md, AGENTS.md or state.md is only read in the next session: `/close` writes to them last.
