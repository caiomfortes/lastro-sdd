# Feature NNN — [name]

> **Quick mode:** requirements and tasks in this file, one approval. There is no `plan.md` or `tasks.md`.
> **Context:** part of the journey "[journey name]" — see `.spec/product.md`.
> **Serves the actor:** [actor]. **Depends on:** [IDs, or "none"].
> **Approved on:** —

## Goal

_(one sentence: which user problem this solves)_

## Out of scope

- —

## Requirements (EARS)

> At most five, counting edge cases and non-functional ones (`NFR-001`). More than that, or anything with payment, login, permission or
> personal data, is the full flow. The verification names the test and its level.

| ID | Requirement | Verification |
|---|---|---|
| REQ-001 | — | unit test `—` |

## Decisions

> What the request did not say and was chosen here. Approved together with the rest.

- —

## Tasks

| ID | Task | REQs | Depends on | Parallel | Status |
|---|---|---|---|---|---|
| NNN-01 | — | REQ-001 | — | no | pending |

Status: `pending` · `in progress` · `in review` · `done`

## Acceptance

Every requirement above has a green test citing the full ID (`F{NNN}-REQ-001`), `./scripts/req-trace.sh NNN` shows no
`MISSING`, `./scripts/verify.sh` passes and the review was done.
