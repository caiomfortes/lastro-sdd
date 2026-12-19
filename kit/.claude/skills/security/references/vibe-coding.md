# As cinco falhas típicas de app feito com IA

> Carregado só quando `/security` roda.
>
> Estas cinco não são as vulnerabilidades mais exóticas. São as que aparecem repetidamente
> em aplicação gerada por IA, e por um motivo específico: **ninguém pede "e deixa trancado"**.
> O modelo faz o que foi pedido. Segurança não tem resultado visual, então não entra no prompt.

---

## 1. RLS desligado no Supabase / Firebase

**O que é.** Nesses serviços, o banco fala **direto com o navegador**, sem servidor no
meio filtrando nada. Row Level Security é a regra que diz "esse usuário só vê os dados
dele". Ela **vem desligada por padrão**. Sem ela, qualquer pessoa com o console do
navegador aberto lê a tabela inteira.

**Como detectar.**

```
grep -rn "createClient\|supabase\|firebase" --include=*.{ts,js,tsx,jsx} src/ | head
```

Se o cliente é instanciado no frontend, cada tabela consultada precisa de RLS ligado.
Peça ao usuário a lista de tabelas e confirme uma a uma — isso não dá para verificar
pelo código, só no painel ou nas migrations.

**Correção.**

```sql
ALTER TABLE public.sua_tabela ENABLE ROW LEVEL SECURITY;
```

Isso fecha a porta para quem não está logado. Depois configure as *policies* por usuário.

**A regra que não se negocia:** a chave `service_role` **nunca** vai para o frontend.
Ela ignora todo o RLS. No navegador, só a `anon`.

Houve um caso em que uma falha desse tipo expôs dados de mais de 170 aplicativos de uma
vez. Uma linha de SQL resolvia.

---

## 2. Autorização decidida no frontend

**O que é.** A permissão é verificada no navegador — um `if` que esconde o botão de admin,
uma rota que não aparece no menu. O usuário abre o inspetor, muda o estado, e vira admin.

**Como detectar.**

```
grep -rn "isAdmin\|role ===\|user.role\|hasPermission" --include=*.{ts,tsx,js,jsx} src/
```

Para cada ocorrência, pergunte: **essa mesma verificação existe no servidor?** Se a
resposta for "o frontend não deixa chegar lá", é falha.

**Correção.** Esconder no frontend é experiência do usuário. Bloquear no servidor é
segurança. As duas coisas precisam existir, e a do servidor é a que conta.

---

## 3. Rota que busca por ID sem checar o dono (IDOR)

**O que é.** `GET /api/pedidos/123` devolve o pedido 123 para quem estiver autenticado,
sem verificar se o pedido é daquele usuário. O atacante troca o número e lê tudo.

É o **item número 1** da OWASP API Security Top 10, sob o nome *Broken Object Level
Authorization*. Não é falha obscura: é a mais comum de todas em API.

**Como detectar.** Liste todo endpoint que recebe um identificador e confira se a consulta
filtra pelo usuário:

```python
# errado — autenticado, mas não autorizado
pedido = Pedido.objects.get(id=pedido_id)

# certo — o filtro carrega a autorização
pedido = Pedido.objects.get(id=pedido_id, usuario=request.user)
```

Atenção especial a rotas aninhadas (`/clinicas/5/pacientes/9`), onde é comum checar o
primeiro ID e esquecer o segundo.

**Correção.** Filtro por dono na própria consulta, e um teste que tenta acessar o recurso
de outro usuário e espera 403 ou 404.

---

## 4. Chave secreta exposta

**O que é.** Quando o frontend é compilado, **toda variável de ambiente vira JavaScript
que qualquer pessoa lê no inspetor**. Prefixos como `VITE_`, `NEXT_PUBLIC_` e `REACT_APP_`
são, por definição, públicos. Muita gente acha que escondeu.

Só em 2024 vazaram cerca de 24 milhões de segredos no GitHub, e o tempo médio entre um
commit e a coleta por bot é de poucos minutos. Não é um atacante te vigiando: são robôs
varrendo o GitHub inteiro, o dia todo.

**Como detectar.**

```
gitleaks detect --source . -v
grep -rn "VITE_.*\(KEY\|SECRET\|TOKEN\)\|NEXT_PUBLIC_.*\(KEY\|SECRET\)" src/
git ls-files | grep -E '(^|/)\.env($|\.)' | grep -v example
```

**Correção — padrão BFF (Backend for Frontend).** O frontend nunca fala com a API de
terceiro. Ele fala com um endpoint **seu**, e o seu servidor, que ninguém abre no inspetor,
guarda a chave.

```
navegador → seu backend (guarda a chave) → API de terceiro
```

E `.env` no `.gitignore` **antes** do primeiro commit, não depois.

**Se uma chave apareceu, ela está vazada.** Apagar o commit não resolve: o histórico
guarda, e provavelmente já foi coletada. Revogue e gere outra.

---

## 5. Confiar em tudo que digitam

**O que é.** Input sem validação vira XSS. Upload sem checagem de tipo vira execução de
arquivo arbitrário. Endpoint sem rate limit vira força bruta.

**Como detectar.**

```
grep -rn "dangerouslySetInnerHTML\|v-html\|innerHTML *=" src/
grep -rn "upload\|multipart\|FileField\|multer" --include=*.{py,ts,js} .
```

Para cada endpoint que recebe dado: existe schema de validação? Existe limite de tamanho?

**Correção.**

- Validação por schema no servidor (zod, pydantic, serializer). O frontend valida para
  o usuário; o servidor valida para a segurança.
- Upload: checar tipo real do arquivo, não a extensão nem o `Content-Type` enviado.
  Limitar tamanho. Guardar fora da raiz servida publicamente.
- Rate limit em login, recuperação de senha, verificação e qualquer endpoint caro.
- Escapar dado do usuário antes de renderizar.

---

## Prompt de auditoria rápida

Quando o usuário quiser só uma passada rápida, sem instalar nada:

> Revise este código atrás das cinco falhas mais comuns em app gerado por IA:
> (1) tabelas de Supabase/Firebase sem RLS; (2) autorização decidida no frontend em vez
> do servidor; (3) rotas que buscam por ID sem checar o dono; (4) segredos expostos no
> código ou no bundle; (5) input sem validação e upload sem checar tipo.
> Liste cada achado com arquivo, linha e correção.

---

## Sobre as estatísticas

Levantamentos de fornecedores de segurança relatam taxas altas de falha em aplicações
feitas com IA — na casa de 45% a 98% dependendo da metodologia e do critério. Esses
números vêm de empresas que vendem segurança e variam demais entre si para serem citados
como fato preciso.

O que é bem sustentado, e suficiente: **a taxa é alta o bastante para que auditar não seja
opcional.** Use os números para decidir auditar, não para assustar ninguém em relatório.
