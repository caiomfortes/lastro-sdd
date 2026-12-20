---
name: task
description: Takes the next task from the board and implements it, test first.
argument-hint: "[NNN-NN]"
disable-model-invocation: true
model: inherit
---

# /task

## 1. Select

Read `.spec/board.md`. Available task = pending, no owner, dependencies done.
If there is more than one, list them and ask. If the user named the task, go straight to it.

Present in up to 6 lines: ID, what it does, REQs covered, files expected to change, decisions needed
before starting. Wait for the go-ahead.

## 2. Reserve

Mark the task as *in progress* in `.spec/board.md` with your name in the `owner` column.
If Git is active, instruct the user to create the branch and wait for confirmation.
Branch name: `task/NNN-NN-short-description`. If the task has an issue, cite its number in the PR
description with `closes #N`: GitHub closes the issue on merge.

## 3. Load the excerpt

Read **only**: the REQs cited by the task (not the whole spec), the relevant section of `plan.md`, and
the files you will change. To find where to make the change, delegate to `explorer`.

## 4. Implement

Follow the constitution and AGENTS.md. If a product or architecture decision comes up, STOP and ask. Do
not decide on your own and do not leave it for later.

If the decision is **structural** (hard to revert, with a serious alternative rejected, and constraining
future choices), suggest `/adr` at the end of the task, once. Most implementation decisions are not
structural.

**Test first.** For each REQ of the task, in this order:

1. Write the test at the level defined in the "Test strategy" of `plan.md`, citing the full ID:
   `test_f007_req_014_rejects_invalid_email` or `F007-REQ-014` in the docstring.
2. Run it and **watch it fail** for the right reason (not an import or syntax error).
3. Implement the minimum to make it pass.

A test written after the code tends to describe what the code does, not what the requirement asks, and
passes even when the requirement is wrong. Seeing it fail once proves that it can fail.

## 5. Verify

```
mkdir -p .tmp; ./scripts/verify.sh > .tmp/verify.log 2>&1; echo "exit=$?"; tail -40 .tmp/verify.log
```

Never paste the full output. If it fails, read only the failing excerpt (`grep -A5 FAIL`), fix it and run
again. Present only when it is green.

Then run `./scripts/req-trace.sh NNN` to confirm that the task's REQs appear as `ok`.

## 6. Present

- What was done and why (3 to 5 lines)
- Files touched, one per line, with the role of each
- Verification result (the summary line, not the log)
- REQs covered, and the test that proves each one
- Decisions made along the way

If teaching mode is on in `.spec/profile.md`, add at the end a **new terms** block (term → one sentence)
and a **manual test script** in steps. Keep explanations at the end, not spread through the answer.

## 7. After approval

Mark the task as done on the board and in the feature's `tasks.md`. Prepare the block of git commands at
once (add, commit, rebase, push) for the user to paste.

Do not move on to the next task on your own.
