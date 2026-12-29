# Feature NNN — [nome]

> **Modo rápido:** requisitos e tarefas neste arquivo, uma só aprovação. Não há `plan.md` nem `tasks.md`.
> **Contexto:** parte da jornada "[nome da jornada]" — ver `.spec/product.md`.
> **Serve ao ator:** [ator]. **Depende de:** [IDs, ou "nenhuma"].
> **Aprovado em:** —

## Objetivo

_(uma frase: que problema do usuário isso resolve)_

## Fora de escopo

- —

## Requisitos (EARS)

> No máximo cinco, contando casos de borda e não funcionais (`NFR-001`). Acima disso, ou com pagamento, login, permissão ou dado
> pessoal, use o fluxo completo. A verificação diz o teste e o nível dele.

| ID | Requisito | Verificação |
|---|---|---|
| REQ-001 | — | teste de unidade `—` |

## Decisões

> O que o pedido não dizia e foi escolhido aqui. Aprovadas junto com o resto.

- —

## Tarefas

| ID | Task | REQs | Depende de | Paralela | Status |
|---|---|---|---|---|---|
| NNN-01 | — | REQ-001 | — | não | pendente |

Status: `pendente` · `em andamento` · `em revisão` · `concluída`

## Aceite

Cada requisito acima tem teste verde citando o ID completo (`F{NNN}-REQ-001`), `./scripts/req-trace.sh NNN` não mostra
`FALTA`, `./scripts/verify.sh` passa e a revisão foi feita.
