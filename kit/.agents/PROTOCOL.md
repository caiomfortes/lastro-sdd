# Protocolo multi-agente

> Vale para qualquer agente de IA trabalhando neste repositório.
> Coordenação acontece por arquivo, nunca por conversa: conversa não sobrevive entre sessões.

## 1. Um dono por task

`.spec/board.md` tem a coluna `dono`. Antes de trabalhar, um agente **reserva** a task
escrevendo o próprio nome ali. Nenhum agente toca em arquivo dentro do escopo de uma
task que tem outro dono.

## 2. Isolamento físico

Cada task ativa roda em sua própria worktree e branch:

```
git worktree add ../proj-NNN-01 -b task/NNN-01
```

Dois agentes no mesmo diretório de trabalho produzem leitura obsoleta e sobrescrita
silenciosa. Worktree resolve isso sem servidor de coordenação.

## 3. Handoff é um arquivo

Passagem de trabalho acontece via `.agents/handoff/NNN-01.md`, no formato de
`TEMPLATE.md`. O arquivo é auto-contido: quem recebe não precisa da conversa de quem enviou.

## 4. Divisão de papéis

O padrão de maior retorno é papel, não território:

| Papel | Cabe bem em | Por quê |
|---|---|---|
| Arquiteto / spec | modelo mais forte | decisão errada aqui contamina tudo depois |
| Implementador | modelo mais barato ou outro provedor | task bem especificada é trabalho mecânico |
| Revisor | agente **diferente** de quem implementou | ninguém valida o próprio código |

Divisão por território ("um faz o front, outro faz o back") parece limpa e falha na
fronteira, que é justamente onde ficam os contratos compartilhados.

## 5. O que nunca paralelizar

- Build acoplado arquivo a arquivo.
- Migração de schema junto com o código que a consome.
- Duas tasks que editam o mesmo arquivo, mesmo em branches diferentes.

Paralelize decisões independentes, componentes com contrato escrito, e protótipos
concorrentes onde a diversidade de abordagem é o objetivo.

## 6. Fonte de verdade

`AGENTS.md` vale para todos. `CLAUDE.md` apenas importa o AGENTS.md e adiciona o que é
específico do Claude Code. Se outro agente precisar de arquivo próprio (`.cursorrules`,
`GEMINI.md`), aponte para o AGENTS.md — nunca duplique conteúdo, porque cópias divergem.
