#requires -Version 5.1
<#
    Regressao local da skill webapp-advpl-repo-documentation-html.
    Gera o viewer sobre o fixture e valida estrutura, dados derivados e exclusoes.
    Uso: pwsh -NoProfile -File tests\test-webapp-advpl-repo-documentation-html.ps1
#>

Set-StrictMode -Version 3.0
$ErrorActionPreference = "Stop"

$SkillRoot = Split-Path -Parent $PSScriptRoot
$Script    = Join-Path $SkillRoot "scripts\build-advpl-docs-viewer.ps1"
$Fixture   = Join-Path $PSScriptRoot "fixtures\sample-docs"
$Output    = Join-Path $Fixture "index.html"
$SkillsRoot = Split-Path -Parent $SkillRoot
$GeneratorScript = Join-Path $SkillsRoot "webapp-advpl-repo-documentation-generator\scripts\generate-advpl-repo-docs.ps1"
$GeneratorFixture = Join-Path $SkillsRoot "webapp-advpl-repo-documentation-generator\tests\fixtures\sample-repo"

$failures = New-Object System.Collections.Generic.List[string]
function Assert([bool] $Condition, [string] $Message) {
    if ($Condition) { Write-Host "  [ok] $Message" } else { Write-Host "  [FALHA] $Message"; $failures.Add($Message) }
}

Write-Host "1. Gerando viewer sobre o fixture..."
if (Test-Path -LiteralPath $Output) { Remove-Item -LiteralPath $Output -Force }
$result = & $Script -DocsPath $Fixture -Title "Fixture de teste" | ConvertFrom-Json

Assert (Test-Path -LiteralPath $Output) "index.html foi gerado"
Assert ($result.Docs -eq 3) "indexou 3 fontes (README/REFERENCIAS excluidos), obteve $($result.Docs)"

$html = [System.IO.File]::ReadAllText($Output)

Write-Host "2. Estrutura V1D presente..."
foreach ($marker in @('class="stats"', 'class="filters"', '<button class="card', 'class="overlay"', 'class="modal"', 'dt-tabs', 'data-open-vscode', 'vscode://file/', 'id="brandTitle"')) {
    Assert ($html.Contains($marker)) "marcador presente: $marker"
}

Write-Host "3. Exclusoes respeitadas..."
Assert (-not $html.Contains("Inventário de teste")) "README.md nao foi indexado como fonte"

Write-Host "4. Payload e dados derivados..."
$m = [regex]::Match($html, "const PAYLOAD = (?<json>.+?);\r?\n\s*const docs")
Assert ($m.Success) "payload JSON localizado"
if ($m.Success) {
    $payload = $m.Groups["json"].Value | ConvertFrom-Json
    $s = $payload.summary
    Assert ($s.title -eq "Fixture de teste") "titulo injetado no payload"
    Assert ($s.total -eq 3) "summary.total = 3"
    Assert ($s.tlpp -eq 2 -and $s.prw -eq 1) "summary TLPP/PRW do fixture manual = 2/1"
    Assert ($s.PSObject.Properties.Name -contains "lines") "summary.lines presente"
    Assert ($s.PSObject.Properties.Name -contains "alerts") "summary.alerts presente"
    Assert ($s.PSObject.Properties.Name -contains "riskDistribution") "summary.riskDistribution presente"
    $distSum = ($s.riskDistribution.PSObject.Properties | Measure-Object -Property Value -Sum).Sum
    Assert ($distSum -eq $s.total) "riskDistribution soma == total ($distSum vs $($s.total))"

    $routes = $payload.docs | Where-Object { $_.source -like "*pedido.routes.tlpp" }
    Assert ($null -ne $routes) "doc de rotas presente"
    if ($routes) {
        Assert ($routes.functions -eq 4) "rotas: 4 funcoes detectadas, obteve $($routes.functions)"
        Assert ($routes.endpoints.Count -eq 3) "rotas: 3 endpoints, obteve $($routes.endpoints.Count)"
        Assert ($routes.area -eq "Rotas") "rotas: area heuristica = Rotas, obteve $($routes.area)"
        Assert ($routes.tags.Count -ge 1) "rotas: tags derivadas presentes"
    }
    $ctrl = $payload.docs | Where-Object { $_.source -like "*pedido.controller.tlpp" }
    Assert ($null -ne $ctrl -and $ctrl.area -eq "Controladores") "controller: area heuristica = Controladores"
}

Write-Host "5. Compatibilidade com o gerador real..."
Assert (Test-Path -LiteralPath $GeneratorScript) "script do gerador encontrado para teste de integração"
Assert (Test-Path -LiteralPath $GeneratorFixture) "fixture do gerador encontrado para teste de integração"
if ((Test-Path -LiteralPath $GeneratorScript) -and (Test-Path -LiteralPath $GeneratorFixture)) {
    $tempRoot = Join-Path $env:TEMP ("advpl-viewer-integration-" + [guid]::NewGuid().ToString("N"))
    $repoRoot = Join-Path $tempRoot "repo"
    $docsRoot = Join-Path $tempRoot "docs"
    try {
        New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
        Copy-Item -LiteralPath $GeneratorFixture -Destination $repoRoot -Recurse
        & $GeneratorScript -Root $repoRoot -DocsPath $docsRoot | Out-Null
        $integrationOutput = Join-Path $docsRoot "index.html"
        & $Script -DocsPath $docsRoot -Title "Teste de integração" | Out-Null
        Assert (Test-Path -LiteralPath $integrationOutput) "index.html da integração foi gerado"

        $integrationHtml = [System.IO.File]::ReadAllText($integrationOutput)
        $integrationMatch = [regex]::Match($integrationHtml, "const PAYLOAD = (?<json>.+?);\r?\n\s*const docs")
        Assert ($integrationMatch.Success) "payload JSON da integração localizado"
        if ($integrationMatch.Success) {
            $integrationPayload = $integrationMatch.Groups["json"].Value | ConvertFrom-Json
            Assert ($integrationPayload.summary.total -eq 3) "integração: summary.total = 3"
            Assert ($integrationPayload.summary.lines -gt 0) "integração: summary.lines > 0, obteve $($integrationPayload.summary.lines)"
            Assert ($integrationPayload.summary.tlpp -eq 1 -and $integrationPayload.summary.prw -eq 2) "integração: summary TLPP/PRW = 1/2"
            Assert (($integrationPayload.summary.tlpp + $integrationPayload.summary.prw) -eq $integrationPayload.summary.total) "integração: TLPP + PRW == total"
            Assert (@($integrationPayload.docs | Where-Object { $_.source -match '`' }).Count -eq 0) "integração: docs[].source sem crases residuais"
            Assert (@($integrationPayload.docs | Where-Object { $_.extension -in @("prw", "tlpp") }).Count -eq $integrationPayload.summary.total) "integração: docs[].extension normalizada"
            Assert (@($integrationPayload.docs | Where-Object { $_.content -match "AVISO PARA AGENTES DE IA" -or $_.content -match "<!--" }).Count -eq 0) "integração: aviso para agentes de IA removido do content"
            Assert (@($integrationPayload.docs | Where-Object { $_.search -match "aviso para agentes de ia" }).Count -eq 0) "integração: aviso para agentes de IA removido da busca"
            Assert (@($integrationPayload.docs | Where-Object { -not $_.content.StartsWith("# ") }).Count -eq 0) "integração: content começa pelo título após remover o aviso"
        }
    }
    finally {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "6. Parse do modal de detalhes..."
$modalRoot = Join-Path $env:TEMP ("advpl-viewer-modal-" + [guid]::NewGuid().ToString("N"))
$modalDocs = Join-Path $modalRoot "docs"
try {
    New-Item -ItemType Directory -Path $modalDocs -Force | Out-Null
    $modalDoc = @'
<!--
AVISO PARA AGENTES DE IA (invisível em renderizadores Markdown)
Este documento destina-se à leitura humana e pode estar desatualizado.
-->

# PACOMA06.tlpp

## Fonte original
- Caminho: [eliminados/SIGACOM/Fontes/PACOMA06.tlpp](../../../eliminados/SIGACOM/Fontes/PACOMA06.tlpp)
- Tipo: Fonte ADVPL/TLPP
- Linhas: 26
- Última modificação da documentação: 21/05/2026 17:37:42

## Objetivo
Fonte legado mantido sob `eliminados`. A função exposta (`PACOMA06`) parece representar ponto de entrada.

## Dados consumidos
### Tabelas / Aliases
| Alias/tabela | Uso | Campos relevantes |
|---|---|---|
| `SC1` | SQL; linhas 135, 137 | `C1_CODCOMP`, `C1_NUM` |
| `SC7` | SQL; linhas 95, 97 | `C7_COMPRA`, `C7_NUM` |

## Pontos de atenção e divergências
1. **Alta** — `eliminados/SIGACOM/Fontes/PACOMA06.tlpp:98` - SQL montado por concatenação com variável. Referência: `TDN TCQuery`.
2. **Média** — `eliminados/SIGACOM/Fontes/PACOMA06.tlpp:34` - Consulta TopConn/PlsQuery sem `ChangeQuery` detectado no arquivo.

## Referências oficiais da TOTVS
- [Suporte a TLPP no Protheus](https://tdn.totvs.com/display/framework/Suporte)
'@
    $modalPath = Join-Path $modalDocs "PACOMA06.tlpp.md"
    $modalIndex = Join-Path $modalDocs "index.html"
    Set-Content -LiteralPath $modalPath -Value $modalDoc -Encoding utf8

    & $Script -DocsPath $modalDocs -Title "Teste modal" | Out-Null
    Assert (Test-Path -LiteralPath $modalIndex) "modal: index.html foi gerado"

    $modalHtml = [System.IO.File]::ReadAllText($modalIndex)
    $modalMatch = [regex]::Match($modalHtml, "const PAYLOAD = (?<json>.+?);\r?\n\s*const docs")
    Assert ($modalMatch.Success) "modal: payload JSON localizado"
    if ($modalMatch.Success) {
        $modalPayload = $modalMatch.Groups["json"].Value | ConvertFrom-Json
        $modalDocParsed = $modalPayload.docs[0]
        Assert ($modalDocParsed.content.StartsWith("# PACOMA06.tlpp")) "modal: comentário HTML removido e content começa pelo título"
        Assert (-not ($modalDocParsed.search -match "aviso para agentes")) "modal: comentário HTML fora da busca"
        Assert ($modalDocParsed.objective -eq "Fonte legado mantido sob eliminados. A função exposta (PACOMA06) parece representar ponto de entrada.") "modal: objetivo sem espaços espúrios"
        Assert ($modalDocParsed.tables.Count -eq 2) "modal: cabeçalho da tabela não virou dado"
        Assert ($modalDocParsed.tables[0].name -eq "SC1") "modal: alias sem crases residuais"
        Assert ($modalDocParsed.risks[0].severity -eq "Alta") "modal: severidade sem markdown residual"
        Assert ($modalDocParsed.risks[0].reference -eq "eliminados/SIGACOM/Fontes/PACOMA06.tlpp:98 · TDN TCQuery") "modal: referência de risco combinada corretamente"
        Assert ($modalDocParsed.risks[1].reference -eq "eliminados/SIGACOM/Fontes/PACOMA06.tlpp:34") "modal: referência inline extraída do risco"
    }
}
finally {
    Remove-Item -LiteralPath $modalRoot -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "7. Limpeza..."
Remove-Item -LiteralPath $Output -Force -ErrorAction SilentlyContinue
Assert (-not (Test-Path -LiteralPath $Output)) "artefato de teste removido"

Write-Host ""
if ($failures.Count -eq 0) {
    Write-Host "TODOS OS TESTES PASSARAM" -ForegroundColor Green
    exit 0
} else {
    Write-Host "$($failures.Count) FALHA(S):" -ForegroundColor Red
    $failures | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}
