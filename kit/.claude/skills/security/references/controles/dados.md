# DADO — vazamento e criptografia

Liste primeiro os dados sensíveis do escopo e siga cada um: entrada, banco, log, resposta, cópia
de segurança, terceiros. Vazamento costuma ocorrer nos caminhos secundários.

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| DADO-01 | 1 | Segredo fora do código, do histórico e das imagens | gitleaks no histórico inteiro; `Dockerfile` e CI | `security-scan.sh --quick` sem achados | 13.3.1 |
| DADO-02 | 1 | Log sem senha, token, documento, cartão ou corpo inteiro | Chamadas de log com `req.body`, `headers` ou objeto de usuário; ferramenta de erros e de análise | login e erro não gravam o valor sensível | 16.2.5 |
| DADO-03 | 1 | Resposta com dado pessoal não fica em cache | `Cache-Control: no-store`; regras de CDN por rota | a resposta autenticada traz `no-store` | 14.2.2, 14.3.2 |
| DADO-04 | 1 | Arquivo privado não fica em endereço público | Bucket, pasta estática; URL assinada com validade curta e autorização na emissão | o link expira; acesso sem sessão falha | 8.2.2 |
| DADO-05 | 1 | Dado real fora de testes, seeds e ambientes de teste | Fixtures, dumps no repositório | fixtures só têm dado fictício | 14.2.4 |
| DADO-06 | 1 | Valor secreto gerado com gerador criptográfico | `Math.random`, `random` e data em token são FALHA | tokens não são sequenciais | 11.5.1 |
| DADO-07 | 1 | Cifra autenticada e de biblioteca conhecida (AES-GCM, ChaCha20-Poly1305) | ECB, DES, RC4, CBC sem autenticação ou algoritmo próprio são FALHA; IV nunca repetido | alterar um byte do texto cifrado causa erro | 11.2.1, 11.3.1, 11.3.2, 11.3.3 |
| DADO-08 | 1 | Chave separada do dado cifrado, e só no servidor | Chave no código, no cliente, no mesmo banco ou na mesma cópia de segurança é FALHA | acesso ao banco não basta para decifrar | 13.3.1, 13.3.2 |
| DADO-09 | 1 | Decifrar exige autorização | Rota que devolve texto claro segue ACES-01; erro de decifragem é genérico | usuário sem permissão não recebe o texto claro | 8.2.2 |
| DADO-10 | 2 | Dado sensível cifrado em repouso e nas cópias de segurança | Configuração do banco e do armazenamento; campo mais crítico cifrado na aplicação | leitura direta da tabela não mostra o valor | 14.2.4 |
| DADO-11 | 2 | Rotação de chave prevista | Versão da chave junto do dado; procedimento escrito | dado antigo é lido depois da troca | 11.1.1, 11.2.2 |
| DADO-12 | 2 | Retenção e exclusão definidas (LGPD) | Rotina de exclusão alcança cópias, índice de busca e terceiros | excluir a conta remove ou anonimiza em todos os lugares | 14.2.4 |
| DADO-13 | 2 | Dado pessoal não é enviado a análise, anúncio ou IA de terceiro sem decisão registrada | SDKs e chamadas externas; parâmetros enviados | a chamada externa não contém o campo | 14.2.3 |
