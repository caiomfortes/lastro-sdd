# 4. Models and limits

## opusplan

```bash
claude --model opusplan
```

Or, in the middle of a session, `/model`. It uses **Opus while you are in plan mode** and switches to **Sonnet for execution**.

In plan mode, Claude only reads and thinks, without writing files. Enter it with `Shift+Tab`; the footer shows the current mode. Run `/spec` and
`/plan` in plan mode; `/task` runs outside it. Check the active model in the footer before an important `/plan`.

## Model per command

Each skill declares its model in the header. Accepted values: `opus`, `sonnet`, `haiku`, `inherit` (session model) and `default`.

| Model | Commands | Reason |
|---|---|---|
| Opus | `/spec`, `/clarify`, `/plan` | a wrong decision here affects everything after it |
| Sonnet | `/handoff`, `/analyze`, `/security`, `/setup`, `/prefs`, `/adr`, `/docs` | needs precision, but follows a script |
| Haiku | `/start`, `/verify`, `/close`, `/budget` | reading, running scripts, fixed format |
| session | `/task`, `/fix`, `/review` | long conversations; the session decides |

## Why this is safe

- **The context is not lost in the switch.** The conversation and the files already read remain.
- **`disallowed-tools` limits what the cheaper model can do.** `/verify` on Haiku has `Edit` and `Write` denied.
- **The protections do not depend on the model:** test per requirement, `verify.sh`, CI and a reviewer in an isolated context.

The real risk is in the subagent, which returns a summary. That is why the agents must cite `file:line`, so the summary can be checked.

## When to move up to Opus outside plan mode

| Situation | Action |
|---|---|
| Refactoring or migration across many interdependent files | `/model opus` |
| Concurrency, transactions, state machine, order of events | `/model opus` |
| Real performance trade-off | `/model opus` |
| Uncommon framework, high risk of invented APIs | Opus, or Sonnet with the documentation loaded |
| Sonnet got the same thing wrong twice | stop, `/clear`, and come back on Opus |

## How to save quota

In order of impact:

1. Disconnect MCP servers you do not use (guide 08).
2. Never let a whole log into the context.
3. Use `/close` before changing subjects, and start a new session.
4. Do not let the state files grow. `/budget` warns you.
5. Keep tasks small.
6. Delegate mechanical work to another agent, if you use one (guide 05).

## Useful commands

```
/model            change the model or see the current one
/cost             session consumption
/status           version, account, model
/clear            clears the context (run /close first)
/context          what is using the context
```
