# 8. Arquitetura, documentação e diagramas

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.

## O critério que organiza tudo isto

A pergunta não é "esse documento é obrigatório?". É: **essa informação existe no código
depois, ou some?**

Se existe no código, o documento é uma **projeção** — dá para gerar quando alguém precisar,
e regenerar quando envelhecer. Manter à mão é trabalho desperdiçado, porque desatualiza.

Se não existe no código, o documento é a **única cópia** — não capturou na hora, perdeu.

| Artefato | Some? | Quando |
|---|---|---|
| Diagramas, `ARCHITECTURE.md`, ER | não, é projeção | quando você pede |
| Glossário de domínio | parcialmente | incremental, no `/spec` |
| **Requisitos não funcionais** | **sim** | **no `/spec`, antes** |
| **Alternativas rejeitadas (ADR)** | **sim** | **no momento da decisão** |

Os dois de baixo não são opcionais no sentido de "depois eu faço", e o motivo é técnico,
não disciplinar.

## O documento de produto

`.spec/product.md` responde a pergunta que nenhum spec de feature responde: **o que é isto,
e para quem?** Sem ele, quem abre o repositório vê pastas numeradas e não entende o produto.

Na engenharia clássica isso se chama **documento de visão e escopo**, ou PRD. É anterior à
especificação de requisitos e é deliberadamente pouco técnico. Vale registrar: nem o
spec-kit do GitHub tem esse artefato — lá isso acaba no README por convenção, não por
projeto do framework.

**Escrito em prosa**, não em tópicos secos. Só os requisitos não funcionais globais viram
tabela. Carregado no `/spec` e no `/plan` — nunca em toda sessão.

### Por que ele pode ser grande

O `02-spec.md` da v2 não era caro por ser do projeto. Era caro por **crescer a cada
feature**, para sempre, e ser lido inteiro por cinco comandos.

O `product.md` carrega duas vezes por feature, e uma feature dura de cinco a quinze
sessões. Um documento de 200 linhas custa cerca de 2.000 tokens duas vezes, contra os
~11.000 que o prefixo fixo consome nas mesmas dez sessões. É uma fração.

**O problema nunca foi o tamanho. Foi o crescimento perpétuo.**

### A pergunta de fronteira

> *Isso muda quando eu acrescento uma feature?*

Se muda, é da feature. Se não muda, é do produto.

- "Sistema para clínicas pequenas gerenciarem agenda" → produto
- "Recepcionista, profissional, cliente" → produto
- "Todo dado pessoal segue LGPD" → produto (`NFR-G-`)
- "REQ-014: e-mail inválido retorna 422" → feature

Requisito de comportamento **nunca** entra no `product.md`.

### As três travas contra inchaço

1. A pergunta de fronteira, escrita no cabeçalho do próprio arquivo.
2. **NFR global é herdado, não repetido.** A feature lista só o que é específico dela.
   Repetição é exatamente como a v2 inchou.
3. O `/close --full` confere se algo de feature vazou para lá.

O teto de 200 linhas no `ctx-budget.sh` é aviso, não lei. Estourou significa revisar.

### De baixo para cima

O documento resolve metade da pergunta "essas features são do quê?". A outra metade:

- O índice `.spec/features/README.md` é **agrupado por jornada**, não uma lista plana.
- Cada `spec.md` declara no topo a jornada, o ator e as dependências.

Duas linhas por feature, respondendo a pergunta onde ela aparece: ao abrir o arquivo.

### Fronteira entre os três arquivos de projeto

| Arquivo | Responde |
|---|---|
| `product.md` | o que construímos e para quem |
| `constitution.md` | as regras técnicas que não quebramos |
| `domain.md` | como chamamos as coisas |

## Requisitos não funcionais

**Por que vêm antes.** Requisito não funcional não vira código visível. Olhando um sistema
pronto, ninguém consegue dizer se ele foi projetado para 100 ou para 100 mil usuários
simultâneos. Descobrir depois que precisava dos 100 mil não é acrescentar uma linha, é
reescrever a arquitetura.

**Dois níveis.** Os globais (`NFR-G-`) ficam em `.spec/product.md` e valem para todas as
features, sem repetição. Os específicos (`NFR-`) ficam no spec da feature.

**Como funciona no fluxo.** O `/spec` pergunta sempre, uma vez, em bloco: tempo de
resposta, volume, uso simultâneo, disponibilidade, conformidade, acessibilidade,
observabilidade.

**"Nenhum" é a resposta mais comum e ela é aceita sem insistência.** A maioria das features
não tem restrição não funcional própria. A pergunta custa quinze segundos justamente para
não custar uma reescrita nas poucas vezes em que tem.

O que se aplicar vira `NFR-00x` em EARS, com verificação:

```
NFR-002 — O SISTEMA DEVE responder à exportação em até 30s para 100 mil registros.
          Verificação: teste de carga test_nfr_002_exportacao_100k
```

"Rápido" não é requisito. "Até 30s para 100 mil registros" é, porque falha de forma
observável.

## Domínio

`.spec/domain.md` guarda glossário, entidades e regras transversais. Carregado no `/spec`
e no `/plan`, **nunca** em toda sessão.

Ele **cresce por feature**. Modelo de domínio completo escrito antes de programar é chute;
escrito depois de tudo pronto é arqueologia. O certo é incremental.

O que ele evita, concretamente: `cliente`, `usuário` e `conta` significando a mesma coisa
em três lugares. Isso acontece sempre que cada feature nomeia por conta própria, e limpar
depois é caro.

A tabela de **termos proibidos** é a parte que faz o resto funcionar. Sem escolher um dos
sinônimos e proibir o outro, o glossário só documenta a confusão em vez de resolvê-la.

## ADR — decisões de arquitetura

**Por que precisa ser na hora.** O código registra o que foi escolhido, nunca o que foi
rejeitado. Dois anos depois, alguém olha um acoplamento estranho e não sabe se foi descuido
ou se as três alternativas óbvias foram avaliadas e falharam.

**Quando é ADR.** As três condições, todas:

1. Difícil de reverter — mudar custa dias, não minutos
2. Teve alternativa séria descartada
3. Restringe decisões futuras

Faltou uma? Não é ADR. Vai como uma linha em `.spec/archive/decisions.md`.

**Como aparece.** O `/plan` e o `/task` detectam candidatas e sugerem **uma vez**. Você
aceita ou não. ADR demais é tão ruim quanto nenhum: ninguém lê vinte arquivos, e a pasta
perde o valor.

**A seção que importa** é "consequências", e dentro dela "fecha a porta para". Toda decisão
de arquitetura fecha alguma porta; nomear qual é o valor inteiro do documento. É também a
que as pessoas menos respondem — o agente insiste uma vez.

**Não se apaga ADR.** Mudou de ideia: marque como substituída e escreva outra. Saber que
já se tentou o outro caminho vale tanto quanto saber qual foi escolhido.

## A skill `docs` — tudo sob demanda

Não há comando para digitar: peça com as suas palavras, e o agente usa a skill `docs`.

Nada roda automaticamente e nada entra no contexto da IA. Esses arquivos existem para
pessoas.

| Peça | Gera | Quantos |
|---|---|---|
| "documente a arquitetura" | `ARCHITECTURE.md` | um por projeto |
| "desenhe o diagrama de contexto" | C4 nível 1 — sistema, atores, externos | um por projeto |
| "desenhe o diagrama de containers" | C4 nível 2 — apps, serviços, bancos | um por projeto |
| "desenhe o banco" | entidade-relacionamento, do código | um por projeto |
| "diagrama de sequência da feature 007" | sequência | quando houver 3+ participantes |
| "diagrama de estados do pedido" | máquina de estados | quando houver estado |
| "o que envelheceu na documentação?" | o que envelheceu | — |

### O `ARCHITECTURE.md` é o mais valioso

Não é diagrama. É o texto que responde **por onde começar a ler este repositório** — a
pergunta que ninguém documenta e todo mundo tem no primeiro dia.

A seção que dá valor é "por onde começar a ler": três a cinco arquivos, na ordem, com o
motivo de cada um. Sem ela, é só um índice de pastas.

### Carimbo de validade

Todo arquivo gerado começa assim:

```
<!-- Gerado pela skill docs em 2026-09-08 · commit a3f9c21 · para atualizar, peça ao agente -->
```

Documentação desatualizada sem aviso é pior que documentação nenhuma. Com data e commit
visíveis, quem lê decide se confia. A mesma skill diz quantos commits cada arquivo
ficou para trás.

### O que não é gerado, e por quê

- **Diagrama de componentes (C4 nível 3)** — desatualiza antes de ser útil, dá o maior
  trabalho e rende o menos.
- **Documentação de API a partir do código** — gerador dedicado faz melhor e fica sempre
  atualizado.
- **Qualquer coisa que já esteja no spec** — duas versões da mesma informação divergem.

## Elicitação assistida

O `/spec` tem um modo de entrevista mais fundo, oferecido quando o domínio é novo. É um
*event storming* simplificado, conduzido por pergunta: atores, eventos, comandos,
consequências e o que dá errado.

A última etapa é a que mais rende. Caso de borda descoberto na entrevista custa uma frase;
descoberto na implementação custa uma task.

Oferecido uma vez. Se você recusar, o `/spec` segue normal.

## Onde isso se encaixa na engenharia clássica

O fluxo não inventou o método, ele reimplementa uma espinha antiga:

| No fluxo | Na engenharia |
|---|---|
| `constitution.md` | princípios de arquitetura |
| `spec.md` em EARS | especificação de requisitos |
| `domain.md` | linguagem ubíqua do DDD |
| `plan.md` | documento de design |
| REQ → task → teste → commit | matriz de rastreabilidade |
| `analyze`, no fim do `/plan` | verificação de consistência |
| `/review` isolado | inspeção de código |
| `verify.sh` + CI | verificação e integração contínua |
| `docs/adr/` | registros de decisão de arquitetura |

EARS vem da engenharia de requisitos, nasceu na indústria aeroespacial e é usado em setores
regulados. Rastreabilidade é o coração do modelo V. Nada disso é novo.

**O que mudou** foi o público. Esses artefatos existiam para coordenar humanos, e boa parte
era teatro — documento de 80 páginas que ninguém lia. Agora existem para dar contexto
explícito a um agente sem memória, que precisa por escrito daquilo que uma equipe carrega
implicitamente na cabeça.

**A armadilha nova:** produzir diagrama e documento ficou quase grátis, então a desculpa
antiga acabou. Mas **manter** não ficou. Por isso tudo o que é projeção é gerado sob
demanda com carimbo de data, e não mantido à mão.

## O que o fluxo continua não fazendo

Honestidade sobre os limites:

- **Não conduz avaliação formal de arquitetura** (tipo ATAM). Se o projeto exigir, é
  trabalho de gente, e o resultado entra em `references/`.
- **Não faz análise de stakeholders nem levantamento com usuário real.** Entrevista com
  usuário é trabalho humano; o fluxo consome o resultado, não o produz.
- **Não substitui revisão de arquitetura por pessoa experiente.** A `analyze`, no fim do `/plan`, confere
  consistência entre documentos, não se a arquitetura é boa.
- **Não faz gestão de risco além da tabela do `plan.md`.**

O fluxo é um pipeline de entrega, não um método de projeto. Ele diz *quando* especificar.
Não diz *como pensar sobre o domínio* — isso continua sendo seu.
