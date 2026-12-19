# ACES — autorização

Autenticação diz quem é. Autorização diz se pode. Scanners não detectam falta de autorização:
esta área é sempre leitura manual. Liste as rotas do escopo e preencha uma linha para cada uma.

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| ACES-01 | 1 | Toda rota que recebe ID confere o dono do objeto | A consulta filtra por usuário ou organização, não só por ID | usuário A pede o recurso de B: 403 ou 404 | 8.2.2 |
| ACES-02 | 1 | Rota aninhada confere todos os níveis | Em `/empresas/5/pedidos/9`, o pedido 9 pertence à empresa 5? | combinar empresa própria com pedido alheio falha | 8.2.2 |
| ACES-03 | 1 | Função administrativa exige papel, no servidor | Verificação na rota ou no serviço, não só no menu | usuário comum chama a rota de admin: 403 | 8.2.1, 8.3.1 |
| ACES-04 | 1 | Regra vale para todos os métodos da rota | GET protegido e PUT ou DELETE esquecidos são FALHA | repetir o teste de ACES-01 com GET, PUT, PATCH e DELETE | 8.2.1 |
| ACES-05 | 1 | Cliente não escreve campo privilegiado | Lista de campos aceitos; `{...req.body}` e `fields = '__all__'` são suspeitos | enviar `role`, `is_admin`, `user_id` ou `saldo` não tem efeito | 8.2.3, 15.3.3 |
| ACES-06 | 1 | Resposta só traz campos permitidos a quem pede | Serializer explícito; devolver o registro inteiro é FALHA | o JSON não contém hash, token ou campo interno | 8.2.3, 15.3.1 |
| ACES-07 | 1 | Acesso negado por padrão | Rota nova nasce protegida; as públicas estão em lista | rota sem anotação devolve 401 | 8.2.1 |
| ACES-08 | 1 | Banco acessado direto do navegador tem regra por linha | RLS ou Security Rules em cada tabela; `service_role` só no servidor | a chave pública não lê registro de outro usuário | 8.2.2 |
| ACES-09 | 2 | Isolamento entre organizações em consultas, cache, filas e arquivos | Chave de cache e caminho de arquivo incluem a organização | organização A não obtém dado de B por nenhum desses caminhos | 8.4.1 |
| ACES-10 | 2 | Exportação, busca, relatório e download seguem a mesma regra | São os caminhos mais esquecidos; confira cada um | exportação de A não contém linhas de B | 8.2.2 |
| ACES-11 | 2 | Acesso negado é registrado | Log na recusa, com usuário, recurso e origem | recusa gera registro | 16.3.2 |
