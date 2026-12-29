# Guia do Lastro SDD

Documentação para você, humano. Fica no repositório do fluxo e **não** é instalada no seu
projeto — por isso não custa nada no contexto do agente.

Visão geral do fluxo: abra o tutorial
[`i18n/pt-BR/kit/docs/lastro/index.html`](../../../i18n/pt-BR/kit/docs/lastro/index.html) no navegador ou leia a
[apresentação](../../../i18n/pt-BR/kit/docs/lastro/OVERVIEW.md). As duas vão junto para dentro de cada
projeto, em `docs/lastro/`, para quem chega ao time.

| Arquivo | Sobre |
|---|---|
| `01-getting-started.md` | instalar (sem sobrescrever nada), configurar a verificação, primeira feature |
| `02-commands.md` | cada comando, quando usar, o que esperar, e o que o cabeçalho das skills faz |
| `03-git-and-github.md` | termos de Git, ciclo de uma task, CI e templates |
| `04-models-and-limits.md` | modelo por sessão e por comando, como não queimar cota |
| `05-multi-agent.md` | subagentes, Codex com as mesmas skills, handoff |
| `06-security.md` | revisão básica e profunda, controles por área, scanners, servidor no ar, CI |
| `07-architecture-and-documentation.md` | requisitos não funcionais, domínio, ADRs, diagramas |
| `08-mcp-integrations.md` | GitHub via `gh`, MCPs e quanto eles custam |
| `09-files-and-scripts.md` | o que cada script contém, códigos de saída, limites e como personalizar |

Projeto novo ou existente: comece pelo 01. O que mudou em cada versão, e por quê:
`../../../CHANGELOG.pt-BR.md`.
