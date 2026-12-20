# 4. Modelos e limites

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.

## opusplan

A configuração recomendada para este fluxo:

```bash
claude --model opusplan
```

Ou, no meio de uma sessão: `/model`, e escolha `opusplan` na lista.

O que ele faz: usa **Opus enquanto você está em plan mode** e troca sozinho para **Sonnet
na execução**. Você não gerencia nada.

### Plan mode

É um modo em que o Claude só lê e pensa, sem escrever arquivo nenhum. Você entra apertando
`Shift+Tab` — o atalho cicla entre os modos, e o rodapé mostra em qual você está. Ele
estuda o problema, apresenta um plano, e só sai quando você aprova. É nesse ponto que o
opusplan desce para Sonnet.

Casa direto com o fluxo: rode `/spec` e `/plan` dentro do plan mode e ganhe Opus; `/task`
roda fora e cai em Sonnet.

### Ressalvas

Há relatos de que no app desktop o preset não volta para Opus ao reentrar em plan mode, e
de que em sessões muito longas o plan mode cai para Sonnet sozinho. São problemas
reportados no repositório do Claude Code e podem já estar corrigidos. **Confira no rodapé
qual modelo está ativo** antes de começar um `/plan` importante.

Opus tem limite semanal próprio, separado do limite geral.

## Modelo por comando

Cada skill declara o modelo no cabeçalho:

```yaml
---
name: verify
model: haiku
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh *), Bash(tail *)
disallowed-tools: Edit, Write, NotebookEdit
---
```

Valores aceitos: `opus`, `sonnet`, `haiku`, `inherit` (usa o modelo da sessão) e `default`.

A distribuição do pacote:

| Modelo | Comandos | Racional |
|---|---|---|
| Opus | `/spec`, `/plan` | decisão errada aqui contamina tudo depois |
| Opus | `/clarify` | achar a pergunta certa exige o mesmo raciocínio do spec |
| Sonnet | `/handoff`, `/analyze`, `/security`, `/setup`, `/prefs`, `/adr`, `/docs` | preciso, mas guiado por roteiro |
| Haiku | `/start`, `/verify`, `/close`, `/budget` | leitura, execução de script, formato fixo |
| herda | `/task`, `/fix`, `/review` | são conversas longas; quem manda é a sessão |

**Por que `/task` herda em vez de fixar Sonnet:** o cabeçalho governa a execução do
comando, e `/task` não é um disparo só — é uma conversa que continua depois. Para o eixo
principal do trabalho, o controle certo é o `opusplan` ou o `/model` manual.

## Por que isso é seguro

**O contexto não se perde na troca.** Quando o modelo muda, a conversa é a mesma, os
arquivos lidos continuam lá. Só muda quem gera a próxima resposta.

**`disallowed-tools` tranca o que o modelo barato pode fazer.** O `/verify` em Haiku tem
`Edit` e `Write` negados no cabeçalho: não consegue editar arquivo nem que decida que
deveria. (Na v3.4 isso era atribuído ao `allowed-tools`, que só pré-aprova ferramentas e
não bloqueia nada — ver guia 02.)

**A rede de proteção não depende de modelo.** Teste por requisito, `verify.sh`, CI no
GitHub e revisor em contexto isolado. Nada disso muda conforme quem escreveu o código.

**Onde há risco de verdade:** a fronteira do subagente. Ele devolve um resumo, não o
raciocínio. Se resumir mal, a sessão principal decide em cima de informação errada sem
saber. Por isso os agentes deste pacote são obrigados a citar `arquivo:linha` — dá para
conferir. A compressão é o risco do multiagente, não a troca de modelo.

## Quando subir para Opus mesmo fora do plan mode

| Situação | Ação |
|---|---|
| Refactor ou migração tocando muitos arquivos interdependentes | `/model opus` |
| Concorrência, transações, máquina de estado, ordem de eventos | `/model opus` |
| Trade-off real de performance | `/model opus` |
| Framework pouco comum, risco alto de invenção de API | Opus, ou Sonnet com a documentação carregada |
| Sonnet errou a mesma coisa duas vezes | pare, `/clear`, volte em Opus. Insistir custa mais que escalar |

Se você tem orçamento de Opus sobrando e quer aplicá-lo à segurança do código, colocar
`model: opus` no agente `reviewer` rende mais que subir a implementação inteira: revisão
lê o diff em vez de gerar código, então consome uma fração dos tokens.

## Como não queimar cota

Em ordem de impacto:

1. **Desligue MCPs que você não usa.** É o maior sumidouro isolado. Ver guia 08.
2. **Nunca deixe log inteiro entrar no contexto.** O fluxo já faz isso; se você colar um
   `pytest -v` completo à mão, pagou 15.000 tokens de uma vez.
3. **Use `/close` antes de trocar de assunto**, e comece sessão nova. Contexto cheio de
   assunto antigo é caro e piora a qualidade.
4. **Não deixe os arquivos de estado crescerem.** `/budget` avisa.
5. **Tasks pequenas.** Task grande gera conversa longa, e conversa longa é onde o custo mora.
6. **Delegue trabalho mecânico a outro agente** se você usa um. Ver guia 05.

## Comandos úteis

```
/model            trocar de modelo ou ver o atual
/cost             consumo da sessão
/status           versão, conta, modelo
/clear            zerar o contexto (faça /close antes)
/context          o que está ocupando o contexto
```
