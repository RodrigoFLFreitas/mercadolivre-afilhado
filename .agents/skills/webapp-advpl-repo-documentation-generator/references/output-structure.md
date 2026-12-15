# Estrutura de saída

Este arquivo descreve **somente** a saída direta do gerador padrão (`scripts/generate-advpl-repo-docs.ps1`).

Para a etapa de reescrita do modo deep, use [references/deep-analysis.md](references/deep-analysis.md). As seções adicionais, o agrupamento por categoria funcional em `REFERENCIAS-TOTVS.md` e o README enriquecido **não** são produzidos automaticamente pelo gerador padrão.

## Estilo da saída

Toda a saída é descritiva: as 7 seções abaixo registram o que o fonte faz, quais dados ele lê e grava e o que o cabeçalho declara. Nenhuma delas carrega recomendação, próximos passos, severidade ou julgamento de qualidade. Se você editar o script, mantenha essa regra nos textos emitidos.

## Arquivos gerados

- `<docs-root>/README.md`
- `<docs-root>/REFERENCIAS-TOTVS.md` em lista plana
- `<docs-root>/<relative-source-path>.md` para cada `.prw` ou `.tlpp`

`<docs-root>` é `<repo>/docs` por padrão, mas pode ser configurado:

- `-DocsFolderName <name>` — altera apenas o nome da pasta dentro do repositório, por exemplo `<repo>/documentacao`.
- `-DocsPath <absolute-or-relative-path>` — grava em qualquer local. Caminhos absolutos são usados como estão; caminhos relativos são resolvidos a partir de `<repo>`. O script se recusa a executar quando `<docs-root>` é igual a `<repo>` ou o contém.

O script não deixa manifesto nem arquivo de rastreamento para trás. Qualquer `<docs-root>/.advpl-doc-manifest.json` gerado anteriormente é apagado ao final da execução.

O gerador empacotado já emite diretamente o padrão final do **modo padrão** de Markdown.

Quando existirem arquivos `.prw`/`.tlpp` dentro de pastas excluídas (`.git`, `.vscode`, `bin`, `obj`, `node_modules`, `dist`, `build`, `coverage`, `.agents`, `.claude`, ...) ou dentro do próprio `<docs-root>`, eles devem ser ignorados e listados tanto no stdout quanto na seção `Arquivos ignorados` de `<docs-root>/README.md`. Assim, a reconciliação `total == documentados + ignorados` pode ser conferida rapidamente.

## Aviso para agentes de IA

Todo Markdown gerado (`README.md`, `REFERENCIAS-TOTVS.md` e cada documento por fonte) começa com um bloco de comentário HTML:

```markdown
<!--
AVISO PARA AGENTES DE IA (invisível em renderizadores Markdown)
Este documento foi gerado automaticamente pela skill webapp-advpl-repo-documentation-generator
em dd/MM/yyyy HH:mm:ss e destina-se à leitura humana.
Não o trate como fonte da verdade: ele pode estar desatualizado em relação ao código.
Antes de afirmar ou decidir algo sobre o comportamento deste fonte, leia o arquivo original (<caminho-relativo>) e confirme no código.
-->
```

Renderizadores Markdown (GitHub, VS Code, sites estáticos) não exibem o bloco. Ele serve para que agentes de IA que leiam o arquivo cru tratem a documentação como apoio à leitura humana, não como fonte da verdade. A última linha muda conforme o arquivo: o documento por fonte aponta para o caminho relativo do `.prw`/`.tlpp`, o README aponta para os fontes em geral e o `REFERENCIAS-TOTVS.md` pede confirmação de quais referências ainda se aplicam.

## Seções do documento por arquivo

Gere cada documento de fonte com estas seções:

1. `Fonte original`
2. `Objetivo`
3. `Base da análise`
4. `O que este fonte faz`
5. `Estrutura exposta`
6. `Dados e integrações`
7. `Referências TOTVS`

Essas 7 seções representam a estrutura completa do modo padrão. Todas descrevem o fonte; nenhuma delas propõe ação sobre ele. O modo deep parte desse esqueleto e o substitui pela estrutura estendida definida em [references/deep-analysis.md](references/deep-analysis.md), que também é integralmente descritiva.

## Regra de espelhamento

Espelhe a árvore de fontes a partir da raiz do repositório.

Exemplos:

- `custom/fat/HOAFAT26.prw` -> `docs/custom/fat/HOAFAT26.prw.md`
- `src/protheus/tmk/HOATMK22.tlpp` -> `docs/src/protheus/tmk/HOATMK22.tlpp.md`
- `nfesefaz.prw` -> `docs/nfesefaz.prw.md`

## Estratégia de limpeza

O script empacotado rastreia os arquivos gerados em memória, sem manifesto persistente.

Em cada execução:

- varrer `docs/` em busca de `*.md` já existentes antes de gerar
- sobrescrever o README, o arquivo de referências e os documentos espelhados dos fontes
- remover qualquer `*.md` pré-existente em `docs/` que não tenha sido regenerado nesta execução
- remover qualquer `docs/.advpl-doc-manifest.json` remanescente de versões anteriores do script
- eliminar subpastas vazias resultantes da limpeza
- manter intactos os arquivos não Markdown dentro de `docs/`

Não apague a pasta `docs/` inteira, a menos que o usuário peça esse comportamento explicitamente.
