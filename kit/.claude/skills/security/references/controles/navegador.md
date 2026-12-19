# NAV — o que o navegador permite alterar

Tudo que roda no navegador pode ser lido e alterado pelo usuário: JavaScript, HTML, campos
ocultos, requisições, cookies sem proteção e armazenamento local. Ofuscar ou cifrar no cliente
não protege, porque a chave vai junto. A pergunta de cada item é: **o servidor repete esta
verificação?**

| ID | Nível | Controle | Como verificar no código | Teste | ASVS |
|---|---|---|---|---|---|
| NAV-01 | 1 | Preço, desconto, papel, dono e status são calculados no servidor | Compare o que o formulário envia com o que o servidor usa, incluindo campos ocultos e desabilitados | enviar `preco: 1` não muda a cobrança | 2.2.2, 8.3.1 |
| NAV-02 | 1 | Dado que o usuário não pode ver não é enviado | Esconder por CSS ou por `if` no cliente é FALHA; veja também estado inicial embutido na página | o HTML e o JSON não contêm o campo | 8.2.3, 15.3.1 |
| NAV-03 | 1 | Nenhum segredo no código do cliente | `VITE_`, `NEXT_PUBLIC_`, `REACT_APP_`; procure também no build gerado | busca no diretório de build não encontra chaves privadas | 13.3.1 |
| NAV-04 | 1 | Dado do usuário exibido com escape | `innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `\|safe`; links `javascript:` | `<img src=x onerror=alert(1)>` aparece como texto | 1.2.1, 3.2.2 |
| NAV-05 | 1 | Proteção contra CSRF quando a sessão usa cookie | Token anti-CSRF ou conferência de Origin, além de `SameSite`; procure `csrf_exempt` | POST vindo de outra origem é recusado | 3.5.1 |
| NAV-06 | 1 | Cookie de sessão com `HttpOnly`, `Secure` e `SameSite` | Configuração do framework em produção | cabeçalho `Set-Cookie` traz os três | 3.3.1, 3.3.2, 3.3.4 |
| NAV-07 | 1 | CORS com lista fixa de origens | Origem refletida com `credentials: true` é FALHA grave | origem desconhecida não recebe `Access-Control-Allow-Origin` | 3.4.2 |
| NAV-08 | 1 | Dado sensível fora de `localStorage`, `sessionStorage` e IndexedDB | Exceto token de sessão, se o risco for aceito em `.spec/security.md`; prefira cookie `HttpOnly` | o armazenamento não contém dado pessoal | 14.3.3 |
| NAV-09 | 1 | Logout limpa os dados do cliente | Estado em memória, armazenamento, cache de service worker | depois do logout, o botão voltar não exibe dados | 14.3.1 |
| NAV-10 | 1 | Redirecionamento só para destino permitido | Parâmetros `next`, `returnUrl`, `redirect` | `?next=https://outro.example` é ignorado | 3.7.2 |
| NAV-11 | 2 | `Content-Security-Policy`, `X-Content-Type-Options`, `Referrer-Policy` e `frame-ancestors` | Cabeçalhos no servidor ou no proxy; `unsafe-inline` enfraquece a CSP | `./scripts/http-check.sh` | 3.4.3 a 3.4.6 |
| NAV-12 | 2 | `postMessage` confere a origem | `addEventListener('message'` sem checar `event.origin` é FALHA | mensagem de outra origem é ignorada | 3.5.5 |
| NAV-13 | 2 | Código-fonte original (source map) fora do acesso público | Configuração do build | `arquivo.js.map` não responde em produção | 13.4.5 |
| NAV-14 | 2 | Script de terceiro limitado e sem acesso a dado sensível | Lista de scripts externos; integridade (SRI) quando a versão é fixa | página de pagamento só carrega scripts da lista | 14.2.3 |
