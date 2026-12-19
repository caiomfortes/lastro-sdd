---
name: prefs
description: Ajusta preferências e modos do projeto, aplicando as mudanças de fato.
argument-hint: "[o que mudar]"
disable-model-invocation: true
model: sonnet
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *)
---

# /prefs

Leia `.spec/profile.md`, apresente em formato compacto e pergunte o que mudar.
**Aplique a mudança de fato**, não descreva como o usuário faria.

Mudança de **modo** (solo ↔ equipe, ligar multi-agente, ligar didático) não é editar uma
linha: envolve criar arquivos e reorganizar estado. Siga a seção "Aplique os modos" de
`/setup` para o modo em questão, faça o trabalho e confirme cada arquivo que você tocou.

Exemplo do que se espera: o usuário diz "agora somos três no projeto". Você marca o modo
equipe, cria `SESSION.local.md`, acrescenta ao `.gitignore`, poda o `.spec/state.md`
deixando só o que é do projeto, cria o `CODEOWNERS`, e no fim diz em três linhas o que
ele precisa configurar no GitHub, que é a parte que você não consegue fazer.

## Mudanças com efeito relevante em custo

Mencione quando forem pertinentes, sem insistir:

- **GitHub `mcp` → `gh-cli`** — remove o schema do MCP do contexto de toda sessão.
- **Modo didático off** — reduz o volume de saída, que é a parte cara.
- **Novo agente colaborador** — registre o escopo de arquivos dele, senão o `/task` não
  sabe o que não deve tocar.

Depois de qualquer mudança estrutural, rode `./scripts/ctx-budget.sh` e diga se o custo
fixo mudou.
