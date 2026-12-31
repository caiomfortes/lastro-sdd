# Lastro SDD: technical overview

> Document for people. No skill loads it. Navigable version: `index.html`, in this folder.

## Definition

Lastro SDD is a *Spec-Driven Development* flow for Claude Code and Codex. Each feature goes through
specification, plan, implementation and review. Each step is a command, writes files to the repository
and ends waiting for the user.

## Cycle

```
/start → /spec → /plan → /task → /review → commit and push → /close
```

In Codex, use `$` instead of `/`.

| Step | Input | Output | User action |
|---|---|---|---|
| `/start` | `.spec/state.md` | summary in up to 8 lines | choose the next action |
| `/spec` | `product.md`, `domain.md`, answers | `spec.md`: requirements and acceptance scenarios | approve |
| `/spec --quick` (medium change) | same as `/spec` | `spec.md` with tasks, code, tests and review | approve once |
| `clarify` (optional, offered by `/spec`) | `spec.md` | updated `spec.md` | answer up to 5 questions |
| `/plan` | `spec.md`, `constitution.md` | `plan.md`, `tasks.md` | approve before saving |
| `/task` | task requirements, plan excerpt | test, code, `verify.sh` result | authorize the start |
| `/review` | changed files, requirements | list of findings | choose what to fix |
| commit and push | verified changes | PR and CI run | approve each one |
| `/close` | session state | `state.md` rewritten, history archived | — |

Frequency: `/spec` and `/plan` run once per feature; `/task`, `/review` and the commit, once
per task; `/start` and `/close`, once per session. When the feature is finished, `/close --full` checks
each requirement.

## Rules

1. The agent executes only the step that was called.
2. Product, stack and architecture decisions belong to the user. The agent stops and asks.
3. The test is written before the code and must fail once.
4. The agent reports that something works only after running `./scripts/verify.sh`.
5. The review runs in a subagent without access to the implementation conversation.
6. The agent runs `commit` and `push` only after the user's yes, asked each time.

## Working with AI

- Whoever approves is responsible for the result. Spec, plan and diff are read before approval.
- A request states the problem, the expected result, the limits and what is out of scope.
- A conclusion without `verify.sh` output is not accepted.
- A test deleted or weakened without a change in the requirement interrupts the task.
- If the same error comes back after two corrections, ask for the cause before another attempt.
- What must last goes to a file: the agent does not keep the conversation between sessions.
- Passwords, keys and real customer data do not go into the conversation.

## From request to test

Each request receives a number, repeated in the task, the test and the commit. This makes it possible to
check, at any time, whether it was done and tested.

Requirements use the EARS format and have an ID per feature:

> `REQ-014` — WHEN the email is invalid, THE SYSTEM SHALL respond 422 identifying the field.

Outside the spec, the ID includes the feature: `F007-REQ-014`. In the test:
`test_f007_req_014_rejects_invalid_email`.

`./scripts/req-trace.sh 007` lists the requirements without a test. The script checks the citation of the
ID in a test file, not the quality of the test; `/review` evaluates that.

## Files

| File | Content | Read by the agent |
|---|---|---|
| `AGENTS.md`, `CLAUDE.md` | rules | every session |
| `.spec/state.md` | active feature, next step | every session |
| `.spec/product.md`, `domain.md`, `constitution.md` | product, glossary, technical principles | on demand |
| `.spec/features/NNN-name/` | spec, plan and tasks | only the active feature |
| `.spec/board.md` | active tasks and owners | on demand |
| `.spec/lang` | language of the project files: `en` or `pt-BR` | on demand |
| `.spec/archive/` | history | only when asked |

## Ways of working

- **Solo:** default configuration.
- **Team:** the feature number comes from the issue; the task owner is the person assigned to it; each
  person's stopping point is in `SESSION.local.md`, outside Git.
- **Claude and Codex:** asked to hand over a task, Claude writes the instructions; Codex executes in a
  worktree; Claude reviews the diff.
- **Choices of each person:** push, teaching mode and who writes the code are in
  `.spec/profile.local.md`, outside Git. Changed in `/prefs`.

## Controls

| Applied by configuration (Claude Code) | Defined by instruction |
|---|---|
| reading `.env` and keys blocked in the reading tool | stop at product decisions |
| approval for each `git commit` and `git push` | write the test before the code |
| editing blocked in `/review`, `/security`, `verify` and `analyze` | stay within the task scope |
| `/spec`, `/plan`, `/task`, `/review` and `/close` run only by user command | send logs to `.tmp/` |

The configuration does not apply to Codex, which follows the instructions in `AGENTS.md` and its own
protections.

## Scripts

| Script | Function |
|---|---|
| `verify.sh` | lint, types, tests and build, with a single result |
| `req-trace.sh` | requirements without a test |
| `change-check.sh` | tests that changed without the requirement, and size of the change |
| `security-scan.sh` | secrets, dependencies, risk patterns and areas touched |
| `http-check.sh` | HTTPS, headers, cookies, CORS and request limit, with the application running |
| `ctx-budget.sh` | fixed context cost |

## Review and security

- `/review`: correctness, tests and minimum security of the task's files.
- `/review --deep`: adds up to three `security-auditor` subagents, with the controls of the areas touched:
  login (AUTH), authorization (ACC), endpoints (API), browser (WEB), HTTPS and server (NET), data and
  cryptography (DATA) and integrations (INT).
- `/security`: the same controls applied to the project; `--deploy` before a release.

There are 90 controls, with reference to OWASP ASVS 5.0. Own requirements and exceptions with an expiry date
are in `.spec/security.md`. The audit does not replace a penetration test.

## Limitations

- A wrong spec, once approved, results in wrong code, even if tested.
- The spec and plan steps add work. For small corrections, use `/fix`.
- Instructions depend on the model; only configuration, CI and branch protection enforce rules.
