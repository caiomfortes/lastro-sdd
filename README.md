# Lastro SDD

**English** · [Português](README.pt-BR.md)

A workflow for programming with **Claude Code** and **Codex** in which you first write what the system must do, and only then does
the agent write code. SDD stands for *Spec-Driven Development*.

[![Check](https://github.com/caiomfortes/lastro-sdd/actions/workflows/check.yml/badge.svg)](https://github.com/caiomfortes/lastro-sdd/actions/workflows/check.yml)
· Version 4.3.0 · [Apache 2.0 license](LICENSE) · [What changed](CHANGELOG.md)

![Tutorial screen included with the flow, showing the cycle of a feature](docs/images/tutorial.png)

## The problem

When you ask the agent for code directly, the agreement stays in the conversation. Days later, nobody knows what was decided, what was
tested and what the agent settled on its own.

In this flow, the work is divided into steps. Each step is a command that saves the result in project files and stops. You approve and
decide when to continue.

## How it works

```mermaid
flowchart LR
    start["/start<br/>opens the session"] --> spec["/spec<br/>what to do"]
    spec --> plan["/plan<br/>how to do it"]
    plan --> task["/task<br/>test and code"]
    task --> review["/review<br/>isolated review"]
    review -->|next task| task
    review --> close["/close<br/>saves the state"]
```

| Command | The agent | You decide |
|---|---|---|
| `/start` | summarizes where work stopped; the first time, configures the project | what to do today |
| `/spec` | interviews you and writes numbered requirements | whether the requirements are right |
| `/spec --quick` | medium change: one file, then implements and reviews everything | one approval |
| `/plan` | designs the solution and splits it into tasks | whether the plan makes sense |
| `/task` | writes the test, watches it fail, implements and verifies | when to start the task |
| `/review` | reviews in another context, without seeing the conversation | what to fix |
| `/close` | saves the state for the next session | — |

The menu has three more: `/fix`, for bugs; `/security`, for audits; and `/prefs`, for your preferences. For the rest, such as running the tests,
recording a decision or generating documentation, ask in your own words:
[command guide](docs/guide/02-commands.md).

### From request to test

Each requirement receives a number, repeated in the task, the test and the commit:

```
.spec/features/007-customers/spec.md   REQ-014  WHEN the email is invalid, THE SYSTEM SHALL respond 422
tests/test_customers.py                def test_f007_req_014_rejects_invalid_email():
```

A command shows what has no test:

```
$ ./scripts/req-trace.sh 007
   ok      REQ-013  ./tests/test_customers.py
   MISSING REQ-014  no test citing F007-REQ-014

RESULT: 1/2 requirements with a test citing the ID.
```

## Install

| Your situation | What to do |
|---|---|
| I joined a project that already uses Lastro (`.claude/skills/start` exists in the folder) | nothing to install: open `claude` in the project folder and type `/start` |
| I am going to create a new project | create the folder, run `git init` in it, install as below and type `/start` |
| I have a project in progress, without Lastro | commit whatever is pending, install as below and type `/prefs` |

**Requirements:** Git, Bash and [Claude Code](https://code.claude.com/docs) or Codex. On Windows, use WSL.

```bash
git clone --depth 1 https://github.com/caiomfortes/lastro-sdd.git
./lastro-sdd/install.sh [PROJECT-FOLDER]
cd [PROJECT-FOLDER] && claude
```

Replace `[PROJECT-FOLDER]`, including the brackets, with the path of your project's folder, such as `~/projects/shop`. The rest is typed as it is.

In the session, type `/start` in a new project, or `/prefs` in a project in progress. It detects the language, asks a few questions and configures the rest.

If a file with the same name exists, such as a
`CLAUDE.md`, the installer asks which ones to replace. **Nothing is deleted**: the originals stay in `_previous-flow/`, and `/prefs previous` brings your rules back.

**Does the project already have an older flow, in `.claude/commands`?** Commit first, install, and type `/prefs`. The agent shows the
list of old files, keeps them in `_previous-flow/` with your approval and brings your rules, commands and CI steps to the new ones.

In Codex, the commands use a dollar sign: `$start`, `$spec`, `$task`.

### Languages

| Option | Project templates, tutorial and script messages |
|---|---|
| (default) | English |
| `--lang pt-BR` | Brazilian Portuguese |

The agent talks to you in the language you use. The internal instructions of the commands are in English in both cases.

## What is added to the project

| Path | Content |
|---|---|
| `AGENTS.md`, `CLAUDE.md` | rules the agent reads in every session |
| `.claude/` | 9 commands, 8 skills the agent uses by itself, 5 subagents and the permissions |
| `.spec/` | product, requirements, plans, tasks and state |
| `scripts/` | verification, requirement tracing, security and context cost |
| `.github/` | CI, PR and issue templates |
| `docs/lastro/` | tutorial for newcomers to the project; open `index.html` in the browser |

## Design decisions

- **The fixed cost is limited.** What the agent loads in every session has a line limit. History goes to files it does not read on its own, so
  sessions do not get more expensive as the project grows.
- **Test before code.** A test written afterwards tends to describe what the code does, not what was asked.
- **The implementer does not review.** `/review` runs in a subagent without access to the conversation.
- **The riskiest points are blocked by configuration.** In Claude Code, the agent cannot read `.env` with the reading tool, and it asks
  for your approval before each commit and each push. In `/prefs`, each person can block push only for themselves, outside Git.
- **Security with written criteria.** `/review --deep` and `/security` follow 90 controls, with reference to OWASP ASVS 5.0: login, authorization,
  endpoints, browser, HTTPS, data and integrations.

## Programming languages

The verification recognizes Python, Node, Go, Rust, Ruby, PHP, Java, Swift and Elixir. For others, put the commands in `.spec/verify.local.sh`.

## Limitations

- A wrong requirement, once approved, results in wrong code, even if tested.
- The spec and plan steps add work. For small corrections, use `/fix`.
- `req-trace.sh` checks whether a test cites the requirement, not whether the test is good.
- The security review does not replace a penetration test.
- In Codex, the Claude Code permissions do not apply; the instructions, its own protections and the CI do.

## Documentation

| To | Open |
|---|---|
| understand the flow | tutorial: `kit/docs/lastro/index.html`, in the browser |
| use it for the first time | [getting started](docs/guide/01-getting-started.md) |
| look up a subject | [complete guide](docs/guide/README.md) |
| propose a change | [CONTRIBUTING.md](CONTRIBUTING.md) |

## Pro edition

The same flow, installed as a Claude Code plugin instead of copied into each project. It adds the `sdd` command to prepare, check and
update projects, automatic checks for edit scope, nonexistent packages and completion without tests, teamwork with GitHub Issues,
organization rules shared by several projects, a CI action, mutation testing and a dashboard. Paid once, with all future versions:
[Lastro SDD Pro](https://9168415020520.gumroad.com/l/lastro-sdd-pro).

## License

[Apache 2.0](LICENSE). Made by [Caio Fortes](https://github.com/caiomfortes).
