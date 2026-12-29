---
name: review
description: Reviews what was implemented, in an isolated context.
argument-hint: "[--deep]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Glob, Grep, Bash(git diff *), Bash(git status *), Bash(./scripts/req-trace.sh *), Bash(./scripts/change-check.sh *), Bash(./scripts/security-scan.sh *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /review

The review runs in a subagent with a clean context: whoever implemented tends to defend their own
decisions.

| | `/review` | `/review --deep` |
|---|---|---|
| Correctness and tests | `reviewer` | `reviewer` |
| Security | minimum block, done by `reviewer` | `security-auditor`, one per group of areas, in parallel |
| Controls | input, query, secret, authorization, error | levels 1 and 2 of the areas touched |
| Scanners | secrets only | all installed |

## 1. Prepare

```
./scripts/req-trace.sh NNN
./scripts/change-check.sh
./scripts/security-scan.sh --areas
./scripts/security-scan.sh --quick
```

`change-check.sh` compares the work with the main branch. If a test changed and its requirement did not, pass the warning
to `reviewer`. Above 400 lines, tell the user before launching anything, and suggest how to divide: by task or requirement,
each part with its own tests, naming the files of each one. Continue with the whole change if they prefer.

`--areas` lists the security areas touched by the changed files. It is a pattern search and can be wrong in
both directions. Add any area you know was touched and say which one you removed.

If `--quick` exits with code 3, the full search for secrets **was not done**. Say so.

## 2. Choose the level

Without `--deep`, if AUTH, ACC, DATA or INT appears, or if there is payment, say which areas and recommend
`/review --deep`, once. Continue at the requested level.

`--deep` is the default for code coming from a **handoff** and when closing a feature.

## 3. Launch

**`reviewer`**: always. It receives the changed files, the REQs with full ID (`F007-REQ-014`), the
security areas touched, the warnings of `change-check.sh` and the diff of the tests and of `.github/`: it cannot run Git, and
without the diff it does not see what was removed. It does not receive your reasoning.

**`security-auditor`**: only with `--deep`. In parallel with `reviewer`, at most three, grouping the areas
present:

| Instance | Areas |
|---|---|
| 1 | AUTH, ACC |
| 2 | API, WEB, NET |
| 3 | DATA, INT, DEP |

Each one receives its areas, level 2, the changed files and the ones they call. A group with no touched area
is not launched. At the same time, run the full scan:
`mkdir -p .tmp; ./scripts/security-scan.sh > .tmp/sec.log 2>&1; tail -40 .tmp/sec.log`

In an agent without subagents (Codex), go through the same groups in sequence, one at a time, rereading the
control files and not your own reasoning.

## 4. Summarize

Merge repeated findings and sort by severity: control ID or REQ, file:line, problem, fix. Check every critical
or high finding yourself, in the code, before presenting it. Mark what you consider noise, with the reason.

Close with three lines:

- requirements: result of `req-trace`;
- security: areas audited, areas **not** audited and level;
- not verified: controls that depend on the running application or on external configuration, with the command
  (`./scripts/http-check.sh`).

Ask what to fix before changing anything.
