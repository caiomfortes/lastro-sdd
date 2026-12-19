---
name: docs
description: Gera documentação e diagramas para humanos, sob demanda.
argument-hint: "[readme|contexto|conteineres|er|sequencia|estados|--check]"
disable-model-invocation: true
model: sonnet
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *), Bash(git log *), Bash(git rev-parse *), Bash(find *)
---

# /docs

Gera documentação **para humanos**. Nada aqui roda sozinho e nada entra no contexto
automático — a IA já tem o spec, esses arquivos existem para pessoas.

Tudo que este comando produz é uma **projeção do que já existe** no código e no spec. Por
isso pode ser gerado quando alguém precisar, e regenerado quando envelhecer, em vez de
mantido à mão.

## Regra do carimbo

Todo arquivo gerado começa com:

```markdown
<!-- Gerado por /docs em 2026-09-08 · commit a3f9c21 · regenere com /docs -->
```

Documentação desatualizada sem aviso é pior que documentação nenhuma. Com a data e o
commit visíveis, quem lê decide se confia. Antes de regenerar, compare o commit do
cabeçalho com o atual e diga há quantos commits o arquivo ficou para trás.

## Modos

### `/docs` — documento de arquitetura

Gera ou atualiza `ARCHITECTURE.md` na raiz.

Não é diagrama. É o texto que responde a pergunta que ninguém documenta: **por onde
começar a ler este repositório.** Alguém novo passa de perdido a orientado em cinco
minutos, ou o documento falhou.

Leia: `.spec/product.md`, estrutura de diretórios, `.spec/features/README.md`,
`.spec/domain.md`, `.spec/constitution.md` e o índice de `docs/adr/`. Para entender o código, delegue ao
subagente `explorer` — não varra o repositório aqui.

Estrutura:

1. **O que é** — duas frases, resumidas de `.spec/product.md`. Não duplique o produto:
   aponte para ele.
2. **Como rodar** — os comandos, e `./scripts/verify.sh`
3. **Mapa do repositório** — o que mora em cada diretório e **por quê**
4. **Por onde começar a ler** — três a cinco arquivos, na ordem, com o motivo de cada um
5. **Conceitos do domínio** — os termos do glossário que aparecem no código
6. **Decisões que explicam o formato atual** — links para os ADRs, uma linha cada
7. **Onde as coisas ficam** — features em `.spec/features/`, decisões em `docs/adr/`

O item 4 é o que dá valor ao documento. Sem ele, é um índice.

### `/docs readme` — README do repositório

Gera ou atualiza o `README.md` da raiz a partir de `.spec/product.md`. É a primeira coisa
que alguém vê ao abrir o projeto no GitHub.

Reaproveite o produto, **não reescreva**: problema, o que faz, para quem. Acrescente o que
é de repositório e não de produto — como instalar, como rodar, como contribuir, licença.

Se já existir um `README.md` escrito à mão, **não sobrescreva**. Mostre o que você
acrescentaria e pergunte.

### `/docs contexto` — diagrama de contexto (C4 nível 1)

O sistema como uma caixa, com atores e sistemas externos ao redor. Um por projeto.
Salva em `docs/diagramas/contexto.md`.

### `/docs conteineres` — diagrama de contêineres (C4 nível 2)

Apps, serviços, bancos e filas, e o que fala com o quê. Um por projeto.

**Não gere o nível 3, de componentes.** Ele desatualiza antes de ser útil e ninguém
regenera. É o diagrama que mais dá trabalho e menos rende.

### `/docs er` — entidade-relacionamento

A partir das migrations, dos modelos ou do schema — do que existe no código, não do
`domain.md`, que é intencional e pode divergir. Se divergir, **aponte a divergência**:
costuma ser um dos dois desatualizado.

### `/docs sequencia [feature]` — diagrama de sequência

Só quando há três ou mais participantes trocando mensagens. Com dois, uma frase explica
melhor que um diagrama.

### `/docs estados [entidade]` — máquina de estados

O único diagrama que vale desenhar **antes** de implementar, porque aí ele é ferramenta de
projeto e não documentação. Cada transição vira um teste, um a um.

### `/docs --check` — o que envelheceu

Lista os arquivos gerados, o commit de cada um e quantos commits ficaram para trás.
Não regenera nada; só reporta.

## Como desenhar

Leia `.claude/skills/docs/references/mermaid.md` antes de gerar qualquer diagrama. Mermaid é texto:
versiona, gera diff e não precisa de ferramenta externa.

Um diagrama que não cabe numa tela não é um diagrama, é um mapa. Se passar de umas quinze
caixas, quebre em dois ou suba um nível de abstração.

## O que não gerar

- Documentação de API a partir do código: gerador dedicado faz melhor e sempre atualizado.
- Comentário de função em massa.
- Diagrama de componentes (C4 nível 3).
- Qualquer coisa que já esteja no `spec.md` da feature. Duplicar spec em documento humano
  cria duas versões que divergem.
