# Produto

> **O documento que responde "o que é isto?".** Escrito em prosa, para pessoas.
> Carregado no `/spec` e no `/plan` — nunca em toda sessão.
>
> **A pergunta de fronteira:** *isso muda quando eu acrescento uma feature?*
> Se muda, é da feature. Se não muda, é do produto.
> Requisito de comportamento (`REQ-`) **nunca** entra aqui — ele vive no spec da feature.
>
> Teto de referência: 200 linhas. Estourar não é erro, é sinal de revisar: quase sempre
> significa que algo de feature vazou para cá.

## O problema

_(Um ou dois parágrafos. O que é ruim hoje, para quem, e por quê. Não fale de solução
ainda — descrever o problema sem a solução é o que revela se ele foi entendido.)_

—

## A solução, em linhas gerais

_(O que o sistema faz, em linguagem de usuário. Sem tecnologia, sem arquitetura.
Alguém de fora deve entender lendo isto.)_

—

## Para quem

_(Descreva cada ator: quem é, o que quer, e o que nunca deveria conseguir fazer.
A última parte vira regra de autorização depois, e é a que ninguém escreve.)_

**[Ator]** — —

## Jornadas principais

> O caminho completo do usuário, atravessando várias features. É isto que transforma
> um conjunto de pastas numeradas em algo compreensível.

**[Nome da jornada]** — _(dois ou três períodos narrando o caminho, citando as features
que ele atravessa: `003-cadastro` → `005-agenda` → `007-pagamento`)_

## Fora de escopo

> O que decidimos **não** fazer, e por quê. Esta seção economiza a mesma discussão
> repetida cinco vezes.

- —

## Restrições do produto

> Prazo, orçamento, público, dispositivo, idioma, conformidade. Ainda não é técnico —
> restrição técnica vive em `constitution.md`.

- —

## Requisitos não funcionais globais

> Valem para **todas** as features. A feature herda estes e lista apenas o que é
> específico dela. Não repita: repetição é como o spec monolítico da v2 inchou.

| ID | Requisito | Verificação |
|---|---|---|
| NFR-G-001 | — | — |

## Como saber se deu certo

_(O que precisa ser verdade para isto ter valido a pena. Pode ser número ou não.)_

—
