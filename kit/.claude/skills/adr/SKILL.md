---
name: adr
description: Records an architecture decision (ADR) with rejected alternatives. Use when the user accepts it in /plan or /task, or asks for it.
argument-hint: "[decision]"
user-invocable: false
model: inherit
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *), Bash(git log *)
---

# /adr

Write files only if the user asked for this or accepted your offer.

Records an **architecture decision** (context, alternatives considered, choice and consequences) in
`docs/adr/NNNN-title.md`.

**The code records what was chosen, never what was rejected.** Two years later, someone looking at an odd
coupling cannot know whether it was carelessness or whether the obvious alternatives were evaluated and failed.
That information has to be captured at the moment of the decision.

## When it is worth it

A decision is structural when it meets the **three** conditions:

1. **Hard to revert:** changing it later costs days, not minutes.
2. **Had a serious alternative that was rejected:** there was another defensible path.
3. **Constrains future decisions:** other choices now depend on this one.

If one of the three is missing, it is not an ADR. Naming a variable, adopting the pattern the framework already
imposes or using the library the whole project already uses: none of these is an ADR.

## Flow

### 1. Find out the decision

If the user did not say which decision, ask. If it came from your suggestion in `/plan` or
`/task`, you already know.

Confirm the three conditions before writing. If any fails, say so and propose recording one line in
`.spec/archive/decisions.md` instead.

### 2. Interview

Ask, in one round:

1. What problem forced this decision?
2. What other paths did you consider? Why did you reject each one?
3. What does this choice make harder from now on?

The third is the most important and the least answered. Insist once.

### 3. Write

Sequential four-digit number, from the highest one in `docs/adr/`. Use `docs/adr/TEMPLATE.md`.

- **Include the bad consequences.** An ADR that lists only benefits is not a record.
- **Give the real reason for rejecting each alternative.** "I did not like it" is not enough; "it would require
  keeping two databases in sync" is.
- Short text. One page.

### 4. Link it

Cite the feature and the REQs or NFRs affected. If the decision came from a non-functional requirement, say which.

Add a line to the index `docs/adr/README.md`.

## Changing your mind later

An ADR is not deleted or edited. Mark it as `Superseded by NNNN` and write a new one.

## Cost

`docs/adr/` is **never** loaded automatically. It is read only when someone cites an ADR by path, or when the `docs` skill
builds the architecture document.
