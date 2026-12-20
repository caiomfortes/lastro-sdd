# CLAUDE.md

@AGENTS.md
@.spec/state.md

> AGENTS.md has all the project rules and is read by any agent.
> This file has only what is specific to Claude Code. Limit: 30 lines.

## Model per phase

- `/spec`, `/clarify`, `/plan` → Opus (declared in the header of each skill)
- `/task`, `/fix`, `/review` → session model; `/security` → Sonnet
- Subagents: `explorer` and `verifier` on Haiku, `reviewer` and `security-auditor` on Sonnet (see headers)

If you are on Opus outside `/spec` or `/plan`, suggest `/model sonnet` before starting.

## Subagents

- `explorer` — maps code and returns a summary. Use it before any broad search.
- `reviewer` — reviews correctness, tests and minimum security in an isolated context.
- `security-auditor` — audits security areas in `/review --deep` and `/security`.
- `verifier` — runs `./scripts/verify.sh` and returns a short verdict.

Never read more than ~5 files yourself to find your way: delegate to `explorer`.

## Cache

The prefix (CLAUDE.md, AGENTS.md, state.md) must stay stable during the session.
Do not edit these three in the middle of the work: `/close` writes to them last.
