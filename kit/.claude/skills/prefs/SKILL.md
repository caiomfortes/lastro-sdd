---
name: prefs
description: Adjusts the project's preferences and modes, actually applying the changes.
argument-hint: "[what to change]"
disable-model-invocation: true
model: inherit
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *)
---

# /prefs

Read `.spec/profile.md`, present it in compact form and ask what to change.
**Apply the change**; do not describe how the user would do it.

Changing a **mode** (solo ↔ team, multi-agent, teaching) is not editing one line: it involves creating files and reorganizing
state. Follow the "Apply the modes" section of `/setup` for that mode, do the work and confirm each file you touched.

Example: the user says "there are three of us now". You set team mode, create `SESSION.local.md`, add it to `.gitignore`,
prune `.spec/state.md`, create `CODEOWNERS`, and say in three lines what they have to configure on GitHub.

Changing **push** by the agent: blocked by default, or with approval each time.
In `.claude/settings.json`, move `Bash(git push *)`, `Bash(git -* push)` and `Bash(git -* push *)` from `deny` to `ask`, and
change nothing else there. To block again, move them back.
Then update Push in the modes table of `.spec/profile.md`, in the language of the file.

Changing **who writes the code** of `/task`: in Code writing (`Escrita do código`), in the modes table of `.spec/profile.md`, write
`session` (translated if the file is in Portuguese), `sonnet` or `opus`. If the line does not exist, as in projects from before 4.2, add it. It
applies from the next `/task`.

Changing the **language** of the project files: write `en` or `pt-BR` in `.spec/lang`. It applies to new files and to script
messages. Offer to translate the existing files; do not translate them without being asked.

## Changes that affect cost

Mention them when relevant, without insisting:

- **GitHub `mcp` → `gh-cli`:** one server less to keep connected.
- **Teaching mode off:** reduces output volume.
- **New collaborating agent:** record its file scope; otherwise `/task` does not know what not to touch.

After any structural change, run `./scripts/ctx-budget.sh` and say whether the fixed cost changed.
