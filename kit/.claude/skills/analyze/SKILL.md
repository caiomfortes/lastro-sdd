---
name: analyze
description: "Portão de consistência da feature ativa: confere se spec, plano e tasks concordam e se os requisitos são testáveis, antes de implementar. Use ao final do /plan ou quando o spec mudar."
argument-hint: "[NNN]"
model: sonnet
allowed-tools: Read, Glob, Grep, Bash(grep *), Bash(ls *), Bash(./scripts/req-trace.sh *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /analyze

Portão entre o planejamento e a implementação. Roda depois do `/plan` e antes do primeiro
`/task` da feature. Encontra desalinhamento enquanto ele ainda é uma linha de texto, não
um dia de código escrito na direção errada.

**Somente leitura.** Você reporta e propõe; não corrige nada sem o usuário mandar.

## 1. Carregue apenas a feature ativa

`.spec/product.md`, `.spec/constitution.md` e os três arquivos de `.spec/features/NNN-*/`:
`spec.md`, `plan.md`, `tasks.md`.

Nada além disso. Não abra código, não abra outras features, não abra o archive. Este é um
teste de coerência entre documentos, não uma auditoria do projeto.

Se a feature não tem `plan.md` ou `tasks.md`, pare e diga qual falta.

## 2. As nove checagens

Faça as nove, na ordem. Cada uma tem uma resposta objetiva.

**A — Todo REQ virou task.**
Para cada `REQ-NNN` em `spec.md`, existe ao menos uma task em `tasks.md` que o cita?
REQ órfão significa requisito que ninguém vai implementar. É o achado mais comum e o
mais caro.

**B — Toda task cita REQ.**
Task sem REQ é uma de duas coisas: trabalho que ninguém pediu, ou requisito que ficou
de fora do spec. As duas exigem decisão do usuário, e são problemas diferentes — diga
qual você acha que é.

**C — Todo componente do plano aparece em alguma task.**
Componente planejado e não tasqueado vira lacuna silenciosa na implementação.

**D — Nada viola a constituição.**
Só contradição **explícita**, não interpretação. Se a constituição diz "sem biblioteca
externa de estado" e o plano prevê Redux, é achado. Se a constituição fala de
simplicidade e o plano parece complexo, isso é opinião — não reporte.

**E — Requisitos verificáveis.**
Todo REQ tem preenchida a coluna de verificação, e ela nomeia um teste, não uma
intenção. "testar manualmente" e "conferir se funciona" não são verificação.

**F — Coerência com o produto.**
A feature contradiz o "fora de escopo" do `product.md`? O plano respeita todos os
`NFR-G-` globais? A feature declara jornada e ator no topo do `spec.md`?
NFR global esquecido no plano é o achado mais caro desta lista, porque só aparece em
produção.

**G — Decisões em aberto.**
```
grep -rn "DECISÃO PENDENTE\|NEEDS CLARIFICATION\|TODO\|TBD" .spec/features/NNN-*/
```
Lacuna marcada e não resolvida bloqueia a implementação. Liste cada uma com o arquivo
e a linha.

**H — Linguagem vaga.**
```
grep -niE "rápid|lent|adequad|intuitiv|amigável|robust|escalável|seguro|eficiente|fácil|etc\.|e/ou|quando possível|se necessário|normalmente" .spec/features/NNN-*/spec.md
```
Cada ocorrência dentro de um REQ ou NFR é requisito que não falha de forma observável.
"Rápido" vira "em até 2s no p95"; "seguro" vira a regra concreta. Ocorrência fora de
requisito (no objetivo, num comentário) não é achado. Esta checagem testa o **texto** do
requisito, não o código — é o equivalente a um teste de unidade para o spec.

**I — Estratégia de teste cobre tudo.**
Todo REQ e NFR aparece na seção "Estratégia de teste" do `plan.md`, com um nível
(unidade, integração ou ponta a ponta)? Todo cenário de aceite (`CA-`) do spec tem destino
— teste automatizado ou roteiro manual declarado? Requisito sem nível de teste decidido é
requisito que vai ser testado do jeito mais fácil, não do jeito certo.

Se a feature já tem código, rode também `./scripts/req-trace.sh NNN` e anexe a linha de
resultado — mostra quais REQs ainda não têm teste citando o ID.

## 3. Relatório

```
## Análise — Feature NNN [nome]

| Checagem | Resultado |
|---|---|
| A · REQs cobertos por task | 12/12 |
| B · Tasks com REQ | 7/8 |
| C · Componentes tasqueados | 4/4 |
| D · Constituição | ok |
| E · Requisitos verificáveis | 11/12 |
| F · Coerência com o produto | ok |
| G · Decisões em aberto | 2 |
| H · Linguagem vaga | 1 |
| I · Estratégia de teste | 11/12 |

### Achados

#### [BLOQUEIA|AVISA] título curto
- Onde: arquivo:linha
- O quê:
- Sugestão:

## Veredito
[Pronto para /task] ou [N bloqueios]
```

Use `BLOQUEIA` para REQ órfão, violação de constituição, NFR global ignorado pelo plano,
contradição com o escopo do produto, decisão pendente não resolvida, e linguagem vaga
dentro de NFR —
implementar com qualquer um desses pendentes gera retrabalho garantido. `AVISA` para o
resto.

## 4. Encerre

Se houver bloqueios, proponha a correção e pergunte se pode aplicar. Corrigir é editar
`spec.md`, `plan.md` ou `tasks.md`, o que este comando não faz — o usuário roda `/spec` ou
`/plan` de novo, ou autoriza a edição pontual.

Se estiver limpo, diga em uma linha e siga para `/task`.

## Sobre falso alarme

Este comando existe para ser confiável, não para parecer útil. Achado inventado custa uma
rodada de discussão e ensina o usuário a ignorar o relatório inteiro.

Se as nove checagens passarem, escreva que passaram. Um relatório vazio é um bom
relatório.
