# API — endpoints, métodos e abuso

Comece pelo inventário: método, caminho, público ou protegido, corpo aceito, limite.

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| API-01 | 1 | GET não altera estado | Rotas GET que gravam, apagam ou enviam são FALHA: links, pré-carregamento e robôs as disparam | nenhum GET muda o banco | 3.5.3 |
| API-02 | 1 | Dado sensível não vai na URL | Token, CPF, e-mail ou senha em query string ficam em histórico, log e cabeçalho Referer | login e busca por documento usam o corpo | 14.2.1 |
| API-03 | 1 | Cada rota aceita só os métodos previstos | `app.all`, rota sem restrição de método, cabeçalho de troca de método (`X-HTTP-Method-Override`) | método não previsto devolve 405 | 3.5.3, 13.4.4 |
| API-04 | 1 | Entrada validada por schema no servidor | Tipo, tamanho, faixa e formato; corpo, query, caminho e cabeçalho | tipo errado devolve 4xx, nunca 500 | 2.2.1, 2.2.2 |
| API-05 | 1 | Consulta parametrizada | Concatenação em SQL, ORDER BY dinâmico, `raw`; em NoSQL, objeto vindo do corpo | aspas e `{"$ne": null}` não alteram a consulta | 1.2.4 |
| API-06 | 1 | Entrada não chega a comando, caminho de arquivo ou `eval` | `exec`, `system`, `open` com valor do usuário | `../` e `;` são recusados | 1.2.5, 1.3.2, 5.3.2 |
| API-07 | 1 | Limite de requisições em login, recuperação, cadastro, envio de e-mail ou SMS e rotas caras | Limite por conta e por IP; contador compartilhado entre réplicas; IP real obtido de proxy confiável | exceder o limite devolve 429 | 2.4.1, 6.3.1, 15.3.4 |
| API-08 | 1 | Tamanho de corpo, página e lote limitado | Limite do servidor e valor máximo de `limit` | `limit=100000` é reduzido; corpo grande devolve 413 | 5.2.1, 15.2.2 |
| API-09 | 1 | Erro genérico para o cliente, detalhe só no log | Tratador global; stack trace, SQL ou caminho na resposta é FALHA | erro forçado não traz detalhe interno | 16.5.1 |
| API-10 | 1 | Upload confere conteúdo, extensão e tamanho; nome é gerado pelo servidor | Validar só `Content-Type` é FALHA; pasta pública não executa arquivo | HTML renomeado para .png é recusado | 5.2.1, 5.2.2, 5.3.1 |
| API-11 | 1 | Sem rota esquecida: versão antiga, depuração, documentação interna, métricas | Compare o inventário com as rotas registradas | `/debug`, `/metrics` e versões antigas não respondem em público | 13.4.5, 15.2.3 |
| API-12 | 2 | Fluxo de negócio resiste a repetição e a concorrência | Pagamento, cupom e estoque com transação, trava ou chave de idempotência | duas requisições simultâneas não gastam o saldo duas vezes | 2.3.3, 2.3.4 |
| API-13 | 2 | Etapas não podem ser puladas | Servidor guarda a etapa; não confia na ordem das telas | chamar "concluir" sem "pagar" falha | 2.3.1 |
| API-14 | 2 | GraphQL com limite de profundidade e custo, introspecção desligada em produção | Configuração do servidor; lote de mutações de login | consulta muito aninhada é recusada | 4.3.1, 4.3.2 |
| API-15 | 2 | Falha não libera acesso | `catch` que segue adiante; serviço de permissão fora do ar deve negar | com o serviço indisponível, o acesso é negado | 16.5.3 |
