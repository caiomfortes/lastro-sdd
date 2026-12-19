---
name: adr
description: Registra uma decisão de arquitetura (ADR) com alternativas descartadas e consequências.
argument-hint: "[decisão]"
disable-model-invocation: true
model: sonnet
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *), Bash(git log *)
---

# /adr

Registra uma **decisão de arquitetura** — contexto, alternativas consideradas, escolha e
consequências — em `docs/adr/NNNN-titulo.md`.

Isto existe por um motivo específico: **o código registra o que foi escolhido, nunca o que
foi rejeitado.** Dois anos depois, alguém olha um acoplamento estranho e não tem como saber
se foi descuido ou se as três alternativas óbvias foram avaliadas e falharam. Essa
informação não está em lugar nenhum além da cabeça de quem decidiu, e por isso é a única
coisa deste fluxo que precisa ser capturada no momento.

## Quando isto vale a pena

Uma decisão é estrutural quando atende às **três** condições:

1. **Difícil de reverter** — mudar depois custa dias, não minutos.
2. **Teve alternativa séria descartada** — havia outro caminho defensável.
3. **Restringe decisões futuras** — outras escolhas passam a depender desta.

Se falta uma das três, não é ADR. Escolher o nome de uma variável, adotar o padrão que o
framework já impõe, ou usar a biblioteca que o projeto inteiro já usa: nada disso é ADR.

Escrever ADR demais é tão ruim quanto não escrever nenhum — ninguém lê vinte arquivos, e
o valor da pasta cai a zero.

## Fluxo

### 1. Descubra a decisão

Se o usuário chamou `/adr` sem argumento, pergunte qual decisão. Se veio de uma sugestão
sua no `/plan` ou no `/task`, você já sabe.

Confirme as três condições antes de escrever. Se alguma falhar, diga isso e proponha
registrar em `.spec/archive/decisions.md` como uma linha, que é mais barato e suficiente.

### 2. Entreviste

Você não sabe o que passou pela cabeça do usuário. Pergunte, em uma rodada:

1. Que problema forçou essa decisão?
2. Que outros caminhos você considerou? Por que descartou cada um?
3. O que essa escolha torna mais difícil daqui para frente?

A terceira é a que mais importa e a que as pessoas menos respondem. Insista uma vez: toda
decisão de arquitetura fecha alguma porta, e nomear qual porta é o valor inteiro do
documento.

### 3. Escreva

Numeração sequencial de quatro dígitos, pelo maior número existente em `docs/adr/`.
Use `docs/adr/TEMPLATE.md`.

Regras de escrita:

- **Consequências incluem as ruins.** ADR que só lista benefício é propaganda, não registro.
- **Alternativas com motivo real do descarte.** "Não gostei" não serve; "exigiria manter
  dois bancos em sincronia" serve.
- Texto curto. Uma página. Ninguém lê ADR de cinco páginas.

### 4. Ligue ao resto

Cite a feature e os REQ ou NFR afetados. Se a decisão veio de um requisito não funcional,
diga qual — é o caso mais comum e o mais útil de rastrear.

Acrescente uma linha ao índice `docs/adr/README.md`.

## Mudar de ideia depois

ADR não se apaga e não se edita. Marca-se como `Substituída por NNNN` e escreve-se uma
nova. O histórico da decisão é o ponto: saber que já se tentou o outro caminho vale tanto
quanto saber qual foi escolhido.

## Custo

`docs/adr/` **nunca** entra no contexto automático. É lido só quando alguém cita um ADR
por caminho, ou quando o `/docs` monta o documento de arquitetura.
