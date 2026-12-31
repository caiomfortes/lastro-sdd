# Feature NNN — [nome]

> **Contexto:** parte da jornada "[nome da jornada]" — ver `.spec/product.md`.
> **Serve ao ator:** [ator]. **Depende de:** [IDs, ou "nenhuma"].
>
> Estas duas linhas respondem "essa feature é do quê?" no lugar onde a pergunta aparece:
> ao abrir o arquivo. Preencha sempre.

> O QUE e POR QUÊ. Nada de escolha de tecnologia aqui — isso é o `plan.md`.
> Teto sugerido: 120 linhas. Feature maior que isso deve ser quebrada em duas.

## Objetivo

_(uma frase: que problema do usuário isso resolve)_

## Fora de escopo

- —

## Requisitos (EARS)

> Formato EARS — cada requisito é testável e tem ID estável.
> Os IDs são citados por tasks, testes e commits. É isso que permite carregar
> um recorte do spec em vez do spec inteiro.
>
> Padrões:
> - Ubíquo: `O SISTEMA DEVE <comportamento>`
> - Evento: `QUANDO <gatilho>, O SISTEMA DEVE <comportamento>`
> - Estado: `ENQUANTO <estado>, O SISTEMA DEVE <comportamento>`
> - Opcional: `SE <condição>, ENTÃO O SISTEMA DEVE <comportamento>`
> - Indesejado: `SE <erro>, ENTÃO O SISTEMA DEVE <tratamento>`

| ID | Requisito | Verificação |
|---|---|---|
| REQ-001 | — | teste `—` |

## Requisitos não funcionais (EARS, prefixo NFR)

> Perguntados sempre no `/spec`. **"Nenhum" é resposta legítima e comum** — a maioria das
> features não tem restrição não funcional própria.
>
> Os `NFR-G-` de `.spec/product.md` valem aqui automaticamente e **não devem ser
> repetidos**. Liste apenas o que é específico desta feature.
>
> Existem aqui por um motivo técnico, não burocrático: requisito não funcional **não vira
> código**. Olhando o sistema pronto, ninguém consegue dizer se ele foi projetado para 100
> ou para 100 mil usuários. Descobrir isso depois não é acrescentar uma linha, é reescrever.
>
> Categorias a considerar: tempo de resposta · volume de dados · uso simultâneo ·
> disponibilidade · conformidade (LGPD, retenção) · acessibilidade · observabilidade · custo.

| ID | Requisito | Verificação |
|---|---|---|
| NFR-001 | O SISTEMA DEVE responder à exportação em até 30s para 100 mil registros | teste de carga `—` |

_(Se nenhum se aplica, escreva "Nenhum" e apague a tabela.)_

## Segurança

> Áreas tocadas: AUTH login · ACC permissão · API rotas · WEB navegador · NET servidor ·
> DATA dado sensível · INT integração. Para cada uma, escreva como REQ o comportamento que
> **esta** feature precisa ter, e cite o controle na verificação. "Nenhuma" é resposta válida.

| ID | Requisito | Verificação |
|---|---|---|
| REQ-— | SE o pedido é de outro usuário, ENTÃO O SISTEMA DEVE responder 404 | teste de integração (ACC-01) |

## Casos de borda

| ID | Situação | Comportamento esperado |
|---|---|---|
| REQ-— | — | — |

## Cenários de aceite

> Dado / Quando / Então, de ponta a ponta. Dois a cinco. Cada um cita os REQs que exercita.
> Viram o roteiro manual do PR e, se o `plan.md` pedir, testes ponta a ponta.

**CA-01 — [nome curto]** (REQ-001)
- Dado —
- Quando —
- Então —

## Esclarecimentos

> Preenchido pela skill `clarify`. Uma linha por decisão: data · pergunta → resposta (REQ afetado).

- —

## Aceite

A feature está pronta quando todo REQ **e NFR** acima tem teste verde citando o ID
completo (`F{NNN}-REQ-001`), `./scripts/req-trace.sh NNN` não mostra `FALTA`, e
`./scripts/verify.sh` passa.
