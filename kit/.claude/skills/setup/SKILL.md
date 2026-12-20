---
name: setup
description: "Configures or reconfigures the SDD flow in the project by talking to the user: detects the stack, writes the product document and applies the modes. Use when .spec/profile.md has not been filled in yet."
model: sonnet
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(./scripts/verify.sh *), Bash(git status *), Bash(gh auth status *), Bash(ls *), Bash(find *)
---

# /setup

You configure the flow by **doing the work**, not by explaining how to do it. The user
answers questions; you edit the files, create what is missing and confirm what worked.

If `.spec/profile.md` is already filled in, this is a reconfiguration: show the current
state before asking anything, and change only what the user wants to change.

## 0. `.sdd-new` files

The installer never overwrites a project file. When a `CLAUDE.md`, `AGENTS.md` or workflow
with the same name already existed, it left the flow's version next to it, as
`<file>.sdd-new` (`.sdd-novo` in older versions). Look for them:

```
find . \( -name '*.sdd-new' -o -name '*.sdd-novo' \) -not -path './node_modules/*'
```

For each one: show the user what the old file has that the new one does not (project rules,
commands, conventions) and propose the merge. Project content goes into the new `AGENTS.md`
if it is a rule for any agent, or into the new `CLAUDE.md` if it is specific to Claude. Save
only after the user agrees. At the end, delete the `.sdd-new` file.

`AGENTS.md` keeps its 100-line limit. An old rule that does not fit goes to
`.spec/constitution.md` (if technical) or is dropped with the user's knowledge.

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
4. **Teaching mode?** Extra explanations in each task summary.
5. **Is there personal data, payment, health data or an admin area?** If so, the level in
   `.spec/security.md` is 2; otherwise, 1. Fill in the tables of that file with what you already
   know and leave the rest to the `/spec` of each feature.
6. Confirm what you detected: "I see Django and pytest, and the tests run with `manage.py test`.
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
- If the user answered that they will **not** use it, remove nothing: `.agents/` and `/handoff`
  stay inactive and cost no context.

### Teaching mode

Record it in `.spec/profile.md`. It adds a "new terms" block and a manual test script to the
**end** of each task summary. It does not change the body of the answers.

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

Do not declare the configuration finished without the script running.

### CI

Open `.github/workflows/ci.yml` and **uncomment the block yourself** for the detected stack
(language version and install command). The CI runs the same `verify.sh`; with the block
commented out it installs nothing and fails on the first PR.

## 6. Close

Summary in up to 8 lines: what was configured, what `verify.sh` ran, and what is left for the
user to do elsewhere (GitHub, tool installation, branch protection requiring the CI and
security checks). Then propose `/spec`.
