# Changelog

**English** · [Português](CHANGELOG.pt-BR.md)

Each entry says **what changed** and **why**. Versions before 4.0.0 are described only in Portuguese.

---

## 4.3.0

### New

**Preferences of each person, outside Git.** Push by the agent, teaching mode, who writes the code and the data of the machine are now in `.spec/profile.local.md`, changed by talking, in `/prefs`. Before, one person's choice changed the
shared file and applied to the whole team, and paths and accounts went to Git. **In a project that already exists, the update moves nothing:** it lists what looks personal in `.spec/profile.md`, and `/prefs` asks, for each item, whether it is only yours or of the team. The Git history still has what was there.

**Preferences in worktrees.** Claude Code copies the personal file to the worktrees it creates, because of `.worktreeinclude`. In the others, `/start` warns and offers the copy.

**Warnings about personal files.** `verify.sh --check` warns when a personal file is in Git, when Git does not ignore it, when a preference has a value that does not exist and when a worktree does not have your preferences. It never fails because of that.

### Changed

**Nine commands in the menu, instead of seventeen.** They are `/start`, `/spec`, `/plan`, `/task`, `/review`, `/close`, `/fix`, `/prefs` and `/security`. The other eight remain, and the agent uses them at the right step or when you ask in your own words.
**Their names no longer work when typed in Claude Code.** In Codex, nothing changes. Many commands were almost never used, and it was necessary to remember them.

| Before | Now |
|---|---|
| `setup`, `budget` | `/prefs` |
| `setup previous` | `/prefs previous` |
| `clarify` | offered at the end of `/spec` |
| `analyze` | runs at the end of `/plan` |
| `adr` | offered in `/plan` and `/task`, or ask |
| `verify`, `docs`, `handoff` | ask in your own words |

The descriptions of these skills now enter the context: about 150 more tokens per session.

**Push asks for approval by default.** Each person can block it only for themselves, in `.claude/settings.local.json`. In Claude Code, a prohibition in the shared file cannot be loosened by a personal one, so the old default forced everyone.
**The update removes no protection:** a project that blocks push continues to block it, and the update says how to let each person choose.
`git subtree push` and `gh pr merge` now ask for approval too, and so do `git log` and `git diff` with `--output`, which writes a file.

**In Lite, the documents of the project in `.spec/` are never replaced**, not even with `--replace all`. Before, the filled-in profile went to `_previous-flow/`.

**In Lite, the installer does not replace a `.claude/settings.json` with other settings**, such as hooks: the flow's version does not have them, and they would be lost. It also lists the commands that should ask for approval and do not yet.

**`/fix` and `/plan` can write after the check.** The skills `verify` and `analyze` denied edits until the end of the answer, also for the one that called them. `/start` had the same effect on `setup`.

**GitHub Actions pinned to a commit.** A tag can be moved by whoever published it; a commit cannot.

### Changed in Pro

**`sdd push` applies only to you.** With `--project`, it changes the rule for the team. Without options, it says what applies and where it comes from: organization, project or your choice. A prohibition of the organization applies to everyone.

**A shorter `sdd help`.** It shows the commands in common use; `sdd help --all` shows all of them. None was removed.

## 4.2.1

### Fixed in Pro

**A command at the end of a sentence has the right name.** Followed by a period, it appeared without the plugin prefix: `/security.` instead of `/sdd:security.`. It happened in the tutorial and in the description of the `implementer` subagent. `sdd budget` also cited `/spec` and `/plan` without the prefix.

## 4.2.0

### New

**Quick mode for medium changes: `/spec --quick`.** A single file, with requirements and tasks, and one approval; then Claude implements with the test first, verifies and reviews. There was nothing between `/fix` and the full cycle.
It refuses payment, login, permission, personal data, architecture decisions and requests with more than five requirements, and points to the full cycle.

**Choose who writes the code of `/task`.** In `/setup` or `/prefs`: the session itself, or the new `implementer` subagent, on Sonnet or Opus. The default is the session itself, which cost less in our measurement.

**Push with approval, if you want it.** In `/setup` or `/prefs`, you can let the agent push, asking each time. By default, it stays forbidden. The update keeps your choice, also in Lite with `--replace all`, and says which protections your settings do not have yet.

**Two warnings in the review.** `change-check.sh` warns when a test that cites a requirement changed and the requirement did not, and when the change is above 400 lines. A test bent to fit the code hides the error.

**List of dependencies (SBOM) in the CI.** It comes out in CycloneDX and is kept with the run, so you can find out later whether a version with a flaw was in the project.

### Changed

**One session, one model.** The recommendation is now to open on Opus, `claude --model opus`, and not to switch midway: each switch reads the conversation again without cache and usually costs more than it saves. The model in a command's header
covers only the first answer. `opusplan` is no longer recommended, because plan mode normally blocks the files `/spec` and `/plan` write.

**Models of the commands and subagents.** Decision and investigation use Opus, including `/fix`, `/review`, `/security`, `reviewer` and `security-auditor`; the last two with `effort: high`. `explorer` and `verifier` use Sonnet. The other commands
use the session's model, and nothing uses Haiku. Reviews use more tokens.

**Traceability only counts a citation in a test file.** Before, a requirement cited in a document or a comment could appear as tested. When the citation is somewhere else, the message shows the file and how to declare the folder. The update
declares on its own the folders, or only the files, that the project already used.

**The `reviewer` looks for weakened tests or CI and for duplicated code.** These are common ways for an agent to make the verification pass without solving the problem.

**New look for the tutorial.** It is the same as the project map: icons and colours per section, cards and numbered steps, in light and dark themes. The texts did not change.

### Fixed

**`git push`, `git reset --hard` and `git clean` are also forbidden with `git -C folder`.** Before, that form got past the protection. For push, any option before the command counts, such as `git --no-pager push`.

**The CI tools have a fixed version and a SHA-256 checked before running.** opengrep was installed by a script that could change without notice. Jobs and downloads now also have a time limit. In Lite, if you edited `ci.yml`, add `fetch-depth: 0` to `actions/checkout`: without it, the change cannot be compared in the CI.

**`security-scan.sh --areas` finds a main branch with another name**, such as `develop`. Before, it said that nothing had changed. If it does not find one, it now says so.

## 4.1.6

Lite has not changed; the number follows Pro's.

## 4.1.5

Lite has not changed; the number follows Pro's.

## 4.1.4

### Changed

**"Claude Code and Codex" and "Checking" in the tutorial.** The first explains the three ways of use: only Claude Code, only Codex or both together, with the steps for each one. The second explains what the check does, how to
read the result and what to do on a failure. Before, both subjects appeared only in loose sentences, and Codex did not say whether it was instead of Claude Code or together with it.

**Notices at the start.** The "Where to start" screen and those of each situation recall that there is a check, that nothing updates on its own and where the Codex steps are.

## 4.1.3

Lite has not changed; the number follows Pro's.

## 4.1.2

Lite has not changed; the number follows Pro's.

## 4.1.1

### Changed

**Three separate situations.** The instructions start with a choice: I joined a project that already uses Lastro, I am going to create a new project, or I have a project in progress. Each one has its complete steps and says
what is not needed. Before, a single page had everything, and someone who had just joined a project could run an installation for nothing.

**What to replace in the commands.** Everything the person has to fill in appears in brackets and capitals, such as `[PROJECT-FOLDER]`, with the explanation next to it. Before, the examples used names that
looked real, and it was easy to copy the command without noticing that something had to be replaced.

## 4.1.0

### New

**Choice of what is replaced.** When the project already has a file with the same name, the installer shows the list and you switch each one on or off. The original of what is replaced stays in
`_previous-flow/`, and `/setup previous` brings back what belongs to the project. Before, the installer only said it had not replaced the files, and merging was left to the person. Option without questions:
`--replace all|none|file,file`.

**Vulnerable dependencies in the CI.** A new job runs osv-scanner, with a fixed version and a checked hash. It warns, and can be set to block. `security-scan.sh --deps` does the
same on the machine and lists the serious ones by package.

**"Before installing" and "Project with another flow" in the tutorial.** What exists, where to type each command and what can be configured, before the installation commands.

## 4.0.0

### Added

**English and Portuguese.** Templates, tutorial, guide and script messages exist in both languages. English is the default;
`./install.sh <project> --lang pt-BR` installs in Portuguese. The language is stored in `.spec/lang` and can be changed with `/prefs`. The
build refuses a version in which the translation of a file is missing.

**Updating without unnecessary copies.** The installer recognizes the files of previous versions that the project did not edit and
replaces them. Before, each one got a copy next to it to compare.

### Changed

**Skills only in English.** They are instructions for the agent. Keeping two copies would double the work and let them diverge. The agent
talks in the user's language.

**Neutral names.** `instalar.sh` is now `install.sh`, `.sdd-novo` is `.sdd-new`, `referencias/` is `references/`. In `http-check.sh`, `--externo`
and `--limite` are `--external` and `--limit`; the old ones are still accepted.

**Codes of the security areas.** ACES is ACC, NAV is WEB, REDE is NET and DADO is DATA. The numbers are the same. Old specs and tests do not
need to change.

### Updating

Run the installer again. A project already configured in Portuguese stays in Portuguese. The files you edited are not touched: the new version is
placed next to them, ending in `.sdd-new`.
