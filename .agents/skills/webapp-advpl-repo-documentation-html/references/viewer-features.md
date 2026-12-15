# Viewer HTML — layout, recursos e parâmetros

O `build-advpl-docs-viewer.ps1` gera um único arquivo HTML autocontido (CSS + JS + dados
embutidos), **sem React, Tailwind, CDN ou build step**. Abre direto no navegador via
`file://` e funciona offline.

## Padrão visual (V1D)

Tokens de design em `oklch` com fontes do sistema (sem `@import` de CDN). Layout:

- **Header fixo** — marca `ADV`, título (parametrizável), data/hora da indexação, busca
  global (atalho `/`), links `README`/`Referências`, botão `Limpar filtros`.
- **Faixa analítica** — cards `Fontes`, `Linhas`, `Alertas`, `Última indexação` e barra de
  **Distribuição de risco** (Baixa/Média/Alta/Crítica).
- **Aviso de sincronização** — lembra que o HTML é estático; reexecute o gerador (ou `-Watch`)
  para refletir mudanças nos `.md`.
- **Barra de filtros em pills** — `Extensão` (Todos/TLPP/PRW), `Risco` (Todos/Média+/Alta+/Crítica
  com contagem), `Área` (gerada dinamicamente dos dados), ordenação e `Copiar lista`.
- **Lista densa de cards** — faixa lateral por risco, nome mono, extensão, badge de risco,
  caminho, resumo (2 linhas), tags e mini-stats (`funções`, `tabelas`, data).
- **Detalhe em modal central** — overlay com blur, dialog `min(1240px, 100vw-32px)` ×
  `min(860px, 100vh-32px)`, navegação anterior/próximo, e abas:
  - **Resumo** — objetivo, tabela de rotas (verbo colorido), chips de tabelas.
  - **Riscos** — lista por severidade com referência.
  - **Dados** — tabelas/aliases, parâmetros do sistema, referências TOTVS.
  - **Markdown** — conteúdo bruto do `.md`, sem os comentários HTML (`<!-- ... -->`).

## Interações

- Busca full-text com ranqueamento por relevância.
- Filtros combináveis (extensão × risco × área) + ordenação (relevância/risco/linhas/caminho/tipo).
- Abrir modal por clique no card; fechar por `✕`, `Esc` ou clique fora; navegar com `←`/`→`.
- **Abrir Markdown no VS Code** / **Abrir Fonte no VS Code** via URI `vscode://file/...`
  (drive minúsculo, espaços `%20`, sem barra invertida — formato aceito no Windows), com
  fallback que mostra a URI e o comando `code --goto "..."` para copiar caso o protocolo não abra.
- `Copiar caminho`, `Copiar lista`, `Copiar comando watch`.

## Parâmetros do script

| Parâmetro | Default | Função |
|---|---|---|
| `-DocsPath` / `-DocsRoot` | `<cwd>\docs` | Pasta com os `.md` a indexar. O HTML é gravado aqui. |
| `-RepoRoot` | pasta-pai de `-DocsPath` | Raiz usada para resolver caminho absoluto dos fontes (links VS Code). |
| `-Title` | `Documentação ADVPL/TLPP` | Título do header e da aba do navegador. |
| `-OutputName` | `index.html` | Nome do arquivo HTML gerado. |
| `-ExcludeNames` | `README.md`, `REFERENCIAS-TOTVS.md`, `plan.md` | `.md` ignorados na indexação. |
| `-Watch` | (off) | Regenera o HTML automaticamente quando qualquer `.md` muda. |

## Saída do script

JSON no stdout: `{ Output, Docs, IndexedAt, Bytes }`. Útil para reconciliar a contagem de
fontes documentados após a geração.

## Desacoplamento

Nenhum caminho do projeto está embutido. As heurísticas de `area`/`module` e o parser de `.md`
funcionam em qualquer repositório cujos Markdown sigam o contrato em
[markdown-contract.md](markdown-contract.md) — tipicamente os produzidos por
`webapp-advpl-repo-documentation-generator`.
