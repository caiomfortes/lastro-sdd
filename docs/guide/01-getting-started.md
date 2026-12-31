# 1. Getting started

## What this flow is

Spec-Driven Development: you write what the program must do **before** writing code, in a format that you and the agent can
check later.

Three differences from simply talking to the agent:

1. What was decided is in a versioned file, not in the conversation.
2. Each requirement has an ID and a test. A command answers "is it ready?".
3. The context cost has a limit. A session does not get more expensive as the project grows.

## Installation

| Your situation | What to do |
|---|---|
| I joined a project that already uses Lastro (`.claude/skills/start` exists in the folder) | nothing to install: open `claude` in the project folder and type `/start` |
| I am going to create a new project | create the folder, run `git init` in it, install as below and type `/start` |
| I have a project in progress, without Lastro | commit whatever is pending, install as below and type `/prefs` |

```bash
# 1. install it in your project (new or existing)
git clone --depth 1 https://github.com/caiomfortes/lastro-sdd.git
./lastro-sdd/install.sh [PROJECT-FOLDER]            # files in English
./lastro-sdd/install.sh [PROJECT-FOLDER] --lang pt-BR   # files in Portuguese
cd [PROJECT-FOLDER]

# 2. open Claude Code on Opus, for the configuration and the first spec
claude --model opus

# 3. first session
/start
```

Replace `[PROJECT-FOLDER]`, including the brackets, with the path of your project's folder, such as `~/projects/shop`. The rest is typed as it is.

`--lang` defines the language of the project files and of the script messages. The agent talks to you in the language you use.
The choice is recorded in `.spec/lang`; to change it, use `/prefs`.

If your project already has a file with the same name, such as a `CLAUDE.md`, the installer asks which ones to replace. The originals are kept in
`_previous-flow/`, and `/prefs previous` brings your rules back. The ones you keep get the flow's version next to them, as `.sdd-new`. `.gitignore` receives only
the missing lines.

If you also use Codex, there is nothing else to do: the installer creates `.agents/skills`, a link to `.claude/skills`, where Codex
finds the same commands (`$spec`, `$task`…).

At the first `/start` of a new project, the configuration runs automatically. It looks at the repository, detects what it can, asks for the rest
in a single round and **configures** it. To change something later, use `/prefs`.

## Check the verification

```bash
./scripts/verify.sh
```

It detects the stack: Python (pip, uv, poetry, Django), Node (npm, pnpm, yarn, bun), Go, Rust, Ruby, PHP, Java, Swift and Elixir.

If the result is "no checks executed", your stack is unusual or the tools are not installed. Fill in the commands table in
`.spec/profile.md` and create `.spec/verify.local.sh`.

Do not continue until this is green. Without it, the agent has no way of proving anything.

## Your first feature

```
/spec I want [describe the capability]
```

It interviews you, writes the requirements in a verifiable format and stops for your approval.

```
/plan
```

It designs the solution, discusses it with you and splits it into tasks.

```
/task
```

It takes the first task, you authorize it, and it implements and tests.

```
/review
/close
```

It reviews in an isolated context and closes the session, saving the state. Next time, `/start` shows where you stopped.

## Three folders

| Folder | What it is | Do you change it? |
|---|---|---|
| `.spec/` | specs, tasks, project state | the agent maintains it, you read it |
| `references/` | wireframes, business rules, examples | you put the material here |
| `.tmp/` | logs of `verify.sh` and `security-scan.sh` | no; it is disposable and outside Git |

## Common mistakes

**Skipping `/spec`.** It works in the first hours. Later, nobody knows why a decision was made.

**A task that is too large.** If it does not fit in one session, split it.

**Letting the spec get outdated.** The agent relies on it. Use `/close --full` at the end of each feature.

**Accumulating history in the state files.** `/close` prunes them on purpose.
