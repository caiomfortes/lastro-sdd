# referencias/

Material de apoio do projeto. **Nada aqui é lido automaticamente** — nenhum agente abre
esta pasta sozinho. O `/spec` lista os nomes dos arquivos e pergunta antes de abrir
qualquer um, porque imagem e documento longo custam caro no contexto.

```
referencias/
├── design/      wireframes, prints de tela, mockups
├── docs/        regras de negócio, contratos, especificações recebidas
└── exemplos/    JSONs, payloads de API, estruturas de dados
```

## Como usar

Referencie explicitamente com `@`:

```
@referencias/design/tela-exportacao.png implemente essa tela
@referencias/docs/regras-cobranca.md use essas regras no /spec
```

Imagens também podem ser coladas ou arrastadas direto no chat.

PDFs: converta antes, PDF cru é caro de ler.

```bash
pdftotext documento.pdf referencias/docs/documento.txt
```

## Convenções

- Nomes em kebab-case: `tela-cadastro.png`, `regras-pagamento.md`
- Um arquivo por assunto. Documento de 80 páginas: quebre por seção.
