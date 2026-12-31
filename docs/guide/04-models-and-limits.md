# 4. Models and limits

## Model per session

**Open on Opus and stay on it:** `claude --model opus`. The active model appears in the footer or in `/status`.

**Why not switch in the middle.** Each model has its own cache. A switch, by `/model` or by a command's header, rereads the whole
conversation without cache. In a long conversation that usually costs more than the cheaper model saves.

**Why the session matters.** The model in a command's header is used only until the first answer ends. `/spec` asks questions; when you
reply, the session's model takes over, and it is the one that writes the spec.

**Sonnet is optional, only to write code.** There are two ways:

- let `/task` hand the writing to a subagent, in "Who writes the code", below;
- open a separate session, `claude --model sonnet`, for a small and well-defined `/task`.

### opusplan

`claude --model opusplan` uses Opus only **in plan mode** and Sonnet outside it. It does not suit `/spec` and `/plan`: plan mode
normally blocks the files they need to write, and outside it the conversation continues on Sonnet. Each entry and exit is also a switch of
model.

## Model per command

Each skill declares its model in the header. Accepted values: `opus`, `sonnet`, `inherit` (session model) and `default`, among others.

| Model | Commands | Reason |
|---|---|---|
| Opus | `/spec`, `/plan`, `/fix`, `/review`, `/security`, and the skills `setup`, `clarify` and `analyze` | decisions and investigation: a mistake here affects everything after it |
| session | `/start`, `/task`, `/close`, `/prefs`, and the skills `verify`, `budget`, `adr`, `docs` and `handoff` | they follow a script; switching models would cost more than it saves |

A skill called by Claude, and not typed by you, does not change the model. In plan mode and in auto mode the header may also be ignored.
The subagents are in guide 05.

## Who writes the code

You do not have to switch models to have Sonnet write. In `/prefs`, say "I want Sonnet to write the code". The conversation stays on Opus, with its context, and
`/task` hands only the writing to a subagent. The choice is yours alone, in the Code writing line of `.spec/profile.local.md`; the project default is in `.spec/profile.md`.

| Value | What happens |
|---|---|
| `session` | the session itself writes, with everything it already knows |
| `sonnet` | the session prepares and checks; the `implementer` subagent writes, on Sonnet |
| `opus` | the same, with the subagent on Opus: the session stays shorter, but it does not get cheaper |

The subagent has to read again what the session already read. The default is the option that cost less in our measurement, with all the tests
passing. In your project it may be different: compare with `/usage`. In Codex, the session always writes.

## Effort

Effort defines how much the model reasons before answering. The `reviewer` and `security-auditor` subagents use `high`, because there a missed
defect costs more than the extra tokens. The commands use the session's level. To change it, use `/effort`; `Enter` saves the level as your
default, and `s` applies it only to this session.

## Why this is safe

- **The context is not lost in the switch.** The conversation and the files already read remain.
- **`disallowed-tools` limits what a command can do.** `/review` has `Edit` and `Write` denied, on any model.
- **The protections do not depend on the model:** test per requirement, `verify.sh`, CI and a reviewer in an isolated context.

The real risk is in the subagent, which returns a summary. That is why the agents must cite `file:line`, so the summary can be checked.

## When to keep the writing on Opus

If you chose Sonnet to write the code, go back to `session` or `opus`, in `/prefs`, in these cases:

| Situation | Reason |
|---|---|
| Refactoring or migration across many interdependent files | the order to the subagent does not carry the whole picture |
| Concurrency, transactions, state machine, order of events | an error here passes in simple tests |
| Real performance trade-off | it is a decision, not only writing |
| Uncommon framework | high risk of invented APIs |
| Sonnet got the same thing wrong twice | insisting costs more than changing |

## How to save quota

In order of impact:

1. Keep sessions short. When you change subjects, run `/close` and then `/clear`. A long conversation is reread at every answer.
2. Choose the model when you open the session, and do not switch in the middle.
3. Adjust the effort before changing the model: `/effort` does not lose the cache.
4. Measure with `/usage`: it shows the consumption per skill, subagent, plugin and MCP server.
5. Use a subagent only for long output, a broad search or an independent review. Each one spends tokens of its own.
6. Never let a whole log into the context.
7. Keep tasks small, and do not let the state files grow. Ask in `/prefs` why a session is expensive.

## Useful commands

```
/model            change the model or see the current one
/usage            consumption, by session, skill, subagent and MCP server
/status           version, account, model
/clear            clears the context (run /close first)
/context          what is using the context
```
