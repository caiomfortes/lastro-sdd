---
name: budget
description: Mede o custo fixo de contexto do projeto e aponta o que cortar.
disable-model-invocation: true
model: haiku
allowed-tools: Read, Glob, Grep, Bash(./scripts/ctx-budget.sh *), Bash(wc *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /budget

Diagnóstico de consumo. Rode quando as sessões começarem a ficar caras ou lentas.

## 1. Meça o prefixo fixo

```
./scripts/ctx-budget.sh
```

Ele soma o que é carregado em toda sessão: AGENTS.md, CLAUDE.md, state.md e imports.

Referências: abaixo de 5k tokens é saudável. Acima de 15k, alguma coisa cresceu
que não devia.

## 2. Meça os MCPs

Servidores MCP carregam o schema completo de todas as ferramentas a cada sessão,
usados ou não. Três servidores podem custar mais que todo o resto do projeto somado.

Verifique quais estão ligados. Para cada um, pergunte: foi usado na última semana?
Se não, desligue. Se o uso for só GitHub, troque por `gh` CLI — custo zero de schema.
Se precisar manter vários, ative `ENABLE_TOOL_SEARCH` em `.claude/settings.json`,
que adia o carregamento do schema até a ferramenta ser realmente necessária.

## 3. Procure crescimento

```
wc -l .spec/*.md .spec/features/*/*.md AGENTS.md CLAUDE.md | sort -n | tail -15
```

Qualquer arquivo auto-carregado que cresceu desde a última medição é o problema.
`state.md` acima de 40 linhas, `board.md` com tasks concluídas, feature acima de
200 linhas: tudo isso é sintoma de que o `/close` não está podando.

## 4. Relate

Uma tabela: item, custo estimado, veredito (manter / podar / mover para archive / desligar).
Proponha os cortes. Não execute sem aprovação.
