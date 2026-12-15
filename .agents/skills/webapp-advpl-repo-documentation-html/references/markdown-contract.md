# Contrato de Markdown lido pelo viewer

O `build-advpl-docs-viewer.ps1` **não interpreta o fonte ADVPL/TLPP**. Ele lê apenas os
arquivos `.md` já produzidos pela skill `webapp-advpl-repo-documentation-generator` e extrai
metadados por padrões de seção. Quanto mais fiel o Markdown for ao formato abaixo, mais rico
fica o viewer. Seções ausentes degradam graciosamente (campos ficam vazios, sem erro).

O formato abaixo continua sendo o **canônico**. Por compatibilidade, o viewer também aceita as
variantes emitidas hoje pelo gerador oficial, incluindo valores envolvidos por inline code como
`` `valor` `` ou `` ``valor`` ``, e rótulos alternativos como `Tipo identificado` e
`Linhas analisadas`.

## Comentários HTML

Blocos `<!-- ... -->` são descartados antes de qualquer extração. O gerador oficial abre cada
`.md` com um bloco `AVISO PARA AGENTES DE IA`, invisível em renderizadores Markdown e dirigido
a agentes de IA que leem o arquivo cru. O viewer o remove do campo `content` (aba **Markdown**)
e do texto de busca, para que ele não apareça para humanos nem polua os resultados.

## Cabeçalho — `## Fonte original`

```markdown
## Fonte original
- Caminho: [server/src/pedido.routes.tlpp](../../../server/src/pedido.routes.tlpp)
- Tipo: Mapa de rotas REST
- Linhas: 420
- Última modificação da documentação: 14/05/2026 09:30:00
```

Exemplo compatível com a saída atual do gerador:

```markdown
## Fonte original
- Caminho: [``server/src/pedido.routes.tlpp``](../../../server/src/pedido.routes.tlpp)
- Extensão: ``TLPP``
- Tipo identificado: ``Mapa de rotas REST``

## Base da análise
- Linhas analisadas: ``420``
```

| Campo lido | Padrão (regex) | Vira |
|---|---|---|
| Caminho do fonte | `- Caminho:\s+\[(...)\]` | `source`, `sourceAbs`, `title`, `extension` |
| Tipo | `- Tipo(?: identificado)?:\s+(.+)` | `type` (badge/tag) |
| Linhas | `- Linhas(?: analisadas)?:\s+(.+)` | `lines` (e `summary.lines`) |
| Última modificação da doc | `Última modificação da documentação:\s+(.+)` | `updated` (mini-stat do card) |

Observações de compatibilidade:

- O label de `Caminho` pode vir com inline code no texto do link. O viewer remove as crases antes de derivar `source`, `title` e `extension`.
- Se a extensão não puder ser obtida pelo `Caminho`, o viewer usa `- Extensão:` como fallback.
- Valores numéricos cercados por crases, como `` `420` `` ou `` ``420`` ``, são normalizados antes da soma em `summary.lines`.

Se `- Caminho:` faltar, o caminho do próprio `.md` (sem `.md`) é usado.

## `## Objetivo`

Texto livre. Vira `objective` (resumo do card e aba **Resumo**). Markdown inline é limpo.

## `### Assinatura` (dentro de `## Contrato`)

Bloco de código com protótipos. Conta funções para o mini-stat `funções`:

```markdown
### Assinatura
\`\`\`advpl
User Function getPedidos()
Static Function validPedido(cNum) as logical
Class PedidoController
Method aprovar(cNum) as logical
\`\`\`
```

Conta linhas que começam com `User Function`, `Static Function`, `Static Method`,
`Function`, `Method` ou `Class`. Fallback: conta no fonte inteiro se a seção faltar.

## `### Tabelas / Aliases` e `### Parâmetros do sistema`

Tabelas Markdown (`| ... | ... |`). Cabeçalhos `Alias`/`Parâmetro`/`Nome`/`Constante`/`Fonte`
são pulados. Viram `tables[]` e `params[]` (aba **Dados**).

Por compatibilidade, o viewer também ignora cabeçalhos equivalentes como `Alias/tabela`,
`Campos relevantes` e outras variações comuns de casing e acentuação. Conteúdo inline em
backticks é normalizado antes de popular `tables[]` e `params[]`.

## `## Fluxo de execução` — rotas REST

Linhas de árvore com verbo e linha do fonte viram `endpoints[]` (aba **Resumo**):

```text
|   +-- GET portal/v1/pedidos (linha 30)
|   +-- POST portal/v1/pedidos (linha 110)
```

Padrão: `\|\s+\+--\s+(GET|POST|PUT|PATCH|DELETE)\s+(.+?)\s+\(linha\s+(\d+)\)`.

## `## Pontos de atenção e divergências` — riscos

Lista numerada `N. <Severidade> - <mensagem> Referência: <ref>.` vira `risks[]`, define
`maxRisk` (faixa lateral/badge do card) e alimenta `summary.alerts` + `summary.riskDistribution`:

```markdown
1. Alta - Consulta SQL sem filtro de filial. Referência: TDN TCQuery.
2. Média - Falta validação de número vazio.
```

Também são aceitas variantes com severidade em negrito, traço tipográfico (`–`/`—`) e
referência inline `arquivo:linha` antes da mensagem, por exemplo:

```markdown
1. **Alta** — `fontes/pedido.tlpp:98` - SQL montado por concatenação. Referência: `TDN TCQuery`.
```

Nesse caso o viewer normaliza a severidade, move `arquivo:linha` para `reference` e remove os
marcadores de Markdown da mensagem exibida no modal.

Severidade reconhecida: `Crítica` (4) · `Alta` (3) · `Média` (2) · `Baixa` (1). Sem itens = `Sem alerta` (0).

## `## Referências oficiais da TOTVS`

Links `[título](https://...)` viram `refs[]` (aba **Dados**).

## Derivações automáticas (sem seção dedicada)

- `area` — heurística por convenção de pasta/nome (`*.routes.*`→Rotas, `/controller/`→Controladores,
  `/repository/`→Repositórios, etc.); fallback no primeiro segmento de pasta (Title Case) ou `Raiz`.
- `module` — segundo segmento de pasta (Title Case) ou `Compartilhado`.
- `tags` — `[area, module, type]` deduplicados.
- `search` — texto plano de caminho + tipo + área + módulo + objetivo + conteúdo (busca full-text).
