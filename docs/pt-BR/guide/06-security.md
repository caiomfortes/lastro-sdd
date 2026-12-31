# 6. Revisão e segurança

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.

## Onde a segurança entra no ciclo

| Etapa | O que acontece |
|---|---|
| o primeiro `/start` | define o nível do projeto (1 ou 2) em `.spec/security.md` |
| `/spec` | identifica as áreas tocadas e transforma as decisões em requisitos |
| `/plan` | define o teste de cada requisito de segurança |
| `/task` | escreve o teste antes do código |
| `/review` | segurança mínima, áreas tocadas e busca de segredos |
| `/review --deep` | auditores de segurança em paralelo, pelos controles das áreas tocadas |
| CI | segredos e análise estática em cada PR |
| `/security --deploy` | aplicação inteira e servidor no ar, antes de publicar |

## Revisão básica e profunda

| | `/review` | `/review --deep` |
|---|---|---|
| Subagentes | `reviewer` | `reviewer` e até três `security-auditor` |
| Segurança | 7 itens mínimos | controles de nível 1 e 2 das áreas tocadas |
| Scanners | segredos | todos os instalados |
| Use em | toda task | login, permissão, pagamento, dado pessoal, integração, handoff, fim de feature |

Cada auditor recebe um grupo de áreas, em contexto próprio: AUTH e ACC; API, WEB e NET; DATA, INT
e DEP. Grupo sem área tocada não é disparado. Dividir evita que uma lista de 90 itens seja conferida
superficialmente por um agente só. O custo cresce com o número de auditores.

Até a 3.5, o `--deep` executava a skill `security` na conversa principal, junto com o código recém
escrito. Não havia subagente de segurança.

## Padrão de controles

Sete áreas e 90 controles, em `.claude/skills/security/references/controls/`. Cada um tem ID, nível,
forma de verificação, teste esperado e o item correspondente do OWASP ASVS 5.0.

| Área | Cobre |
|---|---|
| **AUTH** | senha, tentativas, sessão, token, recuperação de conta, segundo fator |
| **ACC** | dono do objeto, papel, campos que o cliente não pode gravar ou ver, isolamento entre empresas |
| **API** | GET sem efeito, dado fora da URL, métodos, validação, injeção, limite de requisições, upload, concorrência |
| **WEB** | preço e papel recalculados no servidor, dado oculto enviado, segredo no JavaScript, XSS, CSRF, CORS, cookies |
| **NET** | HTTPS, HSTS, TLS, validação de certificado, arquivos expostos, proxy |
| **DATA** | logs, cache, arquivos, criptografia, chaves, retenção |
| **INT** | chaves de terceiros, webhook, SSRF, OAuth, tempo limite |

Dependências e riscos próprios de agentes (DEP) ficam em `ai-supply-chain.md`.

### O que o navegador permite alterar

O usuário controla tudo o que roda no navegador. Com as ferramentas do próprio navegador, ele lê e
muda JavaScript, campos ocultos, requisições e armazenamento local, e pode repetir uma requisição
trocando GET por POST, o ID ou o preço.

- Validação no cliente melhora o uso; a que protege é a do servidor (WEB-01, API-04).
- Esconder um campo na tela não o protege: se foi enviado, pode ser lido (WEB-02, ACC-06).
- Dado cifrado no cliente não está protegido se a chave também foi enviada (WEB-03, DATA-08).
- Se o servidor decifra e devolve o valor, a rota precisa conferir quem pede (DATA-09).

### GET e POST

GET não deve alterar dados: links, pré-carregamento e robôs o disparam (API-01). Parâmetros de URL
ficam em histórico e logs, então dado sensível vai no corpo (API-02). POST não é proteção por si só:
continua exigindo autenticação, dono, validação e, com cookie, proteção contra CSRF (WEB-05).

## Ir além do padrão

Edite `.spec/security.md`:

- **Nível:** 2 quando há dado pessoal, pagamento, saúde ou acesso administrativo.
- **Controles próprios:** linhas com prefixo `PROJ-`, por exemplo uma exigência contratual.
- **Exceções:** controle não atendido, com motivo, responsável e validade. Vencida, volta a ser falha.

Para setores regulados, use o ASVS nível 3 como fonte e contrate teste de invasão. O fluxo não
substitui nenhum dos dois.

## Vereditos

`OK` exige arquivo e linha. O que depende do painel do provedor ou do servidor no ar recebe
`NÃO VERIFICADO`, com a forma de verificar. No `--deploy`, havendo item de nível 1 não verificado, a
resposta é "não confirmado".

## Servidor no ar

```bash
./scripts/http-check.sh http://localhost:3000 --limit /api/login
./scripts/http-check.sh https://meu-app.com --external
```

Use `--external` só em servidor seu ou com autorização. Para varredura mais ampla, o OWASP ZAP:

```bash
docker run -t ghcr.io/zaproxy/zaproxy zap-baseline.py -t https://meu-app.com
```

## Scanners

Opcionais. O `security-scan.sh` usa os instalados e lista os ausentes; nunca instala.

| Ferramenta | Para quê | Instalação |
|---|---|---|
| gitleaks | segredos | `brew install gitleaks` |
| osv-scanner | dependências | `brew install osv-scanner` |
| opengrep | análise de código | [releases](https://github.com/opengrep/opengrep/releases) |
| bandit | código Python | no ambiente do projeto |

Instale ao menos o gitleaks. Sem ele, `--quick` sai com código 3, e a ausência de segredos não está
confirmada. Segredo encontrado deve ser revogado: apagar o commit não basta.

## CI

`.github/workflows/security.yml` roda, em cada PR:

- **gitleaks** no histórico inteiro, com o valor ocultado. Binário direto, porque a action exige
  licença em repositório de organização.
- **opengrep**. Severidade `ERROR` reprova; o restante vai para o relatório.
- **osv-scanner**, que avisa sobre dependência vulnerável e gera a lista de dependências (SBOM, em
  CycloneDX), guardada como `sbom` em "Artifacts" da execução. Sem lockfile, não há lista.

A versão e o SHA-256 de cada ferramenta ficam no início do arquivo. Atualize os dois juntos, de forma
deliberada.

## Riscos próprios de código escrito por agente

1. **Pacote inexistente.** O agente sugere um nome plausível, que alguém pode ter registrado com
   código malicioso. Instalação de pacote pede confirmação.
2. **Instrução escondida.** Texto em issue, página ou README que tenta comandar o agente. Conteúdo de
   terceiros é tratado como dado.
3. **Segredo no contexto.** A leitura de `.env`, `*.pem` e `*.key` é bloqueada por permissão.

## Depois do achado

- **Corrigir:** requisito no spec, task no board e teste de regressão citando o controle.
- **Aceitar:** linha em "Exceções" de `.spec/security.md`, com validade.
