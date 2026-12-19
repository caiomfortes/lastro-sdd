---
name: spec
description: Cria ou revisa o spec de UMA feature, com requisitos EARS, IDs e cenários de aceite.
argument-hint: "[descrição da feature]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Write, Edit, Glob, Grep
---

# /spec

Trabalhe sobre **uma feature por vez**. Spec de projeto inteiro num arquivo só é a
principal causa de custo de contexto em aplicação grande.

## 1. Localize

Leia `.spec/features/README.md` (índice). Se a feature já existe, abra só o diretório dela.
Se não, crie `.spec/features/NNN-nome-curto/` copiando `_template/`.

Preencha as duas linhas de contexto no topo do `spec.md`: jornada, ator e dependências.

Na primeira feature do projeto, preencha antes `.spec/constitution.md` — princípios e
restrições que valem para o projeto inteiro. Curto: 30 linhas.

## 2. Consulte as referências

Liste `referencias/` (só os nomes de arquivo, não abra tudo). Se houver material que
pareça relacionado à feature — wireframe, regra de negócio, exemplo de payload — pergunte
ao usuário se deve usar antes de abrir. Material de referência é caro: abra o que for citado.

## 3. Entreviste

Leia `.spec/product.md` e `.spec/domain.md` antes de perguntar. O produto te diz a que
jornada esta feature pertence, que ator ela serve e o que está fora de escopo — não
pergunte o que já está escrito lá.

Se a feature parecer contradizer o escopo do produto, **diga isso antes de continuar**.
Ou o escopo mudou (e o `product.md` precisa ser atualizado), ou a feature não deveria
existir. As duas exigem decisão do usuário. Use os termos que já existem lá — nomear a
mesma coisa de dois jeitos em features diferentes é o começo de toda confusão de domínio.

Uma rodada de perguntas, agrupadas. Foque em: comportamento esperado, casos de borda,
o que está fora de escopo, e o que já existe que isso toca.

Quando algo estiver ambíguo, não escolha por conta própria — pergunte, marcando a
lacuna como `[DECISÃO PENDENTE]` no spec até ser resolvida.

### Modo profundo (só se o usuário pedir, ou se o domínio for novo)

Quando o projeto está começando ou a feature entra em terreno desconhecido, ofereça uma
entrevista mais funda antes dos requisitos. **Ofereça uma vez; se recusarem, siga.**

Conduza por pergunta, uma etapa por vez:

1. **Atores** — quem interage com isso? Inclui sistemas, não só pessoas.
2. **Eventos** — o que acontece de relevante, em ordem, do início ao fim?
3. **Comandos** — quem dispara cada evento, e o que precisa ser verdade antes?
4. **Consequências** — o que muda no sistema depois de cada evento?
5. **O que dá errado** — em cada etapa, o que pode falhar e qual deve ser a resposta?

A etapa 5 é a que mais rende: casos de borda descobertos aqui custam uma frase; descobertos
na implementação custam uma task.

Ao final, os termos novos que apareceram vão para `.spec/domain.md`.

## 4. Requisitos não funcionais — pergunte sempre

Antes de escrever os requisitos, faça esta pergunta, uma vez, em bloco:

> Essa feature tem restrição de **tempo de resposta**, **volume de dados**, **uso
> simultâneo**, **disponibilidade**, **conformidade** (LGPD, retenção), **acessibilidade**
> ou **observabilidade**? Se nenhuma se aplicar, respondo "nenhum" e sigo.

Aceite "nenhum" sem insistir e sem repetir a pergunta em outra forma. A maioria das
features não tem restrição não funcional própria, e a pergunta custa quinze segundos
justamente para não custar uma reescrita quando tem.

Os `NFR-G-` do `product.md` já valem aqui e **não devem ser repetidos**. Liste só o que
é específico desta feature.

O que se aplicar vira `NFR-00x` em EARS, com verificação — igual a qualquer requisito.
Requisito não funcional sem número é desejo: "rápido" não é verificável, "até 30s para
100 mil registros" é.

## 5. Escreva os requisitos em EARS

Cada requisito ganha um ID (`REQ-001`, sequencial dentro da feature) e uma coluna de
verificação dizendo como se prova que está atendido. Requisito que não dá para verificar
é um desejo, não um requisito — reescreva ou remova.

Fora deste arquivo o requisito é citado com a feature: `F007-REQ-001`. É esse ID completo
que o teste vai citar e que o `./scripts/req-trace.sh` procura.

## 5a. Segurança da feature

Identifique as áreas tocadas (AUTH, ACES, API, NAV, REDE, DADO, INT; ver
`.claude/skills/security/references/controles/README.md`) e leia `.spec/security.md`. Abra só os
arquivos das áreas tocadas.

Transforme em REQ o que depende de decisão desta feature: quem pode ver e alterar, o limite de
requisições, o que acontece na recusa, qual dado não pode aparecer na resposta ou no log. Cite o
controle na verificação (`ACES-01`). Não copie o padrão inteiro para o spec: o restante é
conferido no `/review --deep`.

Feature com pagamento, login ou dado pessoal: pergunte também como alguém abusaria dela, e
registre as respostas como casos de borda.

## 5b. Escreva os cenários de aceite

Dois a cinco cenários no formato **Dado / Quando / Então**, contando o caminho do usuário
de ponta a ponta — o feliz e os principais desvios. Cada cenário cita os REQs que exercita.

```
CA-01 — Exportação pequena (REQ-001, REQ-003)
  Dado um recepcionista com 50 agendamentos no mês
  Quando ele pede a exportação de março
  Então recebe um CSV com 50 linhas e as colunas do REQ-003
```

Por que existe: REQ isolado prova peças; cenário prova que as peças montam um uso real.
Os cenários são o roteiro de teste manual do PR e, se o `plan.md` pedir, viram testes
ponta a ponta. Sem eles, cada REQ passa sozinho e o fluxo inteiro pode não funcionar.

## 6. Atualize o domínio

Termos novos que a feature introduziu entram em `.spec/domain.md`: glossário, entidades e
regra transversal, se houver. Só o que é do domínio — não registre detalhe técnico ali.

Se um termo novo é sinônimo de outro que já existe, escolha um e registre o outro na
tabela de termos proibidos. Essa é a única forma de o glossário funcionar.

## 7. Apresente e pare

Mostre a tabela de requisitos, os cenários de aceite e a lista de fora-de-escopo.
Aguarde aprovação.

Se sobrou algum `[DECISÃO PENDENTE]`, ou se a feature toca dinheiro, permissão ou dado
pessoal, sugira `/clarify` antes do `/plan` — uma vez.
Atualize o índice em `.spec/features/README.md`, no grupo da jornada correta. Não gere código aqui.
