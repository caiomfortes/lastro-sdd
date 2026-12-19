# AUTH — login e sessão

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| AUTH-01 | 1 | Senha guardada com hash próprio para senha (argon2id, scrypt, bcrypt ou PBKDF2) | Procure a gravação da senha; MD5, SHA-1 e SHA-256 puros são FALHA | o valor no banco não é a senha nem um hash simples | 11.4.2 |
| AUTH-02 | 1 | Limite de tentativas no login, por conta e por origem | Middleware ou contador na rota de login; confira se vale para todas as réplicas | N senhas erradas seguidas passam a ser recusadas (429) | 6.3.1 |
| AUTH-03 | 1 | Resposta igual para usuário inexistente e senha errada | Compare mensagem, status e caminho de código dos dois casos | as duas respostas são idênticas, também no "esqueci a senha" | 16.5.1 |
| AUTH-04 | 1 | Sessão validada no servidor a cada requisição | Middleware cobre toda rota protegida; nenhuma confia em estado do cliente | rota protegida sem token devolve 401 | 7.2.1 |
| AUTH-05 | 1 | Novo identificador de sessão depois do login | Procure a regeneração da sessão | o cookie muda entre antes e depois do login | 7.2.4 |
| AUTH-06 | 1 | Logout invalida a sessão no servidor | Apagar só o cookie é FALHA | o token antigo é recusado depois do logout | 7.4.1 |
| AUTH-07 | 1 | Token com validade, e assinatura conferida com algoritmo fixo | `verify` e não `decode`; algoritmo em lista; `none` recusado | token expirado, adulterado ou com `alg: none` devolve 401 | 9.1.1, 9.1.2, 9.2.1 |
| AUTH-08 | 1 | Recuperação de senha com token aleatório, de uso único e curto | Gerador criptográfico; token marcado como usado; validade em minutos | usar o link duas vezes falha | 6.4.1, 6.4.3 |
| AUTH-09 | 1 | Senha de no mínimo 8 caracteres (15 recomendado), aceita 64 ou mais, recusa as mais comuns | Validação no servidor | "12345678" é recusada; frase longa é aceita | 6.2.1, 6.2.4, 6.2.9 |
| AUTH-10 | 1 | Sem conta ou senha padrão | Seeds, migrations e documentação de instalação | admin/admin não existe em produção | 6.3.2 |
| AUTH-11 | 2 | Segundo fator disponível, obrigatório para administradores | Fluxo de login e o de recuperação, que não pode contorná-lo | recuperar a senha não dispensa o segundo fator | 6.3.3, 6.4.3 |
| AUTH-12 | 2 | Expiração por inatividade e tempo máximo de sessão | Configuração da sessão e do refresh token | sessão parada além do limite exige novo login | 7.3.1, 7.3.2 |
| AUTH-13 | 2 | Nova autenticação antes de trocar e-mail, senha ou segundo fator | Rota de alteração de conta | trocar e-mail sem informar a senha falha | 7.5.1 |
| AUTH-14 | 2 | Conta desativada perde o acesso na hora | Sessões e tokens ligados à conta são revogados | token de usuário desativado devolve 401 | 7.4.2 |
| AUTH-15 | 2 | Tentativas de login, com êxito ou não, são registradas sem a senha | Chamada de log no fluxo de login | a falha gera registro com data, conta e origem | 16.3.1 |
