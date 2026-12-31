---
name: verify
description: Runs the project's canonical verification (scripts/verify.sh) and reports in a few lines. Use before claiming that something works.
argument-hint: "[--fast|--check]"
user-invocable: false
model: inherit
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh *), Bash(./scripts/req-trace.sh *), Bash(tail *), Bash(head *), Bash(grep *)
---

# /verify

**Read only.** This skill changes no file. If another skill called it, go back to that one afterwards.

```
mkdir -p .tmp; ./scripts/verify.sh > .tmp/verify.log 2>&1; echo "exit=$?"; tail -40 .tmp/verify.log
```

If it passed: report in one line (what ran, how many tests, time).

If it failed: read **only** the failing excerpt.

```
grep -n -E "FAIL|Error|error:|✗|assert" .tmp/verify.log | head -20
```

Then open the context of one failure at a time with `grep -A10`. Never dump the whole log.

Report: what failed, expected vs. actual, probable cause. Ask whether to fix it.

If the project has no tests yet for what is being verified, say so instead of inventing a result, and propose
which tests to create, linked to the REQs.

Green does not mean "every requirement is tested". It means "the existing tests pass". If there is an active
feature, run `./scripts/req-trace.sh NNN` and report its result line as well.
