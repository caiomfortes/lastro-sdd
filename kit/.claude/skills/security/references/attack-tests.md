# Testes de ataque

Escreva como testes normais do projeto. Cada arquivo de `controles/` traz, na coluna "Teste", o
resultado esperado do controle. Nome: REQ da feature, se houver, e o ID do controle.

```
test_f007_req_021_aces_01_pedido_de_outro_usuario_retorna_404
test_sec_api_07_login_bloqueia_apos_limite
```

## Conjunto mínimo por tipo de rota

| Rota | Testes |
|---|---|
| Qualquer rota protegida | sem token; token expirado; token adulterado (AUTH-04, AUTH-07) |
| Recebe ID | usuário A com recurso de B, em GET, PUT, PATCH e DELETE (ACES-01, ACES-04) |
| Administrativa | usuário comum (ACES-03) |
| Cria ou altera | campo privilegiado no corpo; preço ou dono alterado (ACES-05, NAV-01) |
| Aceita texto | aspas, `{"$ne": null}`, `../`, `<img onerror>` (API-05, API-06, NAV-04) |
| Login, recuperação, cadastro | repetição até 429; resposta igual para conta inexistente (API-07, AUTH-03) |
| Lista | `limit` excessivo; itens de outra organização (API-08, ACES-09) |
| Upload | conteúdo diferente da extensão; tamanho acima do limite (API-10) |
| Webhook | sem assinatura; assinatura errada; evento repetido (INT-02, INT-03) |
| Recebe URL | `localhost`, `169.254.169.254`, redirecionamento para IP interno (INT-05) |
| Paga, resgata ou reserva | duas requisições simultâneas; etapa pulada (API-12, API-13) |
| Usa cookie de sessão | POST com outra origem (NAV-05) |

Autorização se testa em integração, com banco e middleware reais. Com mock, o teste passa mesmo
quando a verificação não existe.

Estes testes rodam só contra o ambiente local ou de teste do próprio projeto.
