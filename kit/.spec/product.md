# Product

> **The document that answers "what is this?".** Written in prose, for people.
> Loaded in `/spec` and `/plan`, never in every session.
>
> **Boundary question:** *does this change when I add a feature?*
> If it does, it belongs to the feature. If not, it belongs to the product.
> A behavior requirement (`REQ-`) **never** goes here: it lives in the feature's spec.
>
> Reference limit: 200 lines. Going over is not an error; it usually means that something from a
> feature leaked into this file.

## The problem

_(One or two paragraphs. What is bad today, for whom, and why. Do not mention the solution yet.)_

—

## The solution, in general terms

_(What the system does, in the user's language. No technology, no architecture.)_

—

## For whom

_(Describe each actor: who they are, what they want, and what they should never be able to do.
The last part becomes an authorization rule later.)_

**[Actor]** — —

## Main journeys

> The user's complete path, across several features.

**[Journey name]** — _(two or three sentences describing the path, citing the features it crosses:
`003-signup` → `005-calendar` → `007-payment`)_

## Out of scope

> What we decided **not** to do, and why.

- —

## Product constraints

> Deadline, budget, audience, device, language, compliance. Technical constraints live in
> `constitution.md`.

- —

## Global non-functional requirements

> They apply to **all** features. A feature inherits these and lists only what is specific to it.

| ID | Requirement | Verification |
|---|---|---|
| NFR-G-001 | — | — |

## How we will know it worked

_(What must be true for this to have been worth it. It may or may not be a number.)_

—
