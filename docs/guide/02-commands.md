# 2. Commands

## Main flow

```
/start → /spec → (/clarify) → /plan → /task → /review → /close
```

Each command is a **skill**: a folder in `.claude/skills/<name>/` with a `SKILL.md`. In Claude Code you call it with `/name`; in
Codex, with `$name`. It is the same file for both.

## Reference

| Command | When to use it | Model | What to expect |
|---|---|---|---|
| `/setup` | new project, or changing modes | Opus | configures by talking and applies the changes |
| `/start` | opening any session | session | 8 lines: where you stopped and the next step |
| `/spec` | new capability | Opus | interview, then numbered requirements and acceptance scenarios to approve |
| `/clarify` | spec ready, before the plan | Opus | up to 5 questions about what nobody thought of saying |
| `/plan` | spec approved | Opus | solution design, test strategy, then tasks |
| `/analyze` | after `/plan`, before `/task` | Opus | checks whether spec, plan and tasks agree |
| `/task` | implementing | session | takes a task, you authorize it, it implements and tests |
| `/fix` | bug outside the flow | Opus | locates, proposes, makes the smallest correction |
| `/verify` | checking that it is green | session | test result in a few lines |
| `/review` | task finished | Opus | review by an agent that did not implement |
| `/review --deep` | money, login, permission, personal data, integration | Opus | review plus security auditors in parallel |
| `/close` | end of a session | session | saves state, prunes history, prepares git commands |
| `/close --full` | end of a feature, or every 5 sessions | session | the above, plus reconciling spec and documentation |
| `/security --quick` | before a push | Opus | leaked secrets only |
| `/security --area X` | auditing one area (AUTH, ACC, API, WEB, NET, DATA, INT) | Opus | verdict per control |
| `/security` | auditing the project, including old code | Opus | scanners and controls of the areas present |
| `/security --deploy` | before releasing to production | Opus | complete checklist with a verdict per item |
| `/budget` | sessions getting expensive | session | measures the fixed cost and says what to cut |
| `/prefs` | changing the configuration | session | applies the change of mode or language |
| `/adr` | structural decision | session | records context, alternatives and consequences |
| `/docs` | when you want documentation for people | session | `ARCHITECTURE.md` and diagrams, on demand |
| `/handoff` | delegating to another agent | session | see guide 05 |

## Details

### `/spec`

Reads `.spec/product.md` before asking. If the feature contradicts the product scope, it says so before continuing.

It **always** asks about non-functional requirements: response time, volume, concurrent use, compliance. "None" is accepted without
insisting.

It works on **one feature at a time**, in `.spec/features/NNN-name/`. The requirements use the EARS format, with an ID:

> `REQ-014` — WHEN the email is invalid, THE SYSTEM SHALL respond 422 identifying the field.

A requirement like this can be tested. "The system must validate emails" cannot.

It lists the file names in `references/` and asks before opening anything.

#### Quick mode: `/spec --quick`

For a medium change: up to five requirements, without payment, login, permission, personal data or an architecture decision. It writes a single file, with
requirements, out of scope, decisions and tasks, and asks for **one approval**. After it, everything is implemented, test first, verified and reviewed without
another stop. It only stops for a decision the file does not cover. If the change does not fit, it says why and points to the full flow.

`/spec --quick NNN` resumes one that was interrupted. Commit and push stay as in the rest of the flow.

### `/clarify`

Optional. `/spec` asks about what you know you want. `/clarify` goes through the spec by category (permission, data, states, errors,
numbers, integrations, terms) looking for what **nobody thought of saying** and `/plan` will have to decide.

At most five questions, one at a time, each with a recommendation. The answer is saved in the spec right away.

### `/plan`

Discusses before writing. To understand existing code, it uses the `explorer` subagent, which searches outside the main session and
returns a summary.

### `/analyze`

Gate between planning and implementing. Nine objective checks: every REQ and NFR became a task, every task cites a requirement, every
component was turned into a task, nothing contradicts the constitution, every requirement has a named verification, the feature is
coherent with the product, there is no pending decision, no requirement uses vague language and every requirement has a test level.

Runs at the end of `/plan`. Call it yourself if you changed the spec later.

### `/task`

Reads **only** the requirements cited by the task. If it stops and asks something, that is the correct behavior: a decision came up that the
plan did not cover.

### `/review`

The reviewer runs in an isolated context and did not see the implementation. It lists the security areas touched and recommends `--deep`
when there is login, permission, money, personal data or integration. `--deep` adds up to three `security-auditor` subagents and costs
several times more. See guide 06.

### `/setup` and `/prefs`

Configuration is done by talking. `/setup` also writes `.spec/product.md` by interviewing you. In a project that already has features, it offers
to read the specs and propose a draft, marking with `[CONFIRM]` what it deduced.

`/prefs` is for changing later. If you say "there are three of us now", it sets team mode, creates `SESSION.local.md`, adjusts
`.gitignore`, prunes `state.md`, creates `CODEOWNERS` and lists what you need to configure on GitHub.

### `/close`

The default is cheap on purpose: it rewrites `.spec/state.md` within the 40-line limit and moves the rest to the archive. Use `--full` at the
end of a feature to check requirement by requirement and update the documentation.

## Skill header

Each skill declares model and tools in the block between `---`. For `/verify`:

```yaml
model: inherit
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh *), Bash(tail *)
disallowed-tools: Edit, Write, NotebookEdit
```

| Field | What it does |
|---|---|
| `allowed-tools` | **pre-approves**: these tools run without asking for permission. The others are still available, but ask. |
| `disallowed-tools` | **blocks**: while the skill is active, calling these tools is denied. |
| `disable-model-invocation: true` | only **you** can start the skill, by typing `/name`. Its description does not use context. |

The model can call only `setup`, `analyze`, `verify` and `security` on its own, because other skills depend on them or because they may be
requested in plain language.

## Customizing

Edit the `SKILL.md` files in `.claude/skills/`. The header controls model and tools; the rest is the instruction. Supporting material goes in
`references/` inside the skill's folder and is read only when needed.

The skills are written in English in both installation languages. They tell the agent to talk to you in your language and to write the project
files in the language of `.spec/lang`.
