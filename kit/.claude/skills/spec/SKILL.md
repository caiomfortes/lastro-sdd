---
name: spec
description: Creates or revises the spec of ONE feature, with EARS requirements, IDs and acceptance scenarios.
argument-hint: "[--quick] [feature description]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Write, Edit, Glob, Grep
---

# /spec

> **Model.** The header covers only the first answer; the rest of the conversation runs on the session's model.
> In your first message, say once: if the session is not on Opus, type `/model opus` before answering.
> Do not run this command in plan mode: it needs to write files.

**Quick mode.** If the user typed `--quick` or asked for the quick mode (`modo rápido`), read
`.claude/skills/spec/references/quick.md` and follow only it. The rest of this file, including the note above, does not apply.

Work on **one feature at a time**. A spec of the whole project in a single file is the main
cause of context cost in a large application.

## 1. Locate

Read `.spec/features/README.md` (index). If the feature already exists, open only its folder.
If not, create `.spec/features/NNN-short-name/` by copying `_template/`.

Fill in the context lines at the top of `spec.md`: journey, actor and dependencies.

On the first feature of the project, fill in `.spec/constitution.md` first: principles and
constraints that apply to the whole project. Keep it short: 30 lines.

## 2. Check the reference material

List `references/` (file names only; older projects use `referencias/`). If there is material that
seems related to the feature, such as a wireframe, business rule or sample payload, ask the user
whether to use it before opening it. Reference material is expensive: open only what is cited.

## 3. Interview

Read `.spec/product.md` and `.spec/domain.md` before asking. The product document tells you which
journey this feature belongs to, which actor it serves and what is out of scope. Do not ask what is
already written there.

If the feature seems to contradict the product scope, **say so before continuing**. Either the
scope changed (and `product.md` must be updated), or the feature should not exist. Both need a
decision from the user. Use the terms that already exist there: naming the same thing in two ways
in different features creates confusion.

One round of questions, grouped. Focus on expected behavior, edge cases, what is out of scope, and
what already exists that this touches.

When something is ambiguous, do not choose on your own. Ask, and mark the gap as
`[PENDING DECISION]` in the spec until it is resolved.

### Deep mode (only if the user asks, or if the domain is new)

When the project is starting or the feature enters unknown ground, offer a deeper interview before
the requirements. **Offer it once; if refused, move on.**

Lead with questions, one step at a time:

1. **Actors:** who interacts with this? Include systems, not only people.
2. **Events:** what relevant things happen, in order, from start to finish?
3. **Commands:** who triggers each event, and what must be true before it?
4. **Consequences:** what changes in the system after each event?
5. **What goes wrong:** at each step, what can fail and what should the response be?

Step 5 yields the most: an edge case found here costs a sentence; found during implementation, it
costs a task.

At the end, the new terms go to `.spec/domain.md`.

## 4. Non-functional requirements: always ask

Before writing the requirements, ask this question once, as a block:

> Does this feature have constraints on **response time**, **data volume**, **concurrent use**,
> **availability**, **compliance** (GDPR, LGPD, retention), **accessibility** or **observability**?
> If none applies, answer "none" and I will move on.

Accept "none" without insisting. Most features have no non-functional constraint of their own.

The `NFR-G-` items in `product.md` already apply here and **must not be repeated**. List only what is
specific to this feature.

Whatever applies becomes `NFR-00x` in EARS, with verification, like any requirement. A
non-functional requirement without a number cannot be verified: "fast" cannot; "up to 30s for
100,000 records" can.

## 5. Write the requirements in EARS

Each requirement gets an ID (`REQ-001`, sequential within the feature) and a verification column
saying how to prove it is met. If it cannot be verified, rewrite it or remove it.

Use the keywords of the project language: WHEN … THE SYSTEM SHALL … (`en`), or
QUANDO … O SISTEMA DEVE … (`pt-BR`).

Outside this file the requirement is cited with the feature: `F007-REQ-001`. This full ID is what the
test cites and what `./scripts/req-trace.sh` looks for.

## 5a. Feature security

Identify the areas touched (AUTH, ACC, API, WEB, NET, DATA, INT; see
`.claude/skills/security/references/controls/README.md`) and read `.spec/security.md`. Open only the
files of the areas touched.

Turn into REQs what depends on a decision of this feature: who can see and change, the request limit,
what happens on refusal, which data must not appear in the response or the log. Cite the control in
the verification (`ACC-01`). Do not copy the whole standard into the spec: the rest is checked by
`/review --deep`.

For a feature with payment, login or personal data, also ask how someone would abuse it, and record
the answers as edge cases.

## 5b. Write the acceptance scenarios

Two to five scenarios in **Given / When / Then** format, following the user's path end to end: the
main one and the most likely deviations. Each scenario cites the REQs it exercises.

```
AC-01 — Small export (REQ-001, REQ-003)
  Given a receptionist with 50 appointments in the month
  When they request the March export
  Then they receive a CSV with 50 rows and the columns of REQ-003
```

A single REQ proves a part; a scenario proves that the parts work together. The scenarios are the
manual test script of the PR and, if `plan.md` asks for it, become end-to-end tests. Projects in
Portuguese may use `CA-` instead of `AC-`.

## 6. Update the domain

New terms introduced by the feature go into `.spec/domain.md`: glossary, entities and cross-cutting
rules, if any. Only what belongs to the domain, not technical details.

If a new term is a synonym of an existing one, choose one and record the other in the table of
forbidden terms.

## 7. Present and stop

Show the requirements table, the acceptance scenarios and the out-of-scope list.
Wait for approval.

If any `[PENDING DECISION]` is left, or if the feature touches money, permission or personal data,
offer the `clarify` skill once, before `/plan`, and invoke it if the user accepts.
Update the index in `.spec/features/README.md`, in the group of the right journey. Do not generate code here.
