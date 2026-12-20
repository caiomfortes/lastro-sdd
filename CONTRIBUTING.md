# Contributing

Open an issue before a large change, with the problem you found and an example. Issues and PRs may be in English or Portuguese.

## Where to change

| To change | Edit |
|---|---|
| a command | `kit/.claude/skills/<name>/SKILL.md` (English only) |
| a subagent | `kit/.claude/agents/<name>.md` (English only) |
| a script | `kit/scripts/`; each message has both languages: `m "English" "Português"` |
| a project template | `kit/` and the same path in `i18n/pt-BR/kit/` |
| the documentation | `docs/guide/` and `docs/pt-BR/guide/`, or `kit/docs/lastro/` and its translation |

If you do not speak one of the languages, write the one you know and say so in the PR.

## Before the PR

1. Install in a test folder: `mkdir /tmp/test && ./install.sh /tmp/test`.
2. Run the command or script you changed.
3. Record in `CHANGELOG.md` what changed **and why**.

## Criteria

- `AGENTS.md` is limited to 100 lines, and `CLAUDE.md` to 30. They are loaded in every session.
- `kit/` must not have a `README.md`: it would conflict with the project's.
- Scripts use only Bash and common tools, and must work on macOS and Linux.
- Direct texts, without metaphors.

Accepted PRs are incorporated into the source from which this repository is generated, and appear in the next version.
