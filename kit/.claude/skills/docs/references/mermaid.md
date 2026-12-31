# Mermaid: conventions

> Read by the `docs` skill before generating a diagram. Not loaded automatically.

Mermaid is text inside Markdown: it is versioned, produces a diff and renders on GitHub and in VS Code without an external tool. Write the labels in the project language.

## Size

If it has more than about 15 boxes, split it in two or go up one level of abstraction.

## Context (C4 level 1)

The system as one box. Who uses it and what it talks to. One per project.

```mermaid
flowchart TB
    customer["Customer<br/>books appointments"]
    admin["Front desk<br/>manages the calendar"]
    system["Appointment system"]
    email["Email service<br/>external"]
    payment["Payment gateway<br/>external"]

    customer --> system
    admin --> system
    system --> email
    system --> payment
```

## Containers (C4 level 2)

Apps, services, databases and queues. One per project. **Do not go down to components (level 3).**

```mermaid
flowchart TB
    subgraph system["Appointment system"]
        web["Web app<br/>React"]
        api["API<br/>Django"]
        db[("PostgreSQL")]
        queue["Job queue<br/>Celery"]
    end
    user["User"] --> web
    web -->|HTTPS/JSON| api
    api --> db
    api --> queue
    queue --> db
```

## Entity-relationship

Generated from the code (migrations, models, schema), not from `domain.md`.

```mermaid
erDiagram
    CUSTOMER ||--o{ APPOINTMENT : "has"
    APPOINTMENT }o--|| PROFESSIONAL : "attended by"
    APPOINTMENT ||--o| PAYMENT : "generates"
    CUSTOMER {
        uuid id
        string email
        datetime created_at
    }
```

Cardinality: `||` exactly one · `o|` zero or one · `}o` zero or many · `}|` one or many.

## Sequence

Only with **three or more participants**. With two, a sentence explains it better.

```mermaid
sequenceDiagram
    actor U as User
    participant A as API
    participant Q as Queue
    participant S as Storage

    U->>A: POST /exports
    A->>Q: enqueue job
    A-->>U: 202 + id
    Q->>S: write CSV
    U->>A: GET /exports/{id}
    A-->>U: 200 + temporary URL
```

## State machine

The only one worth drawing **before** implementing. Each transition becomes a test.

```mermaid
stateDiagram-v2
    [*] --> Requested
    Requested --> Processing: job starts
    Processing --> Ready: CSV written
    Processing --> Failed: error
    Ready --> Expired: after 15 min
    Failed --> [*]
    Expired --> [*]
```

## Notes

- **Accents and special characters** in a label: use quotes. `A["Not confirmed"]`.
- **Line break** inside the box: `<br/>`.
- **Do not use color** alone to carry meaning. Color complements the label.
- **One subject per diagram.**
