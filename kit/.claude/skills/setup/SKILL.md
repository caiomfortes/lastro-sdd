---
name: setup
description: "Configures or reconfigures the flow in the project by talking to the user, and brings in what the project had before. Use when .spec/profile.md is not filled in, when there are .sdd-new files, or when called by /prefs."
argument-hint: "[previous [file]]"
user-invocable: false
model: opus
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(./scripts/verify.sh *), Bash(git status *), Bash(gh auth status *), Bash(ls *), Bash(find *)
---

# /setup

You configure the flow by **doing the work**, not by explaining how to do it. The user
answers questions; you edit the files, create what is missing and confirm what worked.

If `.spec/profile.md` is already filled in, this is a reconfiguration: show the current
state before asking anything, and change only what the user wants to change.

## 0. `.sdd-new` files

When the user chose to keep a file that has the same name as one of the flow, such as
`CLAUDE.md`, `AGENTS.md` or a workflow, the flow's version was left next to it, as
`<file>.sdd-new` (`.sdd-novo` in older versions). Look for them:

```
find . \( -name '*.sdd-new' -o -name '*.sdd-novo' \) -not -path './node_modules/*'
```

For each one: show the user what the old file has that the new one does not (project rules,
commands, conventions) and propose the merge. Project content goes into the new `AGENTS.md`
if it is a rule for any agent, or into the new `CLAUDE.md` if it is specific to Claude. Save
only after the user agrees. At the end, delete the `.sdd-new` file.

From `.claude/settings.json.sdd-new`, add the new rules to the project's lists and remove none. For push,
follow what the project already has: if a rule that blocks push to any branch is in `deny`, as `Bash(git push *)`, keep all of them in `deny` and none in `ask`,
even if it misses `git -C`;
otherwise, keep them in `ask`. A rule about one branch stays as it is, and the others continue with approval. If Push, in the modes table of `.spec/profile.md`, says something else, tell the user: the stricter one applies.

`AGENTS.md` keeps its 100-line limit. An old rule that does not fit goes to
`.spec/constitution.md` (if technical) or is dropped with the user's knowledge.

## 0b. What the project had before

Most projects do not start from zero, and each one worked in its own way. Look for:

- `_previous-flow/`: originals the user chose to replace at installation. `README.md` there lists each one, with a box
  that is checked after you have reviewed it.
- Commands, agents or rules still in place that compete with this flow: `.claude/commands/`, `SESSION.md`,
  `.cursorrules`, `.specify/`, `openspec/`, `.kiro/`, `_bmad/`. Say what each one does and where it contradicts this flow, and
  ask, one by one: keep it or set it aside. To set aside, move it to `_previous-flow/` without the leading dot,
  rename `AGENTS.md` and `CLAUDE.md` there to `*.old.md`, and add it to that `README.md`. Never delete an original.

**`previous [file]`**, usually from `/prefs previous`: the user wants only this section, at any moment after the installation. Do it for the files not yet
checked, or for the one named, even if checked, and stop. Do not repeat the rest of the configuration.

Do not assume a known format. Read each original and sort its content into three lists: **belongs to the project** (business rules,
conventions, commands, environment), **replaced by this flow** (steps, roles and formats of the old way of working) and **unclear**. Show the
lists, ask about the unclear ones, and save only what the user approves:

| From | To |
|---|---|
| project rules in the old `AGENTS.md` and `CLAUDE.md` (not the rules of the old flow) | the new `AGENTS.md` or `CLAUDE.md`; technical principles, `.spec/constitution.md` |
| commands and customizations of the old verification script | `.spec/profile.md` and `.spec/verify.local.sh` |
| stack, services and environment variables of the old CI | the flow's workflow, in step 5 |
| `SESSION.md` | `.spec/state.md`: only what still affects the next step |
| numbered files of version 2 in `spec/` | `01` → `constitution.md`; `02` → `product.md` and one line per feature in the index; `04` → open tasks in `board.md`, finished ones in `archive/tasks-done.md` |
| commands, skills and agents the user wrote or edited | ask, one by one, whether they are still needed |

Specs already in `.spec/features/` stay as they are. Do not convert old specs all at once: each one is converted
when someone changes that feature. If `.spec/` came from an older version, compare its documents with this skill and
add only the missing fields.

At the end, check the box of each reviewed file in `_previous-flow/README.md` and list what was left behind and why. Deleting the
folder is the user's decision.

## 1. Find out what you can on your own

Look before asking. Do not ask for what is written in the repository.

```
ls -a
cat package.json pyproject.toml go.mod Cargo.toml composer.json 2>/dev/null | head -40
git status 2>/dev/null | head -3
gh auth status 2>/dev/null | head -3
git log --oneline 2>/dev/null | wc -l
```

You now know the stack, the package manager, whether there is Git, whether `gh` is
authenticated and **what kind of project this is**:

- **New:** almost no code and no relevant commits.
- **Existing, without the flow:** code and history, but `.spec/features/` is empty. This is the
  case of a repository cloned from GitHub. Use the "Existing project" path in step 3.
- **Existing, with features:** `.spec/features/` already has specs.

## 2. Ask what cannot be discovered

One round only, grouped. Do not run a ten-turn interview.

1. **Language of the project files?** `.spec/lang` holds `en` or `pt-BR`. Confirm only if the user
   writes in a language other than the recorded one.
2. **Alone or in a team?**
3. **Will another AI program be used as well?** (Codex, Copilot, Cursor, Gemini, Aider)
4. **Teaching mode, for you?** Extra explanations in each task summary.
5. **Is there personal data, payment, health data or an admin area?** If so, the level in
   `.spec/security.md` is 2; otherwise, 1. Fill in the tables of that file with what you already
   know and leave the rest to the `/spec` of each feature.
6. **May the agent run `git push` for you?** By default it may, with an approval each time. The other option is to block it:
   you prepare the command and the user runs it.
7. **Who writes the code of `/task`?** The session itself, or a subagent on Sonnet or on Opus. Show the default of
   `.spec/profile.md` and keep it if the user has no preference.

   The answers to 4, 6 and 7 are personal: see "The choices of each person", in step 4.
8. Confirm what you detected: "I see Django and pytest, and the tests run with `manage.py test`.
   Is that right?"

Do not ask here what the project is. That is step 3, and it deserves more room.

## 3. Write `product.md`

`.spec/product.md` answers "what is this?" for a person. Without it, someone who opens the
repository sees numbered folders and does not understand the product.

### New project

Interview the user, one question at a time. This is the only place in the flow where going
slowly pays off, because everything else is built on it.

1. What problem exists today, and for whom? **Ask for the problem without the solution.** If the
   person can only describe the solution, insist once.
2. What will the system do, in the user's language?
3. Who will use it? For each one: what they want, and what they should **never** be able to do.
   The second part becomes an authorization rule later.
4. Describe the complete path of someone using it, from start to finish.
5. What did you decide **not** to do?
6. Constraints: deadline, audience, device, language, compliance (GDPR, LGPD)?
7. Global constraints on performance, volume, availability or accessibility? They become `NFR-G-`.
8. How will you know it worked?

Write in **prose**. Only the global NFRs become a table.

### Existing project, without the flow (adoption)

The code is already the source of truth about what the system does. Do not write retroactive
specs for everything: it takes days to document what already works and nobody will touch. Do
the minimum that gives orientation, and leave the rest for when a feature is changed.

1. **Map from the outside.** Delegate to the `explorer` subagent, with narrow questions, one at a
   time: "what are the entry points (routes, screens, commands)?", "what are the persisted
   entities?", "how do the tests run and where are they?". Do not scan the repository in the main
   session.
2. **Draft `product.md`** from the README, the routes and the entities. Mark everything you
   deduced with `[CONFIRM]`.
3. **Draft `constitution.md`** with the conventions the code **already follows** (framework,
   folder structure, test library, error style). The constitution of an existing project
   describes; it does not invent. A rule the current code breaks becomes a question.
4. **Draft `domain.md`** with the entities and the names the code uses.
5. **Feature index** in `.spec/features/README.md`: one line per existing capability, status
   `delivered`, no folder and no EARS. The folder is created when someone changes that
   capability, and `/spec` then writes the REQs of what will change.
6. **Run `verify.sh`.** An existing project is often red or partial the first time. That is a
   diagnosis, not a task for you now: record it in `state.md`.

Show the drafts and ask for corrections before saving. Everything later relies on these files.

### Project that already has features

Offer a draft instead of an interview from scratch:

> I can read the specs of the existing features and propose a draft of `product.md`.
> You correct what is wrong. Shall I?

If accepted: read `.spec/features/README.md` and the specs, and **infer** problem, actors,
journeys and scope. Mark with `[CONFIRM]` everything you deduced instead of reading it
explicitly. Do not invent success criteria or business constraints: ask.

At the end, group the feature index by journey.

## 4. Apply the modes

Each answer becomes real configuration. **You do it; you do not instruct.**

### The choices of each person

Push, teaching mode, who writes the code and the data of the person's machine belong to the person, not to the project. Write them in
`.spec/profile.local.md`, which is outside Git, and say that the change is valid only for this person. `.spec/profile.md` holds the
default of the project: change it only if the user asks to change it for everyone, and say that it reaches the others through Git.

The file has only what differs from the project. Create it on the first choice, in the language of `.spec/lang`, with the names of
the lines of `.spec/profile.md`:

```markdown
# Personal profile

> Outside Git. Only what you changed from `.spec/profile.md`. Adjustable with `/prefs`.

## Modes

| Mode | Value | What changes |
|---|---|---|
| Teaching | `on` | adds "new terms" and a test script at the end of each task |

## My machine

- —
```

### Personal data in the project profile

Do not mix it with the questions above: do it at the end, in a round of its own.
Look in `.spec/profile.md` for personal data: paths of one machine, accounts and user names, clients, other projects of the person.
Show each excerpt and ask whether to move it to "My machine", in `.spec/profile.local.md`. Move it only after the user says yes, and
warn that the Git history still has it. Without a yes, leave it where it is.

If `./scripts/verify.sh --check` warns that a personal file is in Git, show the command, `git rm --cached` with that file, and run it
only if the user agrees.

### Solo (default)

Nothing to do besides recording it in `.spec/profile.md`.

### Team

- Set collaboration to `team` in `.spec/profile.md`.
- Create `SESSION.local.md` from the model below and add it to `.gitignore`.
- Rewrite `.spec/state.md`, keeping only what belongs to the project: active feature, live
  decisions, blockers. "Where I stopped" moves to each person's local file.
- Create `.github/CODEOWNERS` if it does not exist, and ask who reviews what.
- Explain in three lines what the user has to do **on GitHub**, because you cannot: require a
  green CI and one approval before merging into main.
- From here on, feature and task IDs come from the issue number, so they do not collide.

```markdown
# Local session — [your name]

> Not versioned. Personal state. What belongs to the project goes in .spec/state.md.

- **Where I stopped:**
- **My active task:**
- **Questions for the team:**
```

### Multi-agent

- Fill in the agents table in `.spec/profile.md` with the role and file scope of each one.
- Confirm that `AGENTS.md` exists and that `CLAUDE.md` starts with `@AGENTS.md`.
- Confirm that `.agents/skills` exists and points to `.claude/skills` (`ls -la .agents/`).
  Codex finds the same skills through it (`$spec`, `$task`…). If the project is used on Windows
  without symbolic link support, warn the user: there the folder has to be copied.
- Point to the "Multi-agent" guide in the flow documentation.
- If the user answered that they will **not** use it, remove nothing: `.agents/` and the `handoff` skill
  stay inactive and cost no context.

### Teaching mode

Record it as a choice of the person. It adds a "new terms" block and a manual test script to the
**end** of each task summary. It does not change the body of the answers.

### Who writes the code

Record it as a choice of the person, in the line Code writing (`Escrita do código`): `session` (translated if the file is
in Portuguese), `sonnet` or `opus`. `/task` reads it. In Codex and other agents the session always writes, whatever the choice is.

### Push

Approval each time is the default of the flow. Act only if the user chose something else.
To block it only for this person, add `Bash(git push *)`, `Bash(git -* push)` and `Bash(git -* push *)` to `permissions.deny` of
`.claude/settings.local.json`; create the file if needed and keep everything else in it. To go back to approval, remove only those three.
If the file is not valid JSON, stop and say so. Do not touch `.claude/settings.json` for the choice of one person: a push rule in its
`deny` means that the project blocks push for everyone. Say so, and move the rules from `deny` to `ask` there only if the user explicitly
asks to change it for the whole team.
Then update the line Push: in `.spec/profile.local.md` for the person, in `.spec/profile.md` for the team.

## 5. Verify for real

```
./scripts/verify.sh
```

The script detects the stack on its own. Three outcomes:

- **Green:** done. Say what it ran.
- **No checks executed:** unusual stack or missing tools. Fill in the commands table in
  `.spec/profile.md` and the file `.spec/verify.local.sh` (lines of `step "name" command`). Run it again.
- **Red:** the project already had a problem before you touched it. Report it and ask whether
  to handle it now or record it as a task.

If the tests are in a folder whose name does not say so, such as `qa/`, fill in Test folders in `.spec/profile.md`, with each path
between backticks. Without it, `./scripts/req-trace.sh` does not count them.

Do not declare the configuration finished without the script running.

### CI

Open `.github/workflows/ci.yml` and **uncomment the block yourself** for the detected stack
(language version and install command). The CI runs the same `verify.sh`; with the block
commented out it installs nothing and fails on the first PR.

## 6. Close

Summary in up to 8 lines: what was configured, what `verify.sh` ran, and what is left for the
user to do elsewhere (GitHub, tool installation, branch protection requiring the CI and
security checks). Then propose `/spec`.
