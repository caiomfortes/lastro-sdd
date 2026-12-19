# Mermaid — convenções

> Lido pelo `/docs` antes de gerar diagrama. Não entra no contexto automático.

Mermaid é texto dentro do markdown: versiona, gera diff, renderiza no GitHub e no VS Code
sem ferramenta externa. É o formato certo para diagrama que precisa acompanhar o código.

## Regra de tamanho

Um diagrama que não cabe numa tela não é diagrama, é mapa. Passou de ~15 caixas: quebre em
dois, ou suba um nível de abstração. Diagrama grande não é lido por ninguém.

## Contexto (C4 nível 1)

O sistema como uma caixa. Quem usa e com quem conversa. Um por projeto.

```mermaid
flowchart TB
    cliente["Cliente<br/>agenda consultas"]
    admin["Recepção<br/>gerencia agenda"]
    sistema["Sistema de Agendamentos"]
    email["Serviço de e-mail<br/>externo"]
    pagto["Gateway de pagamento<br/>externo"]

    cliente --> sistema
    admin --> sistema
    sistema --> email
    sistema --> pagto
```

## Contêineres (C4 nível 2)

Apps, serviços, bancos e filas. Um por projeto. **Não desça para componentes (nível 3)** —
desatualiza antes de ser útil.

```mermaid
flowchart TB
    subgraph sistema["Sistema de Agendamentos"]
        web["Web app<br/>React"]
        api["API<br/>Django"]
        db[("PostgreSQL")]
        fila["Fila de jobs<br/>Celery"]
    end
    usuario["Usuário"] --> web
    web -->|HTTPS/JSON| api
    api --> db
    api --> fila
    fila --> db
```

## Entidade-relacionamento

Gerado do código (migrations, modelos, schema), não do `domain.md`.

```mermaid
erDiagram
    CLIENTE ||--o{ AGENDAMENTO : "possui"
    AGENDAMENTO }o--|| PROFISSIONAL : "atendido por"
    AGENDAMENTO ||--o| PAGAMENTO : "gera"
    CLIENTE {
        uuid id
        string email
        datetime criado_em
    }
```

Cardinalidade: `||` exatamente um · `o|` zero ou um · `}o` zero ou muitos · `}|` um ou muitos.

## Sequência

Só com **três ou mais participantes**. Com dois, uma frase explica melhor.

```mermaid
sequenceDiagram
    actor U as Usuário
    participant A as API
    participant F as Fila
    participant S as Storage

    U->>A: POST /exportacoes
    A->>F: enfileira job
    A-->>U: 202 + id
    F->>S: grava CSV
    U->>A: GET /exportacoes/{id}
    A-->>U: 200 + URL temporária
```

## Máquina de estados

O único que vale desenhar **antes** de implementar: aí é ferramenta de projeto, não
documentação. Cada transição vira um teste.

```mermaid
stateDiagram-v2
    [*] --> Solicitada
    Solicitada --> Processando: job inicia
    Processando --> Pronta: CSV gravado
    Processando --> Falhou: erro
    Pronta --> Expirada: após 15 min
    Falhou --> [*]
    Expirada --> [*]
```

## Cuidados

- **Acentos e caracteres especiais** em rótulo: use aspas. `A["Não confirmado"]`.
- **Quebra de linha** dentro da caixa: `<br/>`.
- **Não use cor** para carregar significado sozinha — quem enxerga em preto e branco perde
  a informação. Cor complementa o rótulo, nunca o substitui.
- **Um assunto por diagrama.** Misturar fluxo de dados com hierarquia de classes gera um
  desenho que não responde nenhuma das duas perguntas.
