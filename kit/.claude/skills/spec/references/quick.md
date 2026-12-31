# Quick mode of /spec

For a medium change: one file, one approval, then everything is implemented and reviewed. A correction without a new requirement
is `/fix`. A sensitive or large change is the full flow.

`/spec --quick NNN` resumes. Without "Approved on" filled in, go to section 3. With it, run the command of section 3 again: if the code is
not the one written there, the requirements changed after the approval. Show them and ask for approval again. If it is the same, go to
section 4 and continue from the first task not done.

## 1. Check that it fits

Do this **before creating any file**. Read `.spec/product.md`, `.spec/constitution.md`, `.spec/domain.md` and
`.spec/features/README.md`. If you need to understand the code, ask `explorer` a specific question.

It does not fit if **any** of these is true:

- it touches payment, login, permission (who can see or change what) or personal data. A route or screen that starts to return a
  person's name, e-mail, phone, address or document counts;
- it requires an architecture decision: hard to revert, with a serious alternative, and constraining what comes next (database,
  external service, framework, a contract others consume);
- it has more than five requirements, counting the non-functional ones and the edge cases.

If it does not fit, **stop**: say which item, where it appears, and that the full flow starts with `/spec`. Create nothing. Do not cut or
join requirements to make it fit. If the user insists, the answer is the same: the limit protects them.

## 2. Write the file

Create `.spec/features/NNN-short-name/spec.md` by copying `.spec/features/_template-quick/`. It is the only file: no `plan.md`, no `tasks.md`.

- Requirements in EARS, in the project language, with the verification column naming the test and its level (unit, integration or end
  to end). The product's `NFR-G-` items already apply.
- Every requirement is in a task, and every task cites a requirement.
- What the request did not say: choose the most likely reading and write it under "Decisions". Ask before writing only if the goal
  itself is not clear. A new dependency is a decision: say which and why.

Now count the requirements and look at the areas again. If it no longer fits, delete the folder you have just created and stop, as in section 1.

## 3. Ask for approval

This is the **only approval**. Show the requirements, what is out of scope, the tasks and the decisions, and say that, after the yes, you
implement, verify and review without stopping. On the main branch, also give the command that creates the branch
`spec/NNN-short-name`, to run before answering.

If they ask for changes, edit the file and show only what changed. Approved: write in "Approved on" the date and the code of the approved requirements, given by
`grep -E '^\| *(REQ|NFR)-' .spec/features/NNN-short-name/spec.md | git hash-object --stdin | cut -c1-8`. Add the feature to the index in
`.spec/features/README.md` and the tasks to `.spec/board.md`, in progress, with your name.

## 4. Implement

Do **every task**, in order of dependency, following sections 3 to 5 of `../../task/SKILL.md`, with these differences:

- do not wait for a go-ahead between tasks;
- there is no `plan.md`: the test level is in the verification column;
- test first, always: the test cites the full ID (`F007-REQ-001`) and fails before the code exists;
- if the profile sends the code to a subagent, launch it once, with all the tasks.

When the tests of a task pass, mark it as done in the table of `spec.md`.

Stop and ask only if:

- a decision that the approved file does not cover comes up;
- an item of section 1 shows up in the code. Say what is already done and point to the full flow;
- the verification does not pass and you cannot find out why.

Commit, push and package installation still follow the rules and permissions of the project: the approval of the file does not cover them.

## 5. Verify and review

```
mkdir -p .tmp; ./scripts/verify.sh > .tmp/verify.log 2>&1; echo "exit=$?"; tail -40 .tmp/verify.log
./scripts/req-trace.sh NNN
```

No requirement may appear as `MISSING`. Then do sections 1 to 3 of `../../review/SKILL.md`, at the normal level, on the whole change:

- if `--areas` points to AUTH, ACC, DATA, INT or a payment, open the lines. A false alarm goes in the summary; a real one is an item of
  section 1: stop;
- more than 400 lines: say so in the summary, without stopping.

Check each finding in the code. **Do not ask what to fix:** fix the confirmed ones that the approved file covers, test first, and verify
again. The others go in the summary.

## 6. Present

- what was done, in 3 to 5 lines, and the files touched;
- the result line of the verification, and the test that proves each requirement;
- the review: what was found, what was fixed and what is left for the user to decide;
- the decisions made, and what was not verified.

Mark the tasks as done on the board and show the git commands (add, commit), and run them after the user's approval. Suggest `/close`.

## If the feature grows

It becomes a full feature: `/spec NNN` completes the sections and `/plan` moves the tasks to `tasks.md`. When that file exists, it is the
one that counts: remove the table from `spec.md`.
