---
name: plan
description: Plano técnico, estratégia de teste e tasks da feature ativa.
argument-hint: "[NNN]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(gh issue list *)
---

# /plan

## 1. Leia o mínimo

`.spec/product.md`, `.spec/constitution.md`, `.spec/domain.md` e
`.spec/features/NNN-*/spec.md`. Nada além disso por enquanto.

Os `NFR-G-` do produto valem para esta feature mesmo sem aparecer no spec dela. Verifique
se o plano os respeita — restrição global esquecida no plano é retrabalho garantido.

Se precisar entender código existente, **delegue ao subagente `explorer`** com uma
pergunta específica. Não varra o repositório na sessão principal.

## 2. Pense antes de escrever

Apresente em texto corrido: componentes, dependências entre eles, contratos que outras
partes vão consumir, riscos, ordem sugerida e por quê. Pergunte se faz sentido.
Aguarde aprovação antes de gravar qualquer arquivo.

## 3. Estratégia de teste

Antes de quebrar em tasks, decida **em que nível** cada requisito é provado, e escreva na
seção "Estratégia de teste" do `plan.md`:

| Nível | Prova | Use para |
|---|---|---|
| Unidade | uma regra isolada, rápido | regra de negócio, cálculo, validação |
| Integração | partes reais conversando (banco, API, fila) | contrato, persistência, autorização |
| Ponta a ponta | o cenário de aceite inteiro | os `CA-` do spec que tocam dinheiro, login ou o caminho principal |

Regra prática: o máximo em unidade, o necessário em integração, poucos ponta a ponta.
Autorização (o usuário A não lê o dado de B) é sempre integração: em unidade ela passa
com mock e falha em produção.

Requisito de segurança tem teste definido aqui, como os demais: use a coluna "Teste" do arquivo
da área em `.claude/skills/security/references/controles/`. O que só se confirma com a aplicação
no ar (HTTPS, cabeçalhos, TLS) vai como `http-check` na coluna Observação.

Se a feature expõe API ou evento consumido por outra parte, escreva o contrato em
`.spec/features/NNN-*/contracts/` (OpenAPI, JSON Schema, ou um `.md` com exemplos de
requisição e resposta) e planeje um teste de contrato. Contrato escrito é o que permite
dividir trabalho entre dois agentes sem quebrar a fronteira.

## 4. Grave

- `plan.md` da feature — abordagem, componentes, contratos, estratégia de teste, riscos, ordem.
- `tasks.md` da feature — cada task com ID, REQs cobertos, dependências, e se é paralelizável.

Regras de granularidade: uma task cabe numa sessão; infra antes de feature; toda task
cita pelo menos um REQ. Se uma task não cita nenhum, o spec está incompleto — volte ao `/spec`.

Marque `sim` na coluna **Paralela** só quando a task não edita nenhum arquivo que outra
task pendente edita e não depende de contrato ainda não escrito. É o que o `/handoff` usa
para saber o que pode ir para outro agente ao mesmo tempo.

## 5. Decisões estruturais

Ao desenhar, marque as decisões que atendem às **três** condições de ADR: difícil de
reverter, teve alternativa séria descartada, e restringe decisões futuras. Registre na
tabela do `plan.md`.

Se houver alguma, diga ao usuário quantas e sugira `/adr` para registrá-las. **Sugira uma
vez.** Se ele não quiser, siga sem insistir — ADR demais é tão ruim quanto nenhum, porque
ninguém lê vinte arquivos.

Requisito não funcional é a origem mais comum de decisão estrutural. Se o spec tem `NFR`,
verifique se o plano responde a cada um, e se a resposta foi uma escolha entre alternativas.

## 6. Consistência

Invoque a skill `analyze` e reporte o resultado. Ele confere se todo REQ e NFR virou task, se toda
task cita requisito, e se algo contradiz a constituição.

Se houver bloqueio, resolva antes de mandar o usuário para o `/task`.

## 7. Board e GitHub

Adicione as tasks prontas em `.spec/board.md`.

GitHub (ver `.spec/profile.md`):
- `off` — pare aqui.
- `gh-cli` — gere **um** bloco `gh issue create` por task para o usuário colar de uma vez.
  Não crie uma issue por vez com confirmação a cada uma: isso multiplica turnos.
- `mcp` — pergunte uma vez se pode criar todas, e crie em sequência sem reperguntar.

Agrupe tasks pequenas e afins numa issue só. Não crie enxame de issues.

Depois de criadas, anote o número da issue ao lado do ID da task em `.spec/board.md`
(`007-02 · #42`). É o que faz board local, branch, commit e PR falarem a mesma língua.
