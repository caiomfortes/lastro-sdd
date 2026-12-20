# 9. Scripts in detail

> The function of each file, with what goes in it, what does not and an example, is in the "Files" section of the tutorial (`docs/lastro/index.html`).

## Why scripts, and not only instructions

Asking the agent to "run the tests" gives a different result each time. The script fixes what is executed, the exit code and the format. The agent, you and the CI get the same
result.

| Script | Question it answers |
|---|---|
| `verify.sh` | do the existing tests and checks pass? |
| `req-trace.sh` | does every requirement have a test? |
| `security-scan.sh` | is there a secret, a vulnerable dependency or a risk pattern? |
| `http-check.sh` | is the running server configured correctly? |
| `ctx-budget.sh` | how much does each session cost before it starts? |

The messages follow `.spec/lang`. To force a language in one run: `SDD_LANG=pt-BR ./scripts/verify.sh`.

## `verify.sh`

In this order:

1. **Preconditions:** Python virtual environment, `node_modules`, package manager (from the lockfile). If something is missing, it exits with 2 **without running anything**.
2. **One block per stack:** Python, Node, Go, Rust, Ruby, PHP, Java/Kotlin, Swift and Elixir. One failure does not interrupt the others.
3. **`.spec/verify.local.sh`**, if it exists: the project's own commands.
4. **Result.**

| Exit | Meaning | What to do |
|---|---|---|
| 0 | everything passed | continue |
| 1 | something failed | read the failing excerpt in `.tmp/verify.log` |
| 2 | environment not ready | activate the venv or install dependencies |
| 3 | nothing was executed | fill in `profile.md` and create `.spec/verify.local.sh` |

Example of `.spec/verify.local.sh` in a monorepo:

```bash
step "api: tests"  bash -c 'cd apps/api && uv run pytest -q'
step "web: tests"  bash -c 'cd apps/web && npm test'
```

**It does not:** install dependencies, measure coverage, test security or evaluate whether a test is good.

## `req-trace.sh`

Reads the IDs in the first column of the tables of each `spec.md` and looks for `F007-REQ-014` (or `f007_req_014`) in the code. `--strict` exits with 1 when a test is missing; use it in
the CI to block the merge.

**It does not** evaluate the test. An empty test with the right name counts as `ok`; `/review` checks that.

## `security-scan.sh`

| Step | Tool | Without it |
|---|---|---|
| Secrets | gitleaks, on the whole history | basic search in the current files, and exit 3 |
| Code | opengrep or semgrep; bandit in Python | listed as missing |
| Dependencies | osv-scanner; otherwise `npm audit`, `pip-audit`, `govulncheck`, `cargo audit` | listed as missing |
| Patterns | `grep`, with the ID of the related control | always runs |

`--areas` compares the changed files with the main branch and lists the security areas touched. It does not find flaws: it shows where to look.

Reports go to `.tmp/sec-*`. The value of a secret is hidden, so it does not enter the agent's context.

## `http-check.sh`

Makes requests to the running application and checks what depends on the server, the proxy or the CDN. Outside localhost, it requires `--external`: the URL must be yours or you must be
authorized. `--limit` sends invalid logins until it gets 429 and works only on localhost.

## `ctx-budget.sh`

Adds up what is loaded in every session and compares it with the limits. It is an estimate by word count, useful for comparing two measurements.

## Where the scripts are called

| Moment | verify | req-trace | security-scan | http-check | ctx-budget |
|---|---|---|---|---|---|
| `/task` | yes | yes | | | |
| `/review` | | yes | `--areas`, `--quick` | | |
| `/review --deep` | | yes | full | | |
| `/security --deploy` | | | full | yes, by you | |
| `/close --full` | | yes | | | |
| `/budget` | | | | | yes |
| CI, in every PR | yes | yes | gitleaks and opengrep directly | | |
