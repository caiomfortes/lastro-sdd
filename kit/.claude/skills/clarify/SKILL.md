---
name: clarify
description: Caça ambiguidades no spec da feature ativa e resolve com no máximo cinco perguntas, gravando as respostas no próprio spec.
argument-hint: "[NNN]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Edit, Glob, Grep
---

# /clarify

Roda **entre o `/spec` e o `/plan`**. O `/spec` entrevista sobre o que o usuário sabe que
quer; o `/clarify` procura o que **ninguém pensou em dizer** — e que o `/plan` vai precisar
decidir de qualquer jeito. Decidido aqui, custa uma resposta. Decidido pelo agente no meio
do `/task`, custa uma suposição silenciosa que só aparece em produção.

Opcional. Vale sempre que sobrou `[DECISÃO PENDENTE]`, ou quando a feature toca dinheiro,
permissão ou dado pessoal.

## 1. Leia

`.spec/features/NNN-*/spec.md`, `.spec/product.md` e `.spec/domain.md`. Só isso.

## 2. Varra pela taxonomia

Para cada categoria, classifique o spec como **claro**, **parcial** ou **ausente**:

| Categoria | Pergunta que revela a lacuna |
|---|---|
| Escopo | o que explicitamente não entra? há verbo genérico ("gerenciar", "tratar")? |
| Atores e permissão | quem pode fazer isto? quem **não** pode? e o dono do dado? |
| Dados | que campos, limites, formato, unicidade? o que acontece com o dado depois (retenção, exclusão)? |
| Estados | o objeto muda de estado? que transições são proibidas? |
| Erros e bordas | entrada vazia, duplicada, enorme, concorrente, fora de ordem? dependência externa fora do ar? |
| Não funcional | número para tempo, volume, disponibilidade? "rápido" sem número? |
| Integração | que sistema externo? o que acontece se ele falhar ou demorar? |
| Terminologia | algum termo não está no `domain.md`, ou é sinônimo de um que está? |
| Aceite | os cenários `CA-` cobrem o caminho principal e os desvios mais prováveis? |

## 3. Escolha no máximo cinco perguntas

Das lacunas parciais e ausentes, fique com as que **mudariam a arquitetura, o modelo de
dados ou um teste**. Descarte o que é detalhe de implementação ou preferência estética.

Cinco é teto, não meta. Se só uma importa, pergunte uma.

## 4. Pergunte uma por vez

Cada pergunta com opções curtas e a sua recomendação, com o motivo:

```
P2/4 — Exportação de um mês sem agendamentos

  A) Arquivo CSV só com o cabeçalho   ← recomendo: o consumidor não precisa tratar caso especial
  B) Erro 404 "nada a exportar"
  C) Outra (diga qual)
```

Espere a resposta antes da próxima. Resposta de uma muda a pergunta seguinte, e perguntar
tudo de uma vez rende respostas rasas.

## 5. Grave na hora

Depois de **cada** resposta:

1. Acrescente uma linha na seção "Esclarecimentos" do `spec.md`:
   `- 2026-03-14 · Mês vazio → CSV só com cabeçalho (REQ-007)`
2. Aplique a decisão onde ela vale: novo REQ, REQ reescrito, caso de borda, cenário `CA-`,
   ou termo no `domain.md`. Remova o `[DECISÃO PENDENTE]` correspondente.

Gravar a cada resposta, e não no fim, é o que impede que uma sessão interrompida perca
as decisões já tomadas.

## 6. Feche

Mostre a tabela da taxonomia (categoria → claro/parcial/ausente) depois das respostas, e
diga se recomenda seguir para o `/plan` ou se algo ainda ausente justifica outra rodada.
