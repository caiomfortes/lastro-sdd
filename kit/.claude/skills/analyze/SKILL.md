---
name: analyze
description: "Consistency gate of the active feature: checks whether spec, plan and tasks agree and whether the requirements are testable, before implementation. Use at the end of /plan or when the spec changes."
argument-hint: "[NNN]"
model: opus
allowed-tools: Read, Glob, Grep, Bash(grep *), Bash(ls *), Bash(./scripts/req-trace.sh *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /analyze

Gate between planning and implementation. Runs after `/plan` and before the first `/task` of the feature.

**Read only.** You report and propose; you fix nothing without the user's order.

## 1. Load only the active feature

`.spec/product.md`, `.spec/constitution.md` and the three files in `.spec/features/NNN-*/`:
`spec.md`, `plan.md`, `tasks.md`.

Nothing else. Do not open code, other features or the archive. This tests the coherence between documents; it
is not a project audit.

If the feature has no `plan.md` or `tasks.md`, stop and say which one is missing. The exception is the **quick mode**: `spec.md` has the table of
tasks, and the other two do not exist. Then read the tasks there, skip C, and in I check that the verification column names the test level.
More than five requirements, an architecture decision, payment, login, permission or personal data `BLOCKS`: it is a case for the full flow.

## 2. The nine checks

Do all nine, in order. Each one has an objective answer.

**A. Every REQ became a task.**
For each `REQ-NNN` in `spec.md`, is there at least one task in `tasks.md` that cites it? An orphan REQ is a
requirement nobody will implement.

**B. Every task cites a REQ.**
A task without a REQ is either work nobody asked for, or a requirement left out of the spec. Both need a
decision from the user. Say which one you think it is.

**C. Every component of the plan appears in a task.**
A component that was planned and not turned into a task becomes a silent gap.

**D. Nothing violates the constitution.**
Only **explicit** contradictions, not interpretation. If the constitution says "no external state library" and
the plan includes Redux, it is a finding. If the constitution mentions simplicity and the plan looks complex,
that is an opinion: do not report it.

**E. Verifiable requirements.**
Every REQ has its verification column filled in, and it names a test, not an intention. "Test manually" and
"check that it works" are not verification.

**F. Coherence with the product.**
Does the feature contradict the "out of scope" of `product.md`? Does the plan respect all global `NFR-G-`
items? Does the feature declare its journey and actor at the top of `spec.md`?

**G. Open decisions.**
```
grep -rnE "PENDING DECISION|DECISÃO PENDENTE|NEEDS CLARIFICATION|TODO|TBD" .spec/features/NNN-*/
```
A marked and unresolved gap blocks implementation. List each one with file and line.

**H. Vague language.** Use the line of the project language:
```
grep -niE "fast|slow|quick|adequate|appropriate|intuitive|friendly|robust|scalable|secure|efficient|easy|etc\.|and/or|when possible|if necessary|normally" .spec/features/NNN-*/spec.md
grep -niE "rápid|lent|adequad|intuitiv|amigável|robust|escalável|seguro|eficiente|fácil|etc\.|e/ou|quando possível|se necessário|normalmente" .spec/features/NNN-*/spec.md
```
Each occurrence inside a REQ or NFR is a requirement that does not fail in an observable way. "Fast" becomes
"up to 2s at p95"; "secure" becomes the concrete rule. An occurrence outside a requirement is not a finding.

**I. The test strategy covers everything.**
Does every REQ and NFR appear in the "Test strategy" section of `plan.md`, with a level (unit, integration or
end to end)? Does every acceptance scenario have a destination, either an automated test or a declared manual
script?

If the feature already has code, also run `./scripts/req-trace.sh NNN` and attach the result line.

## 3. Report

```
## Analysis — Feature NNN [name]

| Check | Result |
|---|---|
| A · REQs covered by tasks | 12/12 |
| B · Tasks with REQ | 7/8 |
| C · Components with tasks | 4/4 |
| D · Constitution | ok |
| E · Verifiable requirements | 11/12 |
| F · Coherence with the product | ok |
| G · Open decisions | 2 |
| H · Vague language | 1 |
| I · Test strategy | 11/12 |

### Findings

#### [BLOCKS|WARNS] short title
- Where: file:line
- What:
- Suggestion:

## Verdict
[Ready for /task] or [N blockers]
```

Use `BLOCKS` for an orphan REQ, violation of the constitution, global NFR ignored by the plan, contradiction with
the product scope, unresolved pending decision, and vague language inside an NFR. Use `WARNS` for the rest.

## 4. Finish

If there are blockers, propose the fix and ask whether it can be applied. Fixing means editing `spec.md`,
`plan.md` or `tasks.md`, which this command does not do: the user runs `/spec` or `/plan` again, or authorizes
the specific edit.

If it is clean, say so in one line and point to `/task`.

## False alarms

Do not invent findings to look useful. If the nine checks pass, write that they passed. An empty report is a good
report.
