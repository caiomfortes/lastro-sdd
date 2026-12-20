# references/

Reference material for the project. **Nothing here is read automatically.** `/spec` lists the file names and
asks before opening any of them, because images and long documents are expensive in the context.

```
references/
├── design/      wireframes, screenshots, mockups
├── docs/        business rules, contracts, specifications received
└── examples/    JSON files, API payloads, data structures
```

## How to use

Reference explicitly with `@`:

```
@references/design/export-screen.png implement this screen
@references/docs/billing-rules.md use these rules in /spec
```

Images can also be pasted or dragged into the chat.

Convert PDFs first; a raw PDF is expensive to read:

```bash
pdftotext document.pdf references/docs/document.txt
```

## Conventions

- Names in kebab-case: `signup-screen.png`, `payment-rules.md`
- One subject per file. Split long documents by section.
