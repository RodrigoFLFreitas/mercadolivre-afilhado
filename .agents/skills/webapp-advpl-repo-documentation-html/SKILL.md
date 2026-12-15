---
name: webapp-advpl-repo-documentation-html
description: "Gera uma documentação HTML navegável a partir de Markdown (`.md`) de qualquer repositório. Use quando precisar transformar uma pasta `docs`/`documentacao` (tipicamente produzida por `webapp-advpl-repo-documentation-generator`) em um viewer estático único — com busca full-text, filtros por extensão/risco/área, cards densos por fonte, modal de detalhes com abas (Resumo/Riscos/Dados/Markdown), distribuição de risco e botões `Abrir no VS Code` (`vscode://file`). Gera `index.html` autocontido (sem React, Tailwind, CDN ou build step), pronto para publicar, com modo `-Watch` para regenerar quando os Markdown mudarem. Pareada com `webapp-advpl-repo-documentation-generator`: aquela cria os `.md`, esta cria o HTML."
user-invocable: true
disable-model-invocation: true
metadata:
  version: '1.1.0'
---

# Viewer HTML de documentação ADVPL/TLPP

Transforma uma pasta de Markdown em uma documentação HTML navegável e autocontida.

A skill **não lê fontes ADVPL/TLPP** — ela indexa os `.md` já gerados pela skill
`webapp-advpl-repo-documentation-generator` e produz um único `index.html` (CSS + JS + dados
embutidos), sem dependências externas, que abre direto no navegador via `file://`.

- `webapp-advpl-repo-documentation-generator` → gera e estrutura os `.md`.
- `webapp-advpl-repo-documentation-html` (esta) → transforma os `.md` em HTML navegável.

O "driver" desta skill é o próprio gerador empacotado em
[scripts/build-advpl-docs-viewer.ps1](scripts/build-advpl-docs-viewer.ps1). Ele é
**desacoplado do projeto**: nenhum caminho fixo embutido; as heurísticas de área/módulo e o
parser de Markdown funcionam em qualquer repositório que siga o contrato em
[references/markdown-contract.md](references/markdown-contract.md).

Além do formato canônico documentado no contrato, o parser também aceita as variantes hoje
emitidas pelo gerador oficial, como `- Caminho: [``fonte.tlpp``](...)`, `- Tipo identificado:`,
`- Extensão:` e `- Linhas analisadas:`. Esses metadados são normalizados antes da indexação para
evitar contagens zeradas e crases residuais no HTML.

Caminhos abaixo são relativos à raiz do repositório de destino. Substitua `<docs-root>` pela
pasta que contém os `.md` (ex.: `<repo>\docs` ou `<repo>\.docs`).

## Pré-requisitos

- Windows PowerShell 5.1 **ou** PowerShell 7+ (`pwsh`). O script funciona nos dois.
- Nenhuma instalação de pacote é necessária para gerar o HTML.
- Para a verificação visual opcional: Google Chrome ou Microsoft Edge (modo headless).

## Gerar o viewer (caminho do agente)

```powershell
$exe = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell.exe' }
& $exe -NoProfile -File "<skill-dir>\scripts\build-advpl-docs-viewer.ps1" -DocsPath "<docs-root>" -Title "Documentação do Projeto"
```

- `-DocsPath` (alias `-DocsRoot`): pasta com os `.md`. O `index.html` é gravado **dentro** dela.
- `-Title`: título do header e da aba do navegador.
- O script imprime um JSON no stdout: `{ Output, Docs, IndexedAt, Bytes }`.
- Se a política de execução da máquina bloquear o script, acrescente `-ExecutionPolicy Bypass`
  (aplica-se apenas ao processo filho; não altera a política global).

Parâmetros adicionais (detalhes em [references/viewer-features.md](references/viewer-features.md)):

| Parâmetro | Default | Função |
|---|---|---|
| `-RepoRoot` | pasta-pai de `-DocsPath` | Resolve o caminho absoluto dos fontes para os links `vscode://file`. |
| `-OutputName` | `index.html` | Nome do arquivo HTML gerado. |
| `-ExcludeNames` | `README.md`, `REFERENCIAS-TOTVS.md`, `plan.md` | Markdown ignorados na indexação. |
| `-Watch` | (off) | Regenera o HTML automaticamente a cada alteração em `*.md`. |

Modo watch (mantém o HTML sincronizado enquanto você edita os `.md`):

```powershell
& $exe -NoProfile -File "<skill-dir>\scripts\build-advpl-docs-viewer.ps1" -DocsPath "<docs-root>" -Watch
```

## Validar a saída

1. Reconcilie a contagem: o campo `Docs` do JSON deve bater com o número de `.md` indexáveis
   (todos os `.md` menos os de `-ExcludeNames`).
2. Confirme que o `index.html` foi gerado dentro de `<docs-root>`.
3. Cheque a sintaxe do JavaScript embutido sem abrir o navegador (exige Node.js). Extrai o
   bloco `<script>` e roda `node --check` — saída vazia e exit code `0` = sintaxe válida; erro
   aponta `arquivo:linha`:

```powershell
$idx  = Join-Path "<docs-root>" "index.html"
$html = [System.IO.File]::ReadAllText($idx)
$js   = [regex]::Match($html, "(?s)<script>(.+)</script>").Groups[1].Value
$chk  = Join-Path $env:TEMP "viewer-check.js"
[System.IO.File]::WriteAllText($chk, $js, [System.Text.UTF8Encoding]::new($false))
& node --check $chk
if ($LASTEXITCODE -eq 0) { "JavaScript embutido: sintaxe válida" } else { "ERRO de sintaxe no JS embutido" }
Remove-Item -LiteralPath $chk -Force
```

> Sem Node, use a verificação visual headless abaixo: uma página em branco ou com erro indica
> falha de JavaScript.

## Verificar visualmente (screenshot headless — opcional)

Abre o HTML gerado no Chrome/Edge headless e salva um screenshot. Confirma que a faixa de
métricas, os filtros em pills e os cards densos renderizam.

```powershell
$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
if (-not (Test-Path $chrome)) { $chrome = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" }
$idx  = (Join-Path "<docs-root>" "index.html") -replace '\\','/'
$shot = Join-Path $env:TEMP "viewer-preview.png"
& $chrome --headless=new --disable-gpu --hide-scrollbars --window-size=1440,1500 "--screenshot=$shot" ("file:///" + $idx)
"Screenshot: $shot"
```

Para capturar o **modal** de detalhes, faça uma cópia temporária do HTML acrescentando
`openModal(filteredDocs()[0].id);` logo após `render();` no fim do `<script>` e tire o screenshot dessa cópia.

## Manutenção / regressão da skill

```powershell
$exe = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell.exe' }
& $exe -NoProfile -File "<skill-dir>\tests\test-webapp-advpl-repo-documentation-html.ps1"
```

O fixture permanente fica em `tests/fixtures/sample-docs` (rotas REST, controller e dicionário SX,
mais `README.md`/`REFERENCIAS-TOTVS.md` para validar as exclusões). O teste gera o viewer, valida
estrutura V1D, dados derivados (`functions`, `tags`, `riskDistribution`), heurística de área e
limpa o artefato gerado.

## Contrato de saída

- Gera **um** arquivo HTML autocontido em `<docs-root>\<OutputName>` (default `index.html`).
- Não escreve mais nada: não cria `tools/`, não polui a raiz do repositório, não toca nos `.md`.
- O HTML embute todo o índice como JSON; é estático e **não** lê os `.md` dinamicamente. Para
  refletir mudanças, reexecute o gerador (ou use `-Watch`).
- Os Markdown excluídos por `-ExcludeNames` não aparecem como fontes documentados.
- Comentários HTML (`<!-- ... -->`) são removidos do conteúdo indexado. O bloco
  `AVISO PARA AGENTES DE IA` que o gerador coloca no topo de cada `.md` não aparece na aba
  **Markdown** nem na busca full-text; ele existe só para agentes de IA que leem o arquivo cru.

## Gotchas

- **HTML estático, não dinâmico.** Navegadores bloqueiam leitura de múltiplos arquivos locais
  via `file://`, por isso os dados são embutidos no HTML na geração. Editar um `.md` **não**
  atualiza o `index.html` aberto — regenere ou rode `-Watch`.
- **Links `vscode://file` no Windows.** O formato gerado é `vscode://file/d:/...Portal%20de%20Compras/...`:
  drive minúsculo, espaços como `%20`, barras normais, sem barra invertida. É o formato aceito
  pelo VS Code. Se o protocolo não abrir, o modal mostra a URI e o comando `code --goto "..."` para copiar.
- **Sem CDN/fonte externa.** A estética V1D usa tokens `oklch` e fontes do sistema (sem
  `@import` do Google Fonts), para funcionar offline e via `file://`.
- **Acentuação (pt-BR).** O script contém literais acentuados e é salvo em **UTF-8 com BOM**
  para o Windows PowerShell 5.1 lê-los corretamente. Se editar
  [scripts/build-advpl-docs-viewer.ps1](scripts/build-advpl-docs-viewer.ps1), preserve o BOM.
- **Heurística de área é genérica.** Em repositórios sem convenções ADVPL conhecidas, a área cai
  no primeiro segmento de pasta (Title Case) — útil, mas não "inventa" categorias.

## Estilo de escrita (pt-BR)

O `-Title` e qualquer texto autoral devem usar acentuação correta: `documentação`, `referência`,
`função`, `parâmetro`, `código`, `também`, `não`, `última`, `serviço`, `relatório`. Nunca grave
formas sem acento (`documentacao`, `funcao`, `nao`) em conteúdo novo.
