# 2. Commands

## Main flow

```
/start → /spec → /plan → /task → /review → /close
```

Each command is a **skill**: a folder in `.claude/skills/<name>/` with a `SKILL.md`. In Claude Code you call it with `/name`; in
Codex, with `$name`. It is the same file for both.

The menu has only these commands and `/fix`, `/prefs` and `/security`. Everything else you ask for in your own words.

## Reference

| Command | When to use it | Model | What to expect |
|---|---|---|---|
| `/start` | opening any session | session | 8 lines: where you stopped and the next step; the first time, configures the project |
| `/spec` | new capability | Opus | interview, then numbered requirements and acceptance scenarios to approve; offers to resolve open points |
| `/plan` | spec approved | Opus | solution design, test strategy, then tasks; at the end, checks that everything agrees |
| `/task` | implementing | session | takes a task, you authorize it, it implements and tests |
| `/fix` | bug outside the flow | Opus | locates, proposes, makes the smallest correction |
| `/review` | task finished | Opus | review by an agent that did not implement |
| `/review --deep` | money, login, permission, personal data, integration | Opus | review plus security auditors in parallel |
| `/close` | end of a session | session | saves state, prunes history, commits after your yes |
| `/close --full` | end of a feature, or every 5 sessions | session | the above, plus reconciling spec and documentation |
| `/security --quick` | before a push | Opus | leaked secrets only |
| `/security --area X` | auditing one area (AUTH, ACC, API, WEB, NET, DATA, INT) | Opus | verdict per control |
| `/security` | auditing the project, including old code | Opus | scanners and controls of the areas present |
| `/security --deploy` | before releasing to production | Opus | complete checklist with a verdict per item |
| `/prefs` | changing the configuration, or sessions getting expensive | session | applies the change: push, who writes the code, modes, language |
| `/prefs previous` | bringing your old rules to the flow | session | reads `_previous-flow/` and shows each part before saving |

### Without a command

Eight skills are not in the menu. The agent uses them at the right step, or when you ask. Typing their names with a slash does not work in Claude Code.

| Skill | When the agent uses it | How to ask for it |
|---|---|---|
| `setup` | in the first `/start`; in `/prefs`, to configure again | "configure the project again" |
| `clarify` | offered at the end of `/spec` | "look for open points in the spec" |
| `analyze` | at the end of `/plan` | "check whether the spec and the plan still agree" |
| `verify` | before saying that something is ready | "run the tests" |
| `adr` | offered in `/plan` and `/task` | "record this decision" |
| `budget` | in `/prefs` | "why are the sessions expensive?" |
| `docs` | only when you ask | "generate the README", "draw the database" |
| `handoff` | only when you ask | "hand over task 007-02 to Codex" (guide 05) |

`docs`, `adr` and `handoff` write a file only if you asked or accepted. In Codex, the names still work, with `$`: `$verify`, `$analyze`.

**Coming from 4.2 or earlier:** the names above were commands until 4.2. The update shows what to use instead.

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

#### Open points: `clarify`

Optional, offered at the end of `/spec`. The interview asks about what you know you want. `clarify` goes through the spec by category (permission, data, states, errors,
numbers, integrations, terms) looking for what **nobody thought of saying** and `/plan` will have to decide.

At most five questions, one at a time, each with a recommendation. The answer is saved in the spec right away.

### `/plan`

Discusses before writing. To understand existing code, it uses the `explorer` subagent, which searches outside the main session and
returns a summary.

#### Consistency: `analyze`

Gate between planning and implementing. Nine objective checks: every REQ and NFR became a task, every task cites a requirement, every
component was turned into a task, nothing contradicts the constitution, every requirement has a named verification, the feature is
coherent with the product, there is no pending decision, no requirement uses vague language and every requirement has a test level.

Runs at the end of `/plan`. If you changed the spec later, ask for it again.

### `/task`

Reads **only** the requirements cited by the task. If it stops and asks something, that is the correct behavior: a decision came up that the
plan did not cover.

### `/review`

The reviewer runs in an isolated context and did not see the implementation. It lists the security areas touched and recommends `--deep`
when there is login, permission, money, personal data or integration. `--deep` adds up to three `security-auditor` subagents and costs
several times more. See guide 06.

### `/prefs` and the first `/start`

Configuration is done by talking. The first one, in `/start`, also writes `.spec/product.md` by interviewing you. In a project that already has features, it offers
to read the specs and propose a draft, marking with `[CONFIRM]` what it deduced.

`/prefs` is for changing later. If you say "there are three of us now", it sets team mode, creates `SESSION.local.md`, adjusts
`.gitignore`, prunes `state.md`, creates `CODEOWNERS` and lists what you need to configure on GitHub.

**What is yours and what is the project's.** Push by the agent, teaching mode, who writes the code and the data of your machine are choices of each person. `/prefs`
saves them in `.spec/profile.local.md`, outside Git, and says that the change is only for you. Solo or team, multi-agent and language belong to the project.
To change the default for everyone, say so.

**Coming from a version before 4.3?** Your choices are still in the profile of the project. The update lists them, and `/prefs` asks whether each one is only yours or of the team.

**Push.** By default, the agent asks before each one. If you block it, the rule goes in `.claude/settings.local.json`, outside Git, and the agent
only leaves the command ready. If the project's `.claude/settings.json` blocks push, that applies to everyone, and it only leaves when someone asks for it explicitly.

### `/close`

The default is cheap on purpose: it rewrites `.spec/state.md` within the 40-line limit and moves the rest to the archive. Use `--full` at the
end of a feature to check requirement by requirement and update the documentation.

## Skill header

Each skill declares model and tools in the block between `---`. For `/review`, in short:

```yaml
model: opus
allowed-tools: Read, Glob, Grep, Bash(git diff *), Bash(./scripts/req-trace.sh *)
disallowed-tools: Edit, Write, NotebookEdit
```

| Field | What it does |
|---|---|
| `allowed-tools` | **pre-approves**: these tools run without asking for permission. The others are still available, but ask. |
| `disallowed-tools` | **blocks**: until the end of the answer, calling these tools is denied, also for the skill that called this one. |
| `disable-model-invocation: true` | only **you** can start the skill, by typing `/name`. Its description does not use context. |
| `user-invocable: false` | only **the agent** can start the skill. It leaves the menu, and its name does not work when typed. |

The nine of the menu are started by you; of them, the agent can also call `security`. The eight others are only called by the agent. When a skill calls another,
Claude Code may ask for permission: only `analyze`, `budget` and `verify`, which do not edit files, run without asking. They do not use `disallowed-tools`,
because `/plan` and `/fix` still have to write after calling them: an edit follows the normal permissions. `/start` does not use it either, because it may call `setup`. `/review` and `/security` do.

## Customizing

Edit the `SKILL.md` files in `.claude/skills/`. The header controls model and tools; the rest is the instruction. Supporting material goes in
`references/` inside the skill's folder and is read only when needed.

The skills are written in English in both installation languages. They tell the agent to talk to you in your language and to write the project
files in the language of `.spec/lang`.
