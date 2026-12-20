## What was done

_(2 or 3 sentences)_

## Task

closes #N

## Requirements met

> Cite the test that proves each one.

| REQ | Test |
|---|---|
| F00N-REQ-00x | `test_f00n_req_00x_...` |

Output of `./scripts/req-trace.sh NNN`: _(paste the RESULT line)_

## How to test manually

> The acceptance scenarios of the feature's spec, in steps.

1. —
2. —
3. Expected result: —

## Checklist

- [ ] `./scripts/verify.sh` green locally
- [ ] One test per REQ, and each one fails if the requirement is removed
- [ ] `.spec/state.md` and `.spec/board.md` updated (`/close`)
- [ ] Branch updated with main (`git rebase origin/main`)
- [ ] No `.env`, keys, `node_modules` or temporary files in the diff
- [ ] Every new dependency was checked in the official registry and is justified above
- [ ] Security areas touched (`./scripts/security-scan.sh --areas`): ___ · audited with `/review --deep`: yes / not applicable
- [ ] If this PR changes `AGENTS.md`, `CLAUDE.md`, `.claude/` or `.agents/`, a person reviewed it

## Decisions made

_(if there was a deviation from the plan, say which and why)_
