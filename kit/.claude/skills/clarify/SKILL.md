---
name: clarify
description: Resolves ambiguities in the spec of the active feature with up to five questions. Use when the user accepts it at the end of /spec or asks for it.
argument-hint: "[NNN]"
user-invocable: false
model: opus
allowed-tools: Read, Edit, Glob, Grep
---

# /clarify

> **Model.** The header covers only the first answer; the rest of the conversation runs on the session's model.
> In your first message, say once: if the session is not on Opus, type `/model opus` before answering.
> Do not run this command in plan mode: it needs to write files.

Runs **between `/spec` and `/plan`**. `/spec` interviews about what the user knows they want;
this skill looks for what **nobody thought of saying** and that `/plan` will have to decide anyway.
Decided here, it costs an answer. Decided by the agent in the middle of `/task`, it becomes a silent
assumption.

Optional. Use it when a `[PENDING DECISION]` is left, or when the feature touches money, permission or
personal data.

Edit only `spec.md` and `domain.md`, and only after the user answers.

## 1. Read

`.spec/features/NNN-*/spec.md`, `.spec/product.md` and `.spec/domain.md`. Nothing else.

## 2. Go through the categories

For each category, classify the spec as **clear**, **partial** or **missing**:

| Category | Question that reveals the gap |
|---|---|
| Scope | what is explicitly left out? is there a generic verb ("manage", "handle")? |
| Actors and permission | who can do this? who **cannot**? what about the owner of the data? |
| Data | which fields, limits, format, uniqueness? what happens to the data later (retention, deletion)? |
| States | does the object change state? which transitions are forbidden? |
| Errors and edges | empty, duplicate, huge, concurrent or out-of-order input? external dependency down? |
| Non-functional | is there a number for time, volume, availability? "fast" without a number? |
| Integration | which external system? what happens if it fails or is slow? |
| Terminology | is a term missing from `domain.md`, or a synonym of one that is there? |
| Acceptance | do the acceptance scenarios cover the main path and the most likely deviations? |

## 3. Choose at most five questions

From the partial and missing gaps, keep those that **would change the architecture, the data model or a
test**. Drop implementation details and matters of taste.

Five is the limit, not the target. If only one matters, ask one.

## 4. Ask one at a time

Each question has short options and your recommendation, with the reason:

```
Q2/4 — Export of a month with no appointments

  A) CSV file with the header only   ← recommended: the consumer needs no special case
  B) Error 404 "nothing to export"
  C) Other (say which)
```

Wait for the answer before the next one. One answer may change the following question.

## 5. Save right away

After **each** answer:

1. Add a line to the "Clarifications" section of `spec.md`:
   `- 2026-03-14 · Empty month → CSV with header only (REQ-007)`
2. Apply the decision where it belongs: new REQ, rewritten REQ, edge case, acceptance scenario, or term
   in `domain.md`. Remove the matching `[PENDING DECISION]`.

Saving after each answer prevents an interrupted session from losing decisions.

## 6. Close

Show the category table (category → clear/partial/missing) after the answers, and say whether you
recommend moving on to `/plan` or whether something still missing justifies another round.
