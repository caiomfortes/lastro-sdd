# 5. Multi-agente

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.
>
> **Isto está preparado, mas desligado.** Se você usa só o Claude, pule este guia —
> nada aqui atrapalha, e a skill `handoff` simplesmente nunca é chamada. Quando quiser ativar,
> preencha a tabela de agentes em `.spec/profile.md`.

## Dois níveis diferentes

Quando se fala em "vários agentes", são duas coisas distintas.

### Nível 1 — subagentes dentro do Claude (já ativo)

Cinco agentes em `.claude/agents/`. Você não os invoca; o Claude decide chamá-los.

| Agente | Para quê | Modelo |
|---|---|---|
| `explorer` | achar onde as coisas estão no código | Sonnet |
| `reviewer` | revisar contra os requisitos, em contexto limpo | Opus |
| `security-auditor` | conferir os controles de segurança das áreas tocadas | Opus |
| `verifier` | rodar testes e devolver veredito curto | Sonnet |
| `implementer` | escrever o código do `/task`, só se o projeto escolheu assim (guia 04) | escolhido |

O ganho é de contexto, não de cota. Uma varredura de repositório na sessão principal
custa dezenas de milhares de tokens e fica lá até o fim; feita pelo `explorer`, volta
como doze linhas.

Cada um gasta tokens próprios para refazer o contexto: o que é curto compensa ler na sessão.
Só o `implementer` edita arquivos.

### Nível 2 — outro programa de IA (desligado por padrão)

Codex (OpenAI), Cursor, Gemini CLI, Aider. É onde entra a skill `handoff`.

## O que é um handoff

"Passagem de bastão". Na prática, uma **ordem de serviço escrita**.

O problema: o outro programa não viu a sua conversa com o Claude. Não sabe o que vocês
decidiram, não sabe o que pode e o que não pode tocar. Se você só disser "faz a tela de
exportação", ele improvisa, e improviso volta como retrabalho.

A skill `handoff` faz o Claude escrever um arquivo `.md` auto-contido, com tudo que o outro
precisa e nada da conversa: objetivo, requisitos com ID, arquivos que pode alterar,
arquivos proibidos, decisões já fechadas, e como saber que terminou.

Duas razões para usar:

- **Cota.** O outro programa tem limite próprio. O trabalho feito lá não gasta o seu Claude.
- **Revisão cruzada.** Na volta, o Claude revisa um código que ele não escreveu. Muito
  mais eficaz do que revisar o próprio.

## Como usar, na prática

### 1. Preparar

Em `.spec/profile.md`, preencha a tabela de agentes:

| Agente | Papel | Escopo |
|---|---|---|
| Claude Code | spec, arquitetura, revisão | tudo |
| Codex | implementação de tasks fechadas | `src/components/`, `src/api/` |

### 2. Empacotar

Peça ao Claude: "passe a task 007-03 para o Codex".

O Claude escreve `.agents/handoff/007-03.md`, marca o dono da task em `.spec/board.md` e
te dá o comando da worktree.

### 3. Isolar

**Worktree** é uma segunda pasta ligada ao mesmo repositório, parada em outra branch:

```bash
git worktree add ../agenda-007-03 -b task/007-03
```

```
~/projetos/agenda            ← branch main, aqui roda o Claude
~/projetos/agenda-007-03     ← branch task/007-03, aqui roda o outro
```

Mesmo histórico, dois diretórios independentes. Sem isso, os dois programas sobrescrevem
o arquivo que o outro está lendo, sem aviso.

Quando terminar:

```bash
git worktree remove ../agenda-007-03
```

### 4. Executar no outro programa

```bash
cd ../agenda-007-03
codex     # ou cursor, gemini, aider
```

E o comando de partida:

> Leia `AGENTS.md` e `.agents/handoff/007-03.md` e implemente. Não saia do escopo listado.

O `AGENTS.md` é lido nativamente por Codex, Cursor, Gemini e Aider. É o padrão de fato
para instruções de agente, mantido pela Agentic AI Foundation. O `CLAUDE.md` deste pacote
só importa o `AGENTS.md`, então as regras são as mesmas para todos, sem cópia divergente.

### Novo na 3.5: o Codex roda os mesmos comandos

Até a v3.4, o outro agente só recebia as **regras** (`AGENTS.md`); os comandos `/spec`,
`/task`, `/review` existiam apenas no Claude. Agora cada comando é uma *Agent Skill* — um
formato aberto (pasta com `SKILL.md`) que o Claude Code lê em `.claude/skills/` e o Codex
lê em `.agents/skills/`. O instalador cria `.agents/skills` como atalho para
`.claude/skills`: um arquivo, dois agentes, nenhuma cópia para divergir.

No Codex, chame com `$`: `$task 007-03`, `$review`, `$verify`. Os campos de cabeçalho que
são do Claude Code (`model`, `disallowed-tools`) o Codex ignora; a instrução em si vale
para os dois.

**Windows:** atalho (link simbólico) exige o modo de desenvolvedor ligado ou
`git config core.symlinks true`. Sem isso, o instalador copia a pasta, e aí é preciso
reinstalar depois de mudar uma skill.

### 5. Receber de volta

Peça ao Claude: "revise o que voltou da 007-03".

O Claude lê o diff da branch e o campo *Resultado* do handoff. Não lê a conversa do outro.
Devolve achados numerados para o outro corrigir, porque correção estreita feita por quem
escreveu sai mais barata que reescrita.

## Divisão que funciona

Por **papel**, não por território:

| Papel | Quem | Por quê |
|---|---|---|
| Spec e arquitetura | modelo mais forte | decisão errada aqui contamina tudo |
| Implementação | modelo mais barato ou outro provedor | task fechada é trabalho mecânico |
| Revisão | agente **diferente** de quem implementou | ninguém valida o próprio código |

"Claude faz o frontend, o outro faz o backend" parece limpo e falha exatamente na
fronteira, que é onde ficam os contratos compartilhados.

## O que nunca paralelizar

- Build acoplado arquivo a arquivo
- Migração de banco junto com o código que a consome
- Duas tasks que editam o mesmo arquivo, mesmo em branches diferentes

## Em equipe

O `.agents/PROTOCOL.md` funciona para você com dois programas. Para uma equipe de pessoas,
três ajustes são necessários:

1. **`.spec/state.md` vira campo de conflito.** Versione nele só o que é do projeto e crie
   um `SESSION.local.md` no `.gitignore` para o estado pessoal de cada um.
2. **A coluna `dono` do board é convenção, não trava.** Com várias pessoas, o dono de
   verdade é a issue atribuída no GitHub.
3. **Numeração de feature colide.** Use o número da issue como ID, ou prefixo por pessoa.
