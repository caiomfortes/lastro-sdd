# Changelog

**English** · [Português](CHANGELOG.pt-BR.md)

Each entry says **what changed** and **why**. Versions before 4.0.0 are described only in Portuguese.

---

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
