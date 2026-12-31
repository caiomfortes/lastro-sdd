---
name: prefs
description: Adjusts the project's preferences and modes, actually applying the changes.
argument-hint: "[what to change | previous [file]]"
disable-model-invocation: true
model: inherit
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *)
---

# /prefs

**Invoke the `setup` skill** and follow it when `.spec/profile.md` is not filled in, when there are `.sdd-new` files to merge, when the user
types `previous [file]`, passing it on, or asks to configure again, including the test commands and the checks on GitHub.
**Invoke the `budget` skill** when the user says that the sessions are expensive or slow.

Read `.spec/profile.md` and, if it exists, `.spec/profile.local.md`. Present them in compact form, saying what comes from the project and
what is the choice of this person, and ask what to change. **Apply the change**; do not describe how the user would do it.

**Push, teaching mode, who writes the code and the data of the machine belong to the person.** Write them in `.spec/profile.local.md`,
with the model in "The choices of each person" of the `setup` skill, and say that the change is valid only for this person. Change the default, in
`.spec/profile.md`, only if the user asks to change it for everyone.

**Separate what is personal in `.spec/profile.md`.** Until 4.2, everything was there. Before the rest, look for two things, and if there is none, say nothing. When there are
`.sdd-new` files, do it after merging them. When the profile is not filled in, the `setup` skill comes before: finish it first, and separate
in a round of its own:

- **Choices:** Teaching or Code writing different from the factory value (`off`; `session`, or its translation in a file in Portuguese), in a line that does not say `team default`
  (`valor da equipe`, in Portuguese). For each one, ask whether it is only theirs, or the default of the team. In a solo project, suggest "only mine".
  - Only theirs: write the line in `.spec/profile.local.md`, then put the factory value back in `.spec/profile.md`. In a team, warn before that
    the factory value reaches everyone through Git, and that a colleague who relied on it will have to choose too.
  - Of the team: leave the value, and start the last column of the line with `team default;` or, in a file in Portuguese, `valor da equipe;`. It is not asked again.
- **Paths and other personal data:** paths of one machine, accounts, clients, other projects. Show each excerpt and offer to move it to
  `.spec/profile.local.md`. Move it only after the user says yes, and warn that the Git history still has it.

Ask everything in one round and change only after the answer. Push blocked by the project is not part of this: see push, below.

Changing a **mode** of the project (solo ↔ team, multi-agent) is not editing one line: it involves creating files and reorganizing
state. Follow the "Apply the modes" section of the `setup` skill for that mode, do the work and confirm each file you touched.

Example: the user says "there are three of us now". You set team mode, create `SESSION.local.md`, add it to `.gitignore`,
prune `.spec/state.md`, create `CODEOWNERS`, and say in three lines what they have to configure on GitHub.

Changing **push** by the agent: with approval each time, the default, or blocked.
To block it only for this person, add `Bash(git push *)`, `Bash(git -* push)` and `Bash(git -* push *)` to `permissions.deny` of
`.claude/settings.local.json`; create the file if needed and keep everything else in it. To go back to approval, remove only those three.
If the file is not valid JSON, stop and say so. Do not touch `.claude/settings.json` for the choice of one person: a push rule in its
`deny` means that the project blocks push for everyone. Say so, and move the rules from `deny` to `ask` there only if the user explicitly
asks to change it for the whole team.
Then update the line Push: in `.spec/profile.local.md` for the person, in `.spec/profile.md` for the team.

Changing **who writes the code** of `/task`: in Code writing (`Escrita do código`), in the modes table of `.spec/profile.local.md`, write
`session` (translated if the file is in Portuguese), `sonnet` or `opus`. If the line does not exist, add it. It
applies from the next `/task`.

Changing the **language** of the project files: write `en` or `pt-BR` in `.spec/lang`. It applies to new files and to script
messages. Offer to translate the existing files; do not translate them without being asked.

## Changes that affect cost

Mention them when relevant, without insisting:

- **GitHub `mcp` → `gh-cli`:** one server less to keep connected.
- **Teaching mode off:** reduces output volume.
- **New collaborating agent:** record its file scope; otherwise `/task` does not know what not to touch.

After any structural change, run `./scripts/ctx-budget.sh` and say whether the fixed cost changed.
