# REDE — HTTPS e configuração do servidor

Parte destes itens fica no proxy, na CDN ou no provedor, fora do repositório. Se não houver
arquivo de configuração, o veredito é `NÃO VERIFICADO`, com o comando para o usuário rodar:
`./scripts/http-check.sh https://endereco --externo`.

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| REDE-01 | 1 | Todo acesso externo por HTTPS | URLs `http://` no código e nas configurações | a página em HTTP redireciona para HTTPS | 12.2.1 |
| REDE-02 | 1 | API não redireciona HTTP para HTTPS em silêncio | O redirecionamento esconde que o cliente enviou o token em texto claro; a API deve recusar | chamada HTTP à API falha, sem redirecionar | 4.1.2 |
| REDE-03 | 1 | HSTS de pelo menos 1 ano | `Strict-Transport-Security` no servidor ou no proxy | cabeçalho presente | 3.4.1 |
| REDE-04 | 1 | Só TLS 1.2 e 1.3 | Configuração do proxy ou do provedor | conexão com TLS 1.1 é recusada | 12.1.1 |
| REDE-05 | 1 | Certificado sempre validado nas chamadas de saída | `verify=False`, `rejectUnauthorized: false`, `InsecureSkipVerify`, `NODE_TLS_REJECT_UNAUTHORIZED=0` são FALHA | certificado inválido interrompe a chamada | 12.3.2 |
| REDE-06 | 1 | Depuração desligada em produção | `DEBUG`, `NODE_ENV`, modo de desenvolvimento do framework | página de erro não mostra depuração | 13.4.2 |
| REDE-07 | 1 | `.git`, `.env`, cópias de segurança e listagem de diretório inacessíveis | Regras do servidor; pasta pública | `/.git/HEAD` e `/.env` devolvem 404 | 13.4.1, 13.4.3 |
| REDE-08 | 2 | WebSocket por `wss`, com Origin e autenticação conferidos | Verificação no handshake e autorização por mensagem | conexão de outra origem é recusada | 4.4.1, 4.4.2 |
| REDE-09 | 2 | Cabeçalhos de proxy aceitos só do proxy | `X-Forwarded-For`, `X-Real-IP`; `trust proxy` sem limite | forjar o cabeçalho não contorna o limite de requisições | 4.1.3, 15.3.4 |
| REDE-10 | 2 | Tráfego interno cifrado: banco, cache, filas, serviços | String de conexão com TLS exigido | conexão sem TLS é recusada | 12.3.1, 12.3.3 |
| REDE-11 | 2 | Banco e painéis administrativos fora da internet pública | Compose, Terraform, regras de rede; portas publicadas | porta do banco não responde de fora | 13.4.5 |
