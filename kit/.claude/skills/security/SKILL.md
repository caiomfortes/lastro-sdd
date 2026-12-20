---
name: security
description: "Security audit: secrets (--quick), risk areas of the project (default) or pre-deploy checklist (--deploy). Use when closing a feature, when touching authentication, payment or personal data, or when asked for a security analysis."
argument-hint: "[--quick|--area X|--deploy] [scope]"
model: sonnet
allowed-tools: Read, Glob, Grep, Bash(./scripts/security-scan.sh *), Bash(grep *), Bash(head *), Bash(tail *), Bash(git ls-files *), Bash(git log *), Bash(jq *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /security

Audits and reports. Does not fix.

| Call | Scope | Does |
|---|---|---|
| `/security --quick` | repository | searches for secrets and a versioned `.env` |
| `/security --area API` | one area | controls of the area, levels 1 and 2 |
| `/security` | what you indicate | scanners and controls of the areas present |
| `/security --deploy` | whole application | all of the above, `http-check` and release checklist |

Difference from `/review --deep`: that one covers the files of the **task**; this one covers the **project**, including old
code.

References, in this folder, opened only when needed:

| File | Content |
|---|---|
| `references/controls/README.md` | areas, levels and verdicts. Read it first |
| `references/controls/<area>.md` | controls of the area, with verification and test |
| `references/vibe-coding.md` | five frequent flaws in AI-generated code, with search commands |
| `references/ai-supply-chain.md` | nonexistent dependency, hidden instruction, secret in the context |
| `references/attack-tests.md` | how to write attack tests |
| `references/deploy-checklist.md` | release items |
| `references/tooling.md` | how to read the output of each scanner |

## `--quick`

```
./scripts/security-scan.sh --quick
```

| Exit | Meaning |
|---|---|
| 0 | gitleaks ran and found nothing |
| 1 | there is a secret or a versioned `.env` |
| 3 | gitleaks missing or failed: only the basic search was done. Do **not** report it as clean |

A secret that was found must be revoked and replaced, even if the commit was deleted.

## Default

1. **Scope.** Ask, if it is not clear. Read `.spec/security.md`: level, sensitive data, exceptions and the project's own
   controls.
2. **Scanners.** Do not install tools; suggest the command.
   ```
   mkdir -p .tmp; ./scripts/security-scan.sh > .tmp/sec.log 2>&1; tail -40 .tmp/sec.log
   ```
   Read reports by excerpt:
   ```
   jq '.[] | {file: .File, rule: .RuleID}' .tmp/sec-gitleaks.json | head -30
   jq -r '.runs[].results[] | "\(.ruleId) \(.locations[0].physicalLocation.artifactLocation.uri)"' .tmp/sec-opengrep.sarif | sort | uniq -c | sort -rn | head -20
   ```
3. **Controls.** Use the `security-auditor` subagent, up to three in parallel: AUTH and ACC; API, WEB and NET; DATA, INT and
   DEP. Pass areas, level and files. Without subagents, one group at a time. Scanners do not detect missing authorization: ACC
   is always read manually.
4. **Confirm** every critical or high finding in the code.
5. **Report:**
   ```
   ## Audit — [scope] · level N
   ### Findings: N (critical: X)
   #### [SEVERITY] ID — title
   - file:line · How to exploit · Fix · Regression test
   ### Controls: OK n · FAIL n · EXCEPTION n · NOT APPLICABLE n · NOT VERIFIED n
   ### Not verified
   [control, reason and how to verify]
   ### Discarded
   [scanner finding considered noise, and why]
   ```

## `--deploy`

The default on the whole application, level 2, plus `references/deploy-checklist.md`. For the controls that depend on the running
server, ask the user to run this and bring the output:

```
./scripts/http-check.sh https://user-address --external
```

Do not run it against an external address on your own: you cannot confirm who owns the server. Against `http://localhost`, you
may. The same applies to OWASP ZAP (`references/tooling.md`).

End with one sentence: it can be released, or it cannot and why. Is there a level 1 `NOT VERIFIED`? Then the answer is "not
confirmed", with the list.

## After the report

Ask what to do with each finding. When you get the answer:

- **fix:** it becomes a requirement in the feature's spec and a task in `.spec/board.md`, with a regression test citing the REQ and
  the control;
- **accept the risk:** a line under "Exceptions" in `.spec/security.md`, with reason, owner and expiry date. A critical finding is
  not accepted without that line.
