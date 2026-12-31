# 4. Modelos e limites

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.

## Modelo por sessão

**Abra em Opus e fique nele:** `claude --model opus`. O modelo ativo aparece no rodapé ou no
`/status`.

**Por que não trocar no meio.** Cada modelo tem o próprio cache. A troca, pelo `/model` ou pelo
cabeçalho de um comando, relê a conversa inteira sem cache. Numa conversa longa, isso costuma
custar mais do que o modelo barato economiza.

**Por que a sessão importa.** O modelo do cabeçalho de um comando vale só até o fim da
primeira resposta. O `/spec` faz perguntas; quando você responde, volta o modelo da sessão,
e é ele que escreve a spec.

**Sonnet é opcional, só para escrever código.** Há duas formas:

- deixar o `/task` passar a escrita a um subagente, em "Quem escreve o código", abaixo;
- abrir uma sessão separada, `claude --model sonnet`, para uma `/task` pequena e bem definida.

### opusplan

`claude --model opusplan` usa Opus só **em plan mode** e Sonnet fora dele. Não serve para
`/spec` e `/plan`: o plan mode normalmente bloqueia os arquivos que eles precisam
gravar, e fora dele a conversa continua em Sonnet. Cada entrada e saída também é uma troca de
modelo.

Os limites de uso dependem do seu plano. O `/usage` mostra os seus.

## Modelo por comando

Cada skill declara o modelo no cabeçalho:

```yaml
---
name: review
model: opus
allowed-tools: Read, Glob, Grep, Bash(git diff *), Bash(./scripts/req-trace.sh *)
disallowed-tools: Edit, Write, NotebookEdit
---
```

Valores aceitos: `opus`, `sonnet`, `inherit` (usa o modelo da sessão) e `default`, entre outros.

| Modelo | Comandos | Motivo |
|---|---|---|
| Opus | `/spec`, `/plan`, `/fix`, `/review`, `/security`, e as skills `setup`, `clarify` e `analyze` | decisão e investigação: um erro aqui afeta tudo depois |
| sessão | `/start`, `/task`, `/close`, `/prefs`, e as skills `verify`, `budget`, `adr`, `docs` e `handoff` | seguem um roteiro; trocar de modelo custaria mais do que economiza |

Uma skill chamada pelo Claude, e não digitada por você, não troca o modelo. Em plan mode e em
auto mode o cabeçalho também pode ser ignorado. Os subagentes estão no guia 05.

## Quem escreve o código

Você não precisa trocar de modelo para o Sonnet escrever. No `/prefs`, diga "quero que o Sonnet
escreva o código". A conversa continua em Opus, com o contexto, e o `/task` passa só a escrita a um
subagente. A escolha é só sua, na linha Escrita do código do `.spec/profile.local.md`; o padrão do
projeto fica no `.spec/profile.md`.

| Valor | O que acontece |
|---|---|
| `sessão` | a própria sessão escreve, com tudo o que já sabe |
| `sonnet` | a sessão prepara e confere; o subagente `implementer` escreve, em Sonnet |
| `opus` | igual, com o subagente em Opus: a sessão fica mais curta, mas não mais barata |

O subagente precisa ler de novo o que a sessão já leu. O padrão é a opção que custou menos na
nossa medição, com todos os testes aprovados. No seu projeto pode ser diferente: compare com o
`/usage`. No Codex, quem escreve é sempre a sessão.

## Effort

O effort define quanto o modelo raciocina antes de responder. Os subagentes `reviewer` e
`security-auditor` usam `high`, porque ali um defeito que passa custa mais que os tokens a mais.
Os comandos usam o nível da sessão. Para mudar, use `/effort`: `Enter` salva o nível como seu
padrão, e `s` aplica só a esta sessão.

## Por que isso é seguro

**O contexto não se perde na troca.** Quando o modelo muda, a conversa é a mesma, os
arquivos lidos continuam lá. Só muda quem gera a próxima resposta.

**`disallowed-tools` tranca o que o comando pode fazer.** O `/review` tem `Edit` e `Write`
negados no cabeçalho: não consegue editar arquivo nem que decida que deveria, em qualquer
modelo. (Na v3.4 isso era atribuído ao `allowed-tools`, que só pré-aprova ferramentas e
não bloqueia nada — ver guia 02.)

**A rede de proteção não depende de modelo.** Teste por requisito, `verify.sh`, CI no
GitHub e revisor em contexto isolado. Nada disso muda conforme quem escreveu o código.

**Onde há risco de verdade:** a fronteira do subagente. Ele devolve um resumo, não o
raciocínio. Se resumir mal, a sessão principal decide em cima de informação errada sem
saber. Por isso os agentes deste pacote são obrigados a citar `arquivo:linha` — dá para
conferir. A compressão é o risco do multiagente, não a troca de modelo.

## Quando manter a escrita em Opus

Se você escolheu Sonnet para escrever o código, volte para `sessão` ou `opus`, no `/prefs`,
nestes casos:

| Situação | Motivo |
|---|---|
| Refactor ou migração tocando muitos arquivos interdependentes | a ordem para o subagente não leva a visão do todo |
| Concorrência, transações, máquina de estado, ordem de eventos | um erro aqui passa em teste simples |
| Trade-off real de performance | é decisão, não só escrita |
| Framework pouco comum | risco alto de invenção de API |
| Sonnet errou a mesma coisa duas vezes | insistir custa mais que trocar |

## Como não queimar cota

Em ordem de impacto:

1. **Sessão curta.** Ao trocar de assunto, faça `/close` e depois `/clear`. A conversa longa é
   relida a cada resposta, e o assunto antigo piora a qualidade.
2. **Escolha o modelo ao abrir a sessão**, e não troque no meio.
3. **Ajuste o esforço antes de trocar de modelo.** O `/effort` não perde o cache.
4. **Meça com o `/usage`.** Ele mostra o gasto por skill, subagente, plugin e servidor MCP.
5. **Chame um subagente só quando ele compensa:** numa saída longa, numa busca ampla ou numa
   revisão independente. Cada um gasta tokens próprios.
6. **Nunca deixe log inteiro entrar no contexto.** O fluxo já faz isso; se você colar um
   `pytest -v` completo à mão, pagou 15.000 tokens de uma vez.
7. **Tasks pequenas e arquivos de estado curtos.** Pergunte no `/prefs` por que uma sessão está cara.

## Comandos úteis

```
/model            trocar de modelo ou ver o atual
/usage            consumo, por sessão, skill, subagente e servidor MCP
/status           versão, conta, modelo
/clear            zerar o contexto (faça /close antes)
/context          o que está ocupando o contexto
```
