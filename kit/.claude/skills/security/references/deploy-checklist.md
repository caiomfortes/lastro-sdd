# Checklist de publicação

> Lido pelo `/security --deploy`, **além** dos controles de nível 1 e 2 das áreas presentes.
> Vereditos: `OK` · `FALHA` · `NÃO SE APLICA` · `NÃO VERIFICADO`. Nunca `OK` por dedução.

## Aplicação no ar
- [ ] `./scripts/http-check.sh https://... --externo` sem `FALHA`
- [ ] Limite de requisições ativo no ambiente publicado, e não só no local
- [ ] RLS ou Security Rules conferidas no painel, tabela por tabela
- [ ] Banco, cache e painéis fora da internet pública

## Segredos
- [ ] Segredos de produção diferentes dos de desenvolvimento
- [ ] `gitleaks` sem achados no histórico inteiro
- [ ] Build do cliente sem chave privada (busque no diretório gerado)

## Cadeia de suprimentos
- [ ] Lockfile versionado e CI instalando a partir dele
- [ ] Vulnerabilidade alta ou crítica em produção resolvida, ou aceita em `.spec/security.md`

## Operação
- [ ] Log de login e de acesso negado funcionando, com alerta
- [ ] Cópia de segurança restaurada em teste ao menos uma vez
- [ ] Responsável e passos definidos para revogar cada segredo
- [ ] Nenhuma exceção vencida em `.spec/security.md`

## Processo
- [ ] CI de segurança verde no último PR
- [ ] Achados viraram task com teste de regressão
