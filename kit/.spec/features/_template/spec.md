# Feature NNN — [name]

> **Context:** part of the journey "[journey name]" — see `.spec/product.md`.
> **Serves the actor:** [actor]. **Depends on:** [IDs, or "none"].

> WHAT and WHY. No technology choices here: those go in `plan.md`.
> Suggested limit: 120 lines. A larger feature should be split in two.

## Goal

_(one sentence: which user problem this solves)_

## Out of scope

- —

## Requirements (EARS)

> Each requirement is testable and has a stable ID, cited by tasks, tests and commits.
>
> Patterns:
> - Ubiquitous: `THE SYSTEM SHALL <behavior>`
> - Event: `WHEN <trigger>, THE SYSTEM SHALL <behavior>`
> - State: `WHILE <state>, THE SYSTEM SHALL <behavior>`
> - Optional: `WHERE <condition>, THE SYSTEM SHALL <behavior>`
> - Unwanted: `IF <error>, THEN THE SYSTEM SHALL <handling>`

| ID | Requirement | Verification |
|---|---|---|
| REQ-001 | — | test `—` |

## Non-functional requirements (EARS, prefix NFR)

> Always asked in `/spec`. **"None" is a legitimate and common answer.**
>
> The `NFR-G-` items in `.spec/product.md` already apply here and **must not be repeated**. List only
> what is specific to this feature.
>
> Categories to consider: response time · data volume · concurrent use · availability · compliance
> (GDPR, LGPD, retention) · accessibility · observability · cost.

| ID | Requirement | Verification |
|---|---|---|
| NFR-001 | THE SYSTEM SHALL complete the export in up to 30s for 100,000 records | load test `—` |

_(If none applies, write "None" and delete the table.)_

## Security

> Areas touched: AUTH login · ACC permission · API routes · WEB browser · NET server · DATA sensitive
> data · INT integration. For each one, write as a REQ the behavior that **this** feature needs, and cite
> the control in the verification. "None" is a valid answer.

| ID | Requirement | Verification |
|---|---|---|
| REQ-— | IF the order belongs to another user, THEN THE SYSTEM SHALL respond 404 | integration test (ACC-01) |

## Edge cases

| ID | Situation | Expected behavior |
|---|---|---|
| REQ-— | — | — |

## Acceptance scenarios

> Given / When / Then, end to end. Two to five. Each one cites the REQs it exercises.
> They become the manual test script of the PR and, if `plan.md` asks for it, end-to-end tests.

**AC-01 — [short name]** (REQ-001)
- Given —
- When —
- Then —

## Clarifications

> Filled in by the `clarify` skill. One line per decision: date · question → answer (REQ affected).

- —

## Acceptance

The feature is ready when every REQ **and NFR** above has a green test citing the full ID
(`F{NNN}-REQ-001`), `./scripts/req-trace.sh NNN` shows no `MISSING`, and `./scripts/verify.sh` passes.
