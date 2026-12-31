---
name: plan
description: Technical plan, test strategy and tasks of the active feature.
argument-hint: "[NNN]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(gh issue list *)
---

# /plan

> **Model.** The header covers only the first answer; the rest of the conversation runs on the session's model.
> In your first message, say once: if the session is not on Opus, type `/model opus` before answering.
> Do not run this command in plan mode: it needs to write files.

## 1. Read the minimum

`.spec/product.md`, `.spec/constitution.md`, `.spec/domain.md` and
`.spec/features/NNN-*/spec.md`. Nothing else for now.

The product's `NFR-G-` items apply to this feature even when its spec does not mention them. Check
that the plan respects them.

If you need to understand existing code, **delegate to the `explorer` subagent** with a specific
question. Do not scan the repository in the main session.

## 2. Think before writing

Present in running text: components, dependencies between them, contracts that other parts will
consume, risks, suggested order and why. Ask whether it makes sense.
Wait for approval before saving any file.

## 3. Test strategy

Before splitting into tasks, decide **at which level** each requirement is proved, and write it in the
"Test strategy" section of `plan.md`:

| Level | Proves | Use for |
|---|---|---|
| Unit | one isolated rule, quickly | business rule, calculation, validation |
| Integration | real parts working together (database, API, queue) | contract, persistence, authorization |
| End to end | the whole acceptance scenario | scenarios that touch money, login or the main path |

As much as possible in unit tests, as much as needed in integration, few end to end.
Authorization (user A cannot read B's data) is always integration: in a unit test it passes with a mock
and fails in production.

A security requirement has its test defined here, like the others: use the "Test" column of the area
file in `.claude/skills/security/references/controls/`. What can only be confirmed with the application
running (HTTPS, headers, TLS) goes as `http-check` in the notes column.

If the feature exposes an API or event consumed by another part, write the contract in
`.spec/features/NNN-*/contracts/` (OpenAPI, JSON Schema, or a `.md` with sample requests and responses)
and plan a contract test.

## 4. Save

- The feature's `plan.md`: approach, components, contracts, test strategy, risks, order.
- The feature's `tasks.md`: each task with ID, REQs covered, dependencies and whether it can run in parallel.

If the feature came from the quick mode, move the tasks from the table of `spec.md` to `tasks.md` and remove the table.

Granularity rules: a task fits in one session; infrastructure before feature; every task cites at least
one REQ. If a task cites none, the spec is incomplete: go back to `/spec`.

Mark the **Parallel** column as `yes` only when the task does not edit any file that another pending task
edits and does not depend on a contract that is not written yet. The `handoff` skill uses it to know what can go to
another agent at the same time.

## 5. Structural decisions

While designing, mark the decisions that meet the **three** conditions of an ADR: hard to revert, had a
serious alternative that was rejected, and constrains future decisions. Record them in the `plan.md` table.

If there are any, tell the user how many and offer the `adr` skill to record them. **Offer it once**, and invoke it if they accept.

Non-functional requirements are the most common source of structural decisions. If the spec has `NFR` items,
check that the plan answers each one, and whether the answer was a choice between alternatives.

## 6. Consistency

Invoke the `analyze` skill and report the result. It checks that every REQ and NFR became a task, that every
task cites a requirement, and that nothing contradicts the constitution.

If there is a blocker, resolve it before sending the user to `/task`.

## 7. Board and GitHub

Add the ready tasks to `.spec/board.md`.

GitHub (see `.spec/profile.md`):
- `off`: stop here.
- `gh-cli`: generate **one** block with a `gh issue create` per task for the user to paste at once.
  Do not create one issue at a time with a confirmation for each.
- `mcp`: ask once whether you may create all of them, and create them in sequence without asking again.

Group small related tasks into a single issue.

Once created, write the issue number next to the task ID in `.spec/board.md` (`007-02 · #42`), so that the
local board, branch, commit and PR refer to the same thing.
