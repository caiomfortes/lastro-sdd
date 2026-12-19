# INT — conexões entre APIs

Faça uma tabela das integrações: destino, quem inicia, credencial, dado enviado, dado recebido.

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| INT-01 | 1 | Chave de terceiro só no servidor | O navegador chama o seu backend, e ele chama o terceiro | o tráfego do navegador não contém a chave | 13.3.1 |
| INT-02 | 1 | Webhook confere assinatura antes de processar | HMAC sobre o corpo bruto, com comparação em tempo constante | assinatura ausente ou errada devolve 4xx e não altera nada | 13.2.1 |
| INT-03 | 1 | Webhook repetido não produz efeito duplicado | ID do evento gravado; data do evento conferida | reenviar o mesmo evento não gera segundo crédito | 2.3.3 |
| INT-04 | 1 | Resposta de terceiro é validada como entrada externa | Schema, tamanho e escape antes de gravar ou exibir | resposta malformada não derruba nem injeta | 2.2.1 |
| INT-05 | 1 | URL fornecida pelo usuário não alcança a rede interna (SSRF) | Lista de destinos; bloqueio de IP privado e de metadados da nuvem, após resolver o DNS | `http://169.254.169.254/` e `localhost` são recusados | 1.3.6 |
| INT-06 | 1 | Chamada de saída com tempo limite e sem seguir redirecionamento livre | `timeout` explícito; configuração de redirecionamento | terceiro lento não trava a aplicação | 15.3.2, 16.5.2 |
| INT-07 | 1 | OAuth com `state`, PKCE e endereço de retorno exato | Curinga em `redirect_uri` é FALHA; `nonce` conferido no OIDC | `state` trocado interrompe o login | 10.1.2, 10.2.1, 10.4.1, 10.5.1 |
| INT-08 | 1 | Token recebido é conferido: emissor, audiência e validade | `iss`, `aud`, `exp`; conta vinculada por `sub`, não por e-mail | token emitido para outro serviço é recusado | 9.2.1, 9.2.3, 10.5.2 |
| INT-09 | 2 | Credencial própria e permissão mínima por integração | Uma chave com acesso total para tudo é FALHA | a chave de leitura não grava | 13.2.2, 13.3.2 |
| INT-10 | 2 | Serviço interno autentica quem o chama | "Está na rede interna" não é autenticação; identidade do usuário é repassada | chamada interna sem credencial falha | 13.2.1 |
| INT-11 | 2 | Destinos externos declarados | Lista em `.spec/security.md`; saída restrita no servidor quando possível | destino fora da lista é bloqueado | 13.1.1, 13.2.4 |
