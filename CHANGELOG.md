# Changelog

**English** · [Português](CHANGELOG.pt-BR.md)

Each entry says **what changed** and **why**. Versions before 4.0.0 are described only in Portuguese.

---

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
