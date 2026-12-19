# Padrão de controles de segurança

Um arquivo por área. Carregue **só** as áreas presentes no escopo auditado.

| Área | Arquivo | Carregue quando o escopo tem |
|---|---|---|
| AUTH | `login.md` | login, sessão, token, senha, recuperação de conta |
| ACES | `acesso.md` | rota protegida, ID vindo do cliente, papel, multiempresa |
| API | `endpoints.md` | qualquer rota que recebe dado; GET, POST, upload, consulta |
| NAV | `navegador.md` | interface web, formulário, cookie, JavaScript do cliente |
| REDE | `transporte.md` | servidor exposto, proxy, TLS, WebSocket |
| DADO | `dados.md` | dado pessoal, financeiro, segredo, log, criptografia |
| INT | `integracoes.md` | chamada a API de terceiro, webhook, OAuth, URL fornecida pelo usuário |
| DEP | `../ai-supply-chain.md` | dependência nova ou atualizada |

## Níveis

- **1 — padrão.** Vale para todo projeto em que a área existe.
- **2 — sensível.** Soma-se ao 1 quando há dado pessoal, pagamento, saúde ou acesso administrativo.
  O `/review --deep` e o `/security --deploy` sempre aplicam 1 e 2.
- **Próprios do projeto.** Controles adicionais, exceções e o nível adotado ficam em
  `.spec/security.md`. Para ir além do nível 2, use o ASVS nível 3.

## Veredito por controle

`OK` (cite arquivo:linha) · `FALHA` · `NÃO SE APLICA` (diga por quê) · `NÃO VERIFICADO` (diga o que
falta: acesso ao painel, aplicação no ar, configuração do proxy).

Ausência de evidência não é `OK`.

Referência: OWASP ASVS 5.0.0 (CC BY-SA 4.0), coluna ASVS. A correspondência é por tema: cumprir
estes controles não equivale a uma certificação ou conformidade com o ASVS.
