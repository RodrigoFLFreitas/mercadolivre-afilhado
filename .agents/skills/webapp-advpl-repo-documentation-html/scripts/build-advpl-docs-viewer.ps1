[CmdletBinding()]
param(
    # Pasta que contem os Markdown a indexar. Default: <cwd>\docs (ou <cwd> se ja for a pasta de docs).
    [Alias("DocsPath")]
    [string] $DocsRoot = (Join-Path (Get-Location).Path "docs"),
    # Raiz do repositorio, usada para resolver o caminho absoluto dos fontes nos links do VS Code.
    # Default: pasta-pai de -DocsRoot.
    [string] $RepoRoot,
    # Titulo exibido no cabecalho e na aba do navegador.
    [string] $Title = "Documentação ADVPL/TLPP",
    # Nome do arquivo HTML gerado dentro de -DocsRoot.
    [string] $OutputName = "index.html",
    # Markdown a ignorar na indexacao (nao sao fontes documentados).
    [string[]] $ExcludeNames = @("README.md", "REFERENCIAS-TOTVS.md", "plan.md"),
    [switch] $Watch
)

Set-StrictMode -Version 3.0
$ErrorActionPreference = "Stop"

$DocsRoot = [System.IO.Path]::GetFullPath($DocsRoot)
if (-not (Test-Path -LiteralPath $DocsRoot -PathType Container)) {
    throw "Pasta de documentacao nao encontrada: $DocsRoot. Informe -DocsRoot/-DocsPath apontando para a pasta com os arquivos .md."
}
if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $RepoRoot = [System.IO.Path]::GetFullPath((Join-Path $DocsRoot ".."))
} else {
    $RepoRoot = [System.IO.Path]::GetFullPath($RepoRoot)
}
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Convert-ToUnixPath {
    param([string] $Path)
    return ($Path -replace "\\", "/")
}

function Get-RelativePath {
    param(
        [Parameter(Mandatory = $true)] [string] $BasePath,
        [Parameter(Mandatory = $true)] [string] $TargetPath
    )

    $base = [System.IO.Path]::GetFullPath($BasePath).TrimEnd([char]'\', [char]'/')
    $target = [System.IO.Path]::GetFullPath($TargetPath)
    $baseUri = [System.Uri](($base + [System.IO.Path]::DirectorySeparatorChar) -replace '\\', '/')
    $targetUri = [System.Uri]($target -replace '\\', '/')
    return [System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($targetUri).ToString()) -replace '/', '\'
}

function Get-Section {
    param(
        [Parameter(Mandatory = $true)] [string] $Text,
        [Parameter(Mandatory = $true)] [string] $Heading
    )

    $pattern = "(?ms)^##\s+" + [regex]::Escape($Heading) + "\s*\r?\n(?<body>.*?)(?=^##\s+|\z)"
    $match = [regex]::Match($Text, $pattern)
    if ($match.Success) { return $match.Groups["body"].Value.Trim() }
    return ""
}

function Get-Subsection {
    param(
        [Parameter(Mandatory = $true)] [string] $Text,
        [Parameter(Mandatory = $true)] [string] $Heading
    )

    $pattern = "(?ms)^###\s+" + [regex]::Escape($Heading) + "\s*\r?\n(?<body>.*?)(?=^###\s+|^##\s+|\z)"
    $match = [regex]::Match($Text, $pattern)
    if ($match.Success) { return $match.Groups["body"].Value.Trim() }
    return ""
}

function Convert-PlainText {
    param([string] $Value)

    if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
    $text = $Value -replace '(?ms)```.*?```', ' '
    $text = [regex]::Replace($text, '\[([^\]]+)\]\([^)]+\)', '$1')
    $text = $text -replace '[#*_`|>-]', ' '
    $text = $text -replace '\s+', ' '
    $text = $text -replace '([\(\[\{])\s+', '$1'
    $text = $text -replace '\s+([,.;:!?\)])', '$1'
    return $text.Trim()
}

function Convert-MarkdownInlineText {
  param([string] $Value)

  if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
  $text = $Value.Trim()
  $text = [regex]::Replace($text, '\[([^\]]+)\]\([^)]+\)', '$1')
  $text = [regex]::Replace($text, '(?<!\*)\*\*([^*]+)\*\*(?!\*)', '$1')
  $text = [regex]::Replace($text, '(?<!_)__([^_]+)__(?!_)', '$1')
  $text = $text -replace '`+', ''
  $text = $text -replace '\s+', ' '
  $text = $text -replace '([\(\[\{])\s+', '$1'
  $text = $text -replace '\s+([,.;:!?\)])', '$1'
  return $text.Trim()
}

function Test-MarkdownHeaderRow {
  param([string[]] $Cells)

  if (-not $Cells -or $Cells.Count -lt 2) { return $false }

  $normalized = @($Cells | ForEach-Object {
    (Convert-MarkdownInlineText $_).ToLowerInvariant() -replace '[^\p{L}\p{Nd}]', ''
  })

  if ($normalized.Count -ge 3) {
    $joined = ($normalized[0..2] -join '|')
    if ($joined -match '^(alias|aliastabela|tabela|fonte)\|(uso|descricao|descricao)\|(campos|camposrelevantes|observacoes|observacoesrelevantes)$') {
      return $true
    }
    if ($joined -match '^(parametro|nome|constante)\|(default|valor)\|(uso|descricao|descricao|significado)$') {
      return $true
    }
  }

  return $normalized[0] -match '^(alias|aliastabela|tabela|parametro|nome|constante|fonte)$'
}

  function Normalize-MetadataValue {
    param([string] $Value)

    if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
    $clean = $Value.Trim()
    $clean = $clean -replace '`+', ''
    $clean = $clean -replace '\s+', ' '
    return $clean.Trim()
  }

  function Get-MetadataValue {
    param(
      [Parameter(Mandatory = $true)] [string] $Text,
      [Parameter(Mandatory = $true)] [string[]] $Patterns
    )

    foreach ($pattern in $Patterns) {
      $match = [regex]::Match($Text, $pattern)
      if ($match.Success) {
        return Normalize-MetadataValue $match.Groups[1].Value
      }
    }
    return ""
  }

  function Get-MetadataInt {
    param(
      [Parameter(Mandatory = $true)] [string] $Text,
      [Parameter(Mandatory = $true)] [string[]] $Patterns
    )

    $value = Get-MetadataValue -Text $Text -Patterns $Patterns
    if ($value -match '(\d+)') { return [int]$Matches[1] }
    return 0
  }

function Get-TitleCaseSegment {
    param([string] $Segment)

    if ([string]::IsNullOrWhiteSpace($Segment)) { return "" }
    $clean = ($Segment -replace "[-_]+", " ").Trim()
    if ([string]::IsNullOrWhiteSpace($clean)) { return "" }
    $textInfo = (Get-Culture).TextInfo
    return $textInfo.ToTitleCase($clean.ToLowerInvariant())
}

function Get-Area {
    param([string] $Path)

    # Convencoes comuns de backends ADVPL/TLPP. Repo-agnostico: caem no segmento de pasta quando nenhuma casa.
    $p = (Convert-ToUnixPath $Path).ToLowerInvariant()
    if ($p -match "\.routes\.|/routes?/")        { return "Rotas" }
    if ($p -match "/controllers?/")               { return "Controladores" }
    if ($p -match "/use-?cases?/")                { return "Casos de uso" }
    if ($p -match "/repositor(y|ies)/|/dbaccess/|/dao/") { return "Repositórios" }
    if ($p -match "/middlewares?/")               { return "Middleware" }
    if ($p -match "/services?/")                  { return "Serviços" }
    if ($p -match "/entit(y|ies)/|/models?/|/domain/")   { return "Entidades" }
    if ($p -match "/utils?/|/helpers?/|/commons?/")       { return "Utilitários" }
    if ($p -match "/(ponto[ -]?entrada|entry-?points?)/") { return "Pontos de entrada" }
    if ($p -match "/dicion[aá]rio/|sx\d|/sx/")    { return "Dicionário" }

    # Fallback generico: primeiro segmento de pasta do caminho relativo do fonte.
    $segments = @((Convert-ToUnixPath $Path) -split "/" | Where-Object { $_ -ne "" })
    if ($segments.Count -gt 1) {
        $seg = Get-TitleCaseSegment $segments[0]
        if ($seg) { return $seg }
    }
    return "Raiz"
}

function Get-Module {
    param([string] $Path)

    # Submodulo generico: segundo segmento de pasta (quando existir), senao "Compartilhado".
    $segments = @((Convert-ToUnixPath $Path) -split "/" | Where-Object { $_ -ne "" })
    if ($segments.Count -gt 2) {
        $seg = Get-TitleCaseSegment $segments[1]
        if ($seg) { return $seg }
    }
    return "Compartilhado"
}

function Get-MarkdownTableRows {
    param([string] $Markdown)

    $rows = New-Object System.Collections.Generic.List[object]
    foreach ($line in ($Markdown -split "\r?\n")) {
    if ($line -notmatch "^\|.+\|$") { continue }
    $trimmed = $line.Trim()
    if ($trimmed -match '^\|(?:\s*:?-{3,}:?\s*\|)+\s*$') { continue }
    $cells = @($line.Trim("|") -split "\|" | ForEach-Object { Convert-MarkdownInlineText $_ })
    if ($cells.Count -lt 2 -or (Test-MarkdownHeaderRow $cells)) { continue }
        [void]$rows.Add($cells)
    }
    return $rows.ToArray()
}

function Parse-RiskEntries {
  param([string] $Markdown)

  if ([string]::IsNullOrWhiteSpace($Markdown)) { return @() }

  $items = New-Object System.Collections.Generic.List[object]
  $pattern = '(?m)^\s*(?:\d+[.)]|[-*])\s+(?:\*\*|__)?(Crítica|Alta|Média|Baixa)(?:\*\*|__)?\s*(?:-|–|—)\s*(.+?)(?:\s+Referência\s*:\s*(.+?))?\s*$'

  foreach ($match in [regex]::Matches($Markdown, $pattern)) {
    $severity = Convert-MarkdownInlineText $match.Groups[1].Value
    $messageRaw = $match.Groups[2].Value.Trim()
    $referenceParts = New-Object System.Collections.Generic.List[string]

    if ($messageRaw -match '^\s*`?([^`]+?:\d+)`?\s*(?:-|–|—)\s*(.+)$') {
      [void]$referenceParts.Add((Convert-MarkdownInlineText $Matches[1]))
      $messageRaw = $Matches[2]
    }

    $message = Convert-MarkdownInlineText $messageRaw

    $trailingReference = Convert-MarkdownInlineText ($match.Groups[3].Value -replace '\.$', '')
    if ($trailingReference) {
      [void]$referenceParts.Add($trailingReference)
    }

    $reference = @($referenceParts | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) -join ' · '

    [void]$items.Add([pscustomobject]@{
      severity = $severity
      rank = Get-RiskRank $severity
      message = $message
      reference = $reference
    })
  }

  return $items.ToArray()
}

function Get-RiskRank {
    param([string] $Severity)

    switch -Regex ($Severity) {
        "Crítica" { return 4 }
        "Alta" { return 3 }
        "Média" { return 2 }
        "Baixa" { return 1 }
        default { return 0 }
    }
}

function Get-RiskLabel {
    param([int] $Rank)

    switch ($Rank) {
        4 { return "Crítica" }
        3 { return "Alta" }
        2 { return "Média" }
        1 { return "Baixa" }
        default { return "Sem alerta" }
    }
}

function Get-ViewerPayload {
    $docFiles = Get-ChildItem -LiteralPath $DocsRoot -Recurse -File -Filter "*.md" |
        Where-Object { $_.Name -notin $ExcludeNames } |
        Sort-Object FullName

    $docs = New-Object System.Collections.Generic.List[object]

    foreach ($file in $docFiles) {
        $text = [System.IO.File]::ReadAllText($file.FullName)
        # Remove comentários HTML (ex.: o aviso para agentes de IA emitido pelo gerador). Eles são
        # invisíveis em renderizadores Markdown e não devem aparecer na aba Markdown nem na busca.
        $text = [regex]::Replace($text, '(?s)<!--.*?-->(\r?\n)*', '')
        $relDoc = Convert-ToUnixPath (Get-RelativePath -BasePath $DocsRoot -TargetPath $file.FullName)
      $source = Get-MetadataValue -Text $text -Patterns @(
        '(?mi)^\s*-\s*Caminho:\s+\[([^\]]+)\]',
        '(?mi)^\s*-\s*Caminho:\s+(.+?)\s*$'
      )
      if (-not $source) {
        $source = $relDoc -replace "\.md$", ""
      }

        $sourceAbs = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot ($source -replace '/', [System.IO.Path]::DirectorySeparatorChar)))
      $type = Get-MetadataValue -Text $text -Patterns @(
        '(?mi)^\s*-\s*Tipo(?:\s+identificado)?\s*:\s*(.+?)\s*$'
      )
      if (-not $type) {
        $type = "Fonte ADVPL/TLPP"
      }

      $lineCount = Get-MetadataInt -Text $text -Patterns @(
        '(?mi)^\s*-\s*Linhas(?:\s+analisadas)?\s*:\s*(.+?)\s*$'
      )

      $updated = Get-MetadataValue -Text $text -Patterns @(
        '(?mi)^\s*-\s*Última modificação da documentação\s*:\s*(.+?)\s*$'
      )

        $objective = Convert-PlainText (Get-Section -Text $text -Heading "Objetivo")
        $tablesSection = Get-Subsection -Text $text -Heading "Tabelas / Aliases"
        $paramsSection = Get-Subsection -Text $text -Heading "Parâmetros do sistema"
        $risksSection = Get-Section -Text $text -Heading "Pontos de atenção e divergências"
        $refsSection = Get-Section -Text $text -Heading "Referências oficiais da TOTVS"

        $tables = @(
            Get-MarkdownTableRows $tablesSection |
                ForEach-Object {
                    [pscustomobject]@{
                        name = $_[0]
                        use = if ($_.Count -gt 1) { $_[1] } else { "" }
                        fields = if ($_.Count -gt 2) { $_[2] } else { "" }
                    }
                } |
                Where-Object { $_.name -and $_.name -ne "-" }
        )

        $params = @(
            Get-MarkdownTableRows $paramsSection |
                ForEach-Object {
                    [pscustomobject]@{
                        name = $_[0]
                        defaultValue = if ($_.Count -gt 1) { $_[1] } else { "" }
                        use = if ($_.Count -gt 2) { $_[2] } else { "" }
                    }
                } |
                Where-Object { $_.name -and $_.name -ne "-" }
        )

        $risks = @(Parse-RiskEntries $risksSection)

        $endpoints = @(
            [regex]::Matches($text, "(?m)\|\s+\+--\s+(GET|POST|PUT|PATCH|DELETE)\s+(.+?)\s+\(linha\s+(\d+)\)") |
                ForEach-Object {
                    [pscustomobject]@{
                        verb = $_.Groups[1].Value
                        path = $_.Groups[2].Value.Trim()
                        line = [int]$_.Groups[3].Value
                    }
                }
        )

        $refs = @(
            [regex]::Matches($refsSection, "\[([^\]]+)\]\((https?://[^)]+)\)") |
                ForEach-Object {
                    [pscustomobject]@{
                      title = Convert-MarkdownInlineText $_.Groups[1].Value
                      url = $_.Groups[2].Value
                    }
                }
        )

        $maxRisk = if ($risks.Count -gt 0) { [int](@($risks | Measure-Object -Property rank -Maximum).Maximum) } else { 0 }
    $extension = ([System.IO.Path]::GetExtension($source)).TrimStart(".").ToLowerInvariant()
    if (-not $extension) {
      $extension = Get-MetadataValue -Text $text -Patterns @(
        '(?mi)^\s*-\s*Extens(?:ão|ao)\s*:\s*(.+?)\s*$'
      )
      $extension = $extension.TrimStart(".").ToLowerInvariant()
    }

        $area = Get-Area $source
        $module = Get-Module $source

        $signatureSection = Get-Subsection -Text $text -Heading "Assinatura"
        $functionsCount = @([regex]::Matches($signatureSection, "(?im)^\s*(?:User\s+Function|Static\s+Function|Static\s+Method|Function|Method|Class)\b")).Count
        if ($functionsCount -eq 0) {
            $functionsCount = @([regex]::Matches($text, "(?im)^\s*(?:User\s+Function|Static\s+Function|Static\s+Method)\b")).Count
        }

        $tags = @($area, $module, $type | Where-Object { $_ -and $_ -ne "-" } | Select-Object -Unique)

        $searchText = Convert-PlainText ($source + " " + $type + " " + $area + " " + $module + " " + $objective + " " + $text)

        [void]$docs.Add([pscustomobject]@{
            id = $docs.Count
            title = [System.IO.Path]::GetFileName($source)
            source = Convert-ToUnixPath $source
            sourceAbs = $sourceAbs
            doc = $relDoc
            docAbs = $file.FullName
            type = $type
            area = $area
            module = $module
            extension = $extension
            lines = $lineCount
            updated = $updated
            objective = $objective
            tables = $tables
            params = $params
            risks = $risks
            maxRisk = $maxRisk
            maxRiskLabel = Get-RiskLabel $maxRisk
            functions = $functionsCount
            tags = $tags
            endpoints = $endpoints
            refs = $refs
            content = $text
            search = $searchText.ToLowerInvariant()
        })
    }

    $totalLines = [int](@($docs | Measure-Object -Property lines -Sum).Sum)
    $totalAlerts = [int](@(@($docs | ForEach-Object { $_.risks.Count }) | Measure-Object -Sum).Sum)
    $avgLines = if ($docs.Count -gt 0) { [int][math]::Round($totalLines / $docs.Count) } else { 0 }

    $summary = [pscustomobject]@{
        generatedAt = (Get-Date).ToString("dd/MM/yyyy HH:mm:ss")
        title = $Title
        total = $docs.Count
        prw = @($docs | Where-Object { $_.extension -eq "prw" }).Count
        tlpp = @($docs | Where-Object { $_.extension -eq "tlpp" }).Count
        lines = $totalLines
        avgLines = $avgLines
        alerts = $totalAlerts
        types = @($docs | Group-Object type | Sort-Object Count -Descending | ForEach-Object { [pscustomobject]@{ name = $_.Name; count = $_.Count } })
        areas = @($docs | Group-Object area | Sort-Object Count -Descending | ForEach-Object { [pscustomobject]@{ name = $_.Name; count = $_.Count } })
        risk = [pscustomobject]@{
            critical = @($docs | Where-Object { $_.maxRisk -ge 4 }).Count
            high = @($docs | Where-Object { $_.maxRisk -ge 3 }).Count
            medium = @($docs | Where-Object { $_.maxRisk -ge 2 }).Count
        }
        riskDistribution = [pscustomobject]@{
            "Baixa" = @($docs | Where-Object { $_.maxRisk -eq 1 }).Count
            "Média" = @($docs | Where-Object { $_.maxRisk -eq 2 }).Count
            "Alta" = @($docs | Where-Object { $_.maxRisk -eq 3 }).Count
            "Crítica" = @($docs | Where-Object { $_.maxRisk -eq 4 }).Count
            "Sem alerta" = @($docs | Where-Object { $_.maxRisk -eq 0 }).Count
        }
    }

    return [pscustomobject]@{
        repoRoot = $RepoRoot
        docsRoot = $DocsRoot
        summary = $summary
        docs = $docs
    }
}

function New-ViewerHtml {
    param([Parameter(Mandatory = $true)] [object] $Payload)

    $json = ($Payload | ConvertTo-Json -Depth 24 -Compress) -replace "</script>", "<\/script>"

    $template = @'
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Documentação ADVPL/TLPP</title>
  <style>
    :root {
      color-scheme: light;
      --font-ui: "Inter", "Aptos", "Segoe UI Variable", "Segoe UI", -apple-system, BlinkMacSystemFont, sans-serif;
      --font-mono: "JetBrains Mono", "Cascadia Mono", "SFMono-Regular", Consolas, ui-monospace, monospace;

      --bg: oklch(0.99 0.003 240);
      --bg-2: oklch(0.975 0.004 240);
      --bg-3: oklch(0.955 0.005 240);
      --surface: #ffffff;
      --border: oklch(0.92 0.006 240);
      --border-strong: oklch(0.86 0.008 240);
      --text-1: oklch(0.21 0.018 255);
      --text-2: oklch(0.45 0.012 255);
      --text-3: oklch(0.62 0.008 255);

      --accent: oklch(0.55 0.17 250);
      --accent-soft: oklch(0.95 0.04 250);
      --accent-fg: oklch(0.40 0.18 250);

      --risk-baixa: oklch(0.66 0.15 145);
      --risk-baixa-bg: oklch(0.95 0.04 145);
      --risk-media: oklch(0.72 0.15 85);
      --risk-media-bg: oklch(0.96 0.05 90);
      --risk-alta: oklch(0.66 0.17 40);
      --risk-alta-bg: oklch(0.95 0.05 50);
      --risk-critica: oklch(0.55 0.22 25);
      --risk-critica-bg: oklch(0.94 0.06 25);
      --risk-none: oklch(0.62 0.008 255);
      --risk-none-bg: oklch(0.955 0.005 240);

      --verb-get: oklch(0.55 0.15 220);
      --verb-get-bg: oklch(0.94 0.04 220);
      --verb-post: oklch(0.60 0.17 145);
      --verb-post-bg: oklch(0.94 0.05 145);
      --verb-put: oklch(0.65 0.16 70);
      --verb-put-bg: oklch(0.95 0.05 80);
      --verb-delete: oklch(0.60 0.19 25);
      --verb-delete-bg: oklch(0.94 0.06 25);

      --shadow-modal: 0 32px 80px rgba(15,23,42,0.32), 0 0 0 1px var(--border);
    }

    * { box-sizing: border-box; }
    html, body { height: 100%; }
    body { margin: 0; background: var(--bg-2); color: var(--text-1); font-family: var(--font-ui); font-size: 14px; -webkit-font-smoothing: antialiased; }
    button, input, select { font: inherit; color: inherit; }
    button { cursor: pointer; }
    a { color: inherit; text-decoration: none; }
    .mono { font-family: var(--font-mono); font-feature-settings: "liga" 0; }

    .scroll-area::-webkit-scrollbar { width: 8px; height: 8px; }
    .scroll-area::-webkit-scrollbar-thumb { background: var(--border-strong); border-radius: 4px; }
    .scroll-area::-webkit-scrollbar-track { background: transparent; }

    .app { display: flex; flex-direction: column; min-height: 100vh; }

    .hdr { position: sticky; top: 0; z-index: 20; display: flex; align-items: center; gap: 14px; padding: 16px 28px;
      background: color-mix(in oklab, var(--surface) 92%, transparent); backdrop-filter: blur(12px); -webkit-backdrop-filter: blur(12px);
      border-bottom: 1px solid var(--border); flex-wrap: wrap; }
    .brand { display: flex; align-items: center; gap: 12px; }
    .brand-mark { display: grid; place-items: center; width: 38px; height: 38px; border-radius: 9px; background: var(--text-1); color: #fff; font: 700 12px/1 var(--font-mono); }
    .brand-title { font-size: 14px; font-weight: 700; color: var(--text-1); }
    .brand-sub { font-size: 11px; color: var(--text-3); margin-top: 2px; }
    .search { flex: 1; min-width: 240px; display: flex; align-items: center; gap: 10px; padding: 10px 16px; background: var(--bg-2); border: 1px solid var(--border); border-radius: 10px; }
    .search:focus-within { border-color: var(--accent); box-shadow: 0 0 0 3px var(--accent-soft); }
    .search svg { color: var(--text-3); flex-shrink: 0; }
    .search input { flex: 1; border: 0; background: transparent; outline: 0; font-size: 13.5px; color: var(--text-1); }
    .kbd { padding: 2px 8px; border-radius: 5px; background: var(--surface); border: 1px solid var(--border); font: 500 11px/1.3 var(--font-mono); color: var(--text-3); }
    .hdr-btn { display: inline-flex; align-items: center; justify-content: center; padding: 10px 16px; border-radius: 8px; background: transparent; border: 1px solid var(--border); font-size: 13px; font-weight: 500; color: var(--text-1); transition: background .12s ease, border-color .12s ease; }
    .hdr-btn:hover { background: var(--bg-2); }

    .stats { display: grid; grid-template-columns: 1fr 1fr 1fr 1fr 2fr; gap: 10px; padding: 18px 28px 0; }
    .stat { display: flex; flex-direction: column; gap: 2px; min-width: 0; padding: 12px 16px; background: var(--surface); border: 1px solid var(--border); border-radius: 10px; }
    .stat-label { font-size: 10.5px; font-weight: 600; letter-spacing: .06em; text-transform: uppercase; color: var(--text-3); }
    .stat-value { font-size: 22px; font-weight: 700; line-height: 1.1; color: var(--text-1); font-variant-numeric: tabular-nums; }
    .stat-value.alta { color: var(--risk-alta); }
    .stat-sub { font-size: 11px; color: var(--text-3); }
    .riskbar { display: flex; height: 8px; border-radius: 4px; overflow: hidden; margin-top: 8px; background: var(--bg-3); }
    .riskbar > span { display: block; }
    .risklegend { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 6px 12px; margin-top: 8px; font-size: 11px; }
    .risklegend > div { display: flex; align-items: center; gap: 5px; }
    .dot { width: 6px; height: 6px; border-radius: 999px; flex-shrink: 0; }
    .risklegend .k { color: var(--text-3); }
    .risklegend .n { font-weight: 600; color: var(--text-1); font-variant-numeric: tabular-nums; }

    .sync { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; margin: 14px 28px 0; padding: 9px 14px; border: 1px solid var(--risk-media-bg); background: color-mix(in oklab, var(--risk-media-bg) 55%, var(--surface)); border-radius: 8px; font-size: 12px; color: var(--text-2); }
    .sync code { font-family: var(--font-mono); color: var(--text-1); }

    .filters { display: flex; align-items: center; gap: 16px; flex-wrap: wrap; padding: 16px 28px 12px; }
    .fgroup { display: flex; align-items: center; gap: 8px; }
    .flabel { font-size: 11px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--text-3); }
    .pillset { display: flex; gap: 4px; flex-wrap: wrap; }
    .vsep { width: 1px; height: 24px; background: var(--border); }
    .spacer { flex: 1; }

    .pill { display: inline-flex; align-items: center; gap: 6px; padding: 6px 12px; border-radius: 6px; background: var(--surface); border: 1px solid var(--border); font-size: 12px; font-weight: 500; color: var(--text-2); transition: background .12s ease, border-color .12s ease, color .12s ease; }
    .pill:hover { border-color: var(--border-strong); }
    .pill .n { opacity: .6; font-variant-numeric: tabular-nums; }
    .pill.mono { font-family: var(--font-mono); font-weight: 600; }
    .pill.ext[aria-pressed="true"] { background: var(--text-1); color: #fff; border-color: var(--text-1); }
    .pill.soft[aria-pressed="true"] { background: var(--accent-soft); color: var(--accent-fg); border-color: var(--accent); }
    select.pill { -webkit-appearance: none; appearance: none; padding-right: 26px; background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2'><path d='M6 9l6 6 6-6'/></svg>"); background-repeat: no-repeat; background-position: right 9px center; }

    .listhead { display: flex; align-items: baseline; justify-content: space-between; gap: 12px; padding: 4px 28px 8px; }
    .listhead h2 { margin: 0; font-size: 16px; font-weight: 700; color: var(--text-1); }
    .listhead h2 .muted { color: var(--text-3); font-weight: 500; }
    .listhint { font-size: 12px; color: var(--text-3); }

    .list { flex: 1; display: flex; flex-direction: column; gap: 10px; padding: 0 28px 32px; }

    .card { position: relative; display: block; width: 100%; text-align: left; padding: 18px 22px 16px 28px; background: var(--surface); border: 1px solid var(--border); border-radius: 12px; overflow: hidden; transition: border-color .12s ease, box-shadow .12s ease; }
    .card:hover { border-color: var(--border-strong); box-shadow: 0 4px 16px -6px rgba(15,23,42,.12); }
    .card.is-active { border-color: var(--accent); }
    .card-stripe { position: absolute; left: 0; top: 0; bottom: 0; width: 4px; }
    .card-row1 { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; }
    .card-id { min-width: 0; flex: 1; }
    .card-title-line { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
    .card-name { font-size: 15px; font-weight: 600; color: var(--text-1); font-family: var(--font-mono); }
    .ext-tag { padding: 1px 7px; border-radius: 4px; background: var(--bg-3); font: 700 10px/1.6 var(--font-mono); letter-spacing: .04em; color: var(--text-2); }
    .card-path { margin-top: 4px; font-size: 11.5px; color: var(--text-3); font-family: var(--font-mono); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
    .card-metrics { text-align: right; flex-shrink: 0; }
    .card-lines { font-size: 14px; font-weight: 700; color: var(--text-1); font-variant-numeric: tabular-nums; }
    .card-lines small { color: var(--text-3); font-weight: 400; font-size: 11.5px; }
    .card-alerts { margin-top: 3px; display: inline-flex; align-items: center; gap: 4px; font-size: 11px; font-weight: 600; font-variant-numeric: tabular-nums; }
    .card-resumo { margin: 12px 0 0; font-size: 12.5px; line-height: 1.5; color: var(--text-2); overflow: hidden; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; }
    .card-row3 { margin-top: 12px; display: flex; align-items: center; justify-content: space-between; gap: 12px; }
    .card-tags { display: flex; gap: 6px; flex-wrap: wrap; }
    .tag { padding: 3px 9px; border-radius: 99px; background: var(--bg-2); border: 1px solid var(--border); font-size: 11px; font-weight: 500; color: var(--text-2); }
    .card-mini { display: flex; gap: 16px; font-size: 11.5px; color: var(--text-3); font-family: var(--font-mono); font-variant-numeric: tabular-nums; flex-shrink: 0; }
    .card-mini strong { color: var(--text-1); font-weight: 600; }

    .risk-pill { display: inline-flex; align-items: center; gap: 5px; padding: 2px 8px 2px 7px; border-radius: 99px; font-size: 11px; font-weight: 600; }
    .risk-baixa { color: var(--risk-baixa); }
    .risk-baixa.bg { background: var(--risk-baixa-bg); }
    .risk-media { color: var(--risk-media); }
    .risk-media.bg { background: var(--risk-media-bg); }
    .risk-alta { color: var(--risk-alta); }
    .risk-alta.bg { background: var(--risk-alta-bg); }
    .risk-critica { color: var(--risk-critica); }
    .risk-critica.bg { background: var(--risk-critica-bg); }
    .risk-none { color: var(--risk-none); }
    .risk-none.bg { background: var(--risk-none-bg); }

    .empty { display: grid; place-items: center; min-height: 180px; border: 1px dashed var(--border); border-radius: 12px; color: var(--text-3); text-align: center; padding: 24px; }

    .overlay { position: fixed; inset: 0; z-index: 40; background: rgba(15, 23, 42, 0.42); backdrop-filter: blur(8px); -webkit-backdrop-filter: blur(8px); opacity: 0; pointer-events: none; transition: opacity .22s ease; }
    .modal { position: fixed; top: 50%; left: 50%; z-index: 41; width: min(1240px, calc(100vw - 32px)); height: min(860px, calc(100vh - 32px)); transform: translate(-50%, -48%) scale(0.96); opacity: 0; pointer-events: none; transition: opacity .22s ease, transform .22s ease; background: var(--surface); border-radius: 18px; box-shadow: var(--shadow-modal); display: flex; flex-direction: column; overflow: hidden; }
    body.modal-open .overlay { opacity: 1; pointer-events: auto; }
    body.modal-open .modal { opacity: 1; pointer-events: auto; transform: translate(-50%, -50%) scale(1); }

    .modal-nav { position: absolute; top: 16px; right: 18px; z-index: 2; display: flex; gap: 6px; }
    .nav-btn { width: 32px; height: 32px; border-radius: 8px; background: var(--bg-2); border: 1px solid var(--border); color: var(--text-2); font-size: 15px; display: grid; place-items: center; }
    .nav-btn:hover { background: var(--bg-3); }
    .nav-sep { width: 1px; background: var(--border); margin: 4px 4px; }

    .modal-body { flex: 1; min-height: 0; overflow: auto; }
    .dt-head { padding: 28px 40px 0; }
    .dt-dir { font-size: 11.5px; color: var(--text-3); font-family: var(--font-mono); }
    .dt-name { margin: 4px 0 0; font-size: 26px; font-weight: 700; color: var(--text-1); font-family: var(--font-mono); letter-spacing: -0.3px; overflow-wrap: anywhere; }
    .dt-badges { display: flex; gap: 6px; margin-top: 12px; flex-wrap: wrap; }

    .dt-metrics { padding: 24px 40px 0; }
    .dt-metrics-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
    .dt-metric { padding: 14px 16px; background: var(--bg-2); border: 1px solid var(--border); border-radius: 10px; }
    .dt-metric .l { font-size: 11px; color: var(--text-3); }
    .dt-metric .v { font-size: 22px; font-weight: 700; color: var(--text-1); margin-top: 2px; font-variant-numeric: tabular-nums; line-height: 1.1; }
    .dt-metric .v.alta { color: var(--risk-alta); }

    .dt-actions { padding: 24px 40px 0; display: flex; gap: 8px; flex-wrap: wrap; }
    .act { display: inline-flex; align-items: center; gap: 6px; padding: 9px 16px; border-radius: 8px; font-size: 13px; font-weight: 500; background: transparent; color: var(--text-1); border: 1px solid var(--border); transition: background .12s ease; }
    .act:hover { background: var(--bg-2); }
    .act-primary { background: var(--text-1); color: #fff; border-color: var(--text-1); font-weight: 600; }
    .act-primary:hover { background: var(--text-1); opacity: .92; }

    .vsfallback { display: none; gap: 8px; margin: 18px 40px 0; padding: 14px 16px; border-radius: 10px; border: 1px solid var(--risk-media-bg); background: color-mix(in oklab, var(--risk-media-bg) 50%, var(--surface)); }
    .vsfallback.is-visible { display: grid; }
    .vsfallback strong { font-size: 13px; }
    .vsfallback .hint { font-size: 12px; color: var(--text-2); }
    .vsfallback .pair { display: grid; gap: 3px; }
    .vsfallback .pair span { font-size: 11px; color: var(--text-3); }
    .vsfallback code { display: block; overflow-x: auto; padding: 8px 10px; border-radius: 6px; border: 1px solid var(--border); background: var(--surface); color: var(--text-1); font: 12px/1.45 var(--font-mono); white-space: nowrap; }
    .vsfallback .vsactions { display: flex; gap: 8px; flex-wrap: wrap; }

    .dt-tabs { margin-top: 20px; padding: 0 40px; border-bottom: 1px solid var(--border); display: flex; gap: 0; flex-wrap: wrap; }
    .dt-tab { padding: 12px 16px; background: transparent; border: 0; font-size: 13px; font-weight: 600; color: var(--text-3); border-bottom: 2px solid transparent; margin-bottom: -1px; display: inline-flex; align-items: center; gap: 6px; }
    .dt-tab[aria-selected="true"] { color: var(--text-1); border-bottom-color: var(--accent); }
    .dt-tab .count { padding: 0 6px; border-radius: 99px; background: var(--risk-alta-bg); color: var(--risk-alta); font-size: 10.5px; font-weight: 700; }

    .dt-content { padding: 24px 40px 36px; display: flex; flex-direction: column; gap: 22px; }
    .dt-panel { display: none; flex-direction: column; gap: 22px; }
    .dt-panel.is-active { display: flex; }
    .sec-label { font-size: 11px; font-weight: 700; letter-spacing: .09em; color: var(--text-3); }
    .sec-text { margin: 8px 0 0; font-size: 14px; line-height: 1.6; color: var(--text-1); }
    .sec-headrow { display: flex; align-items: baseline; justify-content: space-between; gap: 12px; }

    .data-table { margin-top: 12px; border: 1px solid var(--border); border-radius: 10px; overflow: hidden; }
    table { width: 100%; border-collapse: collapse; font-size: 12.5px; }
    thead th { padding: 8px 16px; font-size: 10.5px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--text-3); background: var(--bg-2); text-align: left; }
    tbody td { padding: 9px 16px; border-top: 1px solid var(--border); color: var(--text-1); vertical-align: top; overflow-wrap: anywhere; }
    td.mono, th.mono { font-family: var(--font-mono); }
    .verb { display: inline-block; width: fit-content; padding: 2px 7px; border-radius: 4px; font: 700 10.5px/1.5 var(--font-mono); }
    .verb-GET { background: var(--verb-get-bg); color: var(--verb-get); }
    .verb-POST { background: var(--verb-post-bg); color: var(--verb-post); }
    .verb-PUT, .verb-PATCH { background: var(--verb-put-bg); color: var(--verb-put); }
    .verb-DELETE { background: var(--verb-delete-bg); color: var(--verb-delete); }

    .chip-wrap { margin-top: 12px; display: flex; flex-wrap: wrap; gap: 6px; }
    .table-chip { padding: 5px 10px; background: var(--bg-2); border: 1px solid var(--border); border-radius: 6px; font: 600 12px/1 var(--font-mono); color: var(--text-2); }

    .risk-list { display: grid; gap: 10px; margin: 0; padding: 0; list-style: none; }
    .risk-item { border: 1px solid var(--border); border-left: 4px solid var(--border); border-radius: 10px; background: var(--surface); padding: 12px 14px; line-height: 1.5; font-size: 13px; }
    .risk-item.r3 { border-left-color: var(--risk-alta); }
    .risk-item.r4 { border-left-color: var(--risk-critica); }
    .risk-item.r2 { border-left-color: var(--risk-media); }
    .risk-item.r1 { border-left-color: var(--risk-baixa); }
    .risk-item .sev { font-weight: 700; }
    .risk-item small { display: block; margin-top: 6px; color: var(--text-3); font-family: var(--font-mono); overflow-wrap: anywhere; }

    .md-view { max-height: 62vh; overflow: auto; border: 1px solid var(--border); border-radius: 10px; background: oklch(0.22 0.014 255); color: oklch(0.95 0.005 240); padding: 16px; font: 12.5px/1.55 var(--font-mono); white-space: pre-wrap; overflow-wrap: anywhere; }

    .toast { position: fixed; right: 16px; bottom: 16px; z-index: 60; padding: 10px 14px; border-radius: 8px; background: var(--text-1); color: #fff; font-size: 13px; box-shadow: 0 10px 30px rgba(15,23,42,.24); opacity: 0; transform: translateY(8px); pointer-events: none; transition: opacity .16s ease, transform .16s ease; }
    .toast.show { opacity: 1; transform: translateY(0); }

    @media (max-width: 1100px) {
      .stats { grid-template-columns: 1fr 1fr; }
      .stats > .stat:nth-child(5) { grid-column: 1 / -1; }
    }
    @media (max-width: 720px) {
      .hdr { padding: 14px 16px; gap: 10px; }
      .stats { grid-template-columns: 1fr 1fr; padding: 14px 16px 0; }
      .sync, .filters, .listhead, .list { padding-left: 16px; padding-right: 16px; }
      .filters { gap: 12px; }
      .vsep { display: none; }
      .dt-head, .dt-metrics, .dt-actions, .dt-tabs, .dt-content { padding-left: 20px; padding-right: 20px; }
      .vsfallback { margin-left: 20px; margin-right: 20px; }
      .dt-metrics-grid { grid-template-columns: 1fr 1fr; }
      .dt-name { font-size: 21px; }
      .card-row3 { flex-direction: column; align-items: flex-start; }
    }
    @media (max-width: 460px) {
      .stats { grid-template-columns: 1fr; }
      .stats > .stat:nth-child(5) { grid-column: auto; }
    }
  </style>
</head>
<body>
  <div class="app">
    <header class="hdr">
      <div class="brand">
        <div class="brand-mark">ADV</div>
        <div>
          <div class="brand-title" id="brandTitle">Documentação</div>
          <div class="brand-sub">Indexado <span class="mono" id="brandIndexed"></span> · viewer estático navegável</div>
        </div>
      </div>
      <label class="search" for="searchInput">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
          <circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>
        </svg>
        <input id="searchInput" type="search" autocomplete="off" placeholder="Buscar fonte, tabela, parâmetro, rota, risco…">
        <span class="kbd">/</span>
      </label>
      <a class="hdr-btn" href="./README.md">README</a>
      <a class="hdr-btn" href="./REFERENCIAS-TOTVS.md">Referências</a>
      <button class="hdr-btn" id="resetButton" type="button">Limpar filtros</button>
    </header>

    <section class="stats" id="stats"></section>

    <div class="sync">
      <span>Última indexação: <strong id="syncAt"></strong>. Para refletir alterações nos Markdown, gere o viewer novamente com <code>build-advpl-docs-viewer.ps1</code> (ou use o modo <code>-Watch</code>).</span>
      <button class="pill" id="copyWatchButton" type="button">Copiar comando watch</button>
    </div>

    <div class="filters">
      <div class="fgroup">
        <span class="flabel">Extensão</span>
        <div class="pillset" id="extFilter"></div>
      </div>
      <div class="vsep"></div>
      <div class="fgroup">
        <span class="flabel">Risco</span>
        <div class="pillset" id="riskFilter"></div>
      </div>
      <div class="vsep"></div>
      <div class="fgroup">
        <span class="flabel">Área</span>
        <div class="pillset" id="areaFilter"></div>
      </div>
      <div class="spacer"></div>
      <select class="pill" id="sortSelect" aria-label="Ordenação">
        <option value="relevance">Ordenar: relevância</option>
        <option value="risk">Ordenar: maior risco</option>
        <option value="lines">Ordenar: mais linhas</option>
        <option value="path">Ordenar: caminho</option>
        <option value="type">Ordenar: tipo</option>
      </select>
      <button class="pill" id="copyListButton" type="button">Copiar lista</button>
    </div>

    <div class="listhead">
      <h2>Fontes documentadas <span class="muted" id="listCount"></span></h2>
      <div class="listhint">clique numa fonte para abrir os detalhes</div>
    </div>

    <div class="list scroll-area" id="docList"></div>
  </div>

  <div class="overlay" id="overlay"></div>
  <div class="modal" id="modal" role="dialog" aria-modal="true" aria-label="Detalhes do fonte">
    <div class="modal-nav">
      <button class="nav-btn" id="prevButton" type="button" title="Anterior" aria-label="Anterior">‹</button>
      <button class="nav-btn" id="nextButton" type="button" title="Próximo" aria-label="Próximo">›</button>
      <div class="nav-sep"></div>
      <button class="nav-btn" id="closeButton" type="button" title="Fechar" aria-label="Fechar">✕</button>
    </div>
    <div class="modal-body scroll-area" id="modalBody"></div>
  </div>

  <div class="toast" id="toast">Copiado</div>

  <script>
    const PAYLOAD = __DOCS_JSON__;
    const docs = PAYLOAD.docs;
    const summary = PAYLOAD.summary;

    const RISK = {
      4: { label: "Crítica", cls: "critica" },
      3: { label: "Alta", cls: "alta" },
      2: { label: "Média", cls: "media" },
      1: { label: "Baixa", cls: "baixa" },
      0: { label: "Sem alerta", cls: "none" },
    };

    const riskCounts = {
      0: docs.length,
      2: docs.filter((d) => d.maxRisk >= 2).length,
      3: docs.filter((d) => d.maxRisk >= 3).length,
      4: docs.filter((d) => d.maxRisk >= 4).length,
    };

    const state = {
      query: "", ext: "todos", risk: 0, area: "Todas", sort: "relevance",
      selected: null, tab: "summary", open: false,
    };

    const els = {
      search: document.getElementById("searchInput"),
      stats: document.getElementById("stats"),
      ext: document.getElementById("extFilter"),
      risk: document.getElementById("riskFilter"),
      area: document.getElementById("areaFilter"),
      sort: document.getElementById("sortSelect"),
      list: document.getElementById("docList"),
      listCount: document.getElementById("listCount"),
      reset: document.getElementById("resetButton"),
      copyList: document.getElementById("copyListButton"),
      copyWatch: document.getElementById("copyWatchButton"),
      brandTitle: document.getElementById("brandTitle"),
      brandIndexed: document.getElementById("brandIndexed"),
      syncAt: document.getElementById("syncAt"),
      overlay: document.getElementById("overlay"),
      modal: document.getElementById("modal"),
      modalBody: document.getElementById("modalBody"),
      prev: document.getElementById("prevButton"),
      next: document.getElementById("nextButton"),
      close: document.getElementById("closeButton"),
      toast: document.getElementById("toast"),
    };

    const riskOptions = [
      { label: "Todos", value: 0, color: "var(--text-3)" },
      { label: "Média+", value: 2, color: "var(--risk-media)" },
      { label: "Alta+", value: 3, color: "var(--risk-alta)" },
      { label: "Crítica", value: 4, color: "var(--risk-critica)" },
    ];
    const extOptions = [
      { label: "Todos", value: "todos" },
      { label: "TLPP", value: "tlpp" },
      { label: "PRW", value: "prw" },
    ];

    function h(value) {
      return String(value ?? "").replace(/[&<>"']/g, (char) => ({
        "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
      }[char]));
    }
    function unique(values) {
      return [...new Set(values.filter(Boolean))].sort((a, b) => a.localeCompare(b, "pt-BR"));
    }
    function truncate(text, max = 150) {
      const clean = String(text || "").trim();
      return clean.length > max ? clean.slice(0, max - 1) + "…" : clean;
    }
    function nf(n) { return Number(n || 0).toLocaleString("pt-BR"); }
    function dirOf(path) {
      const p = String(path || "");
      const i = p.lastIndexOf("/");
      return i >= 0 ? p.slice(0, i + 1) : "";
    }

    function score(doc, query) {
      if (!query) return 0;
      const tokens = query.split(/\s+/).filter(Boolean);
      let value = 0;
      for (const token of tokens) {
        if (doc.source.toLowerCase().includes(token)) value += 8;
        if (doc.title.toLowerCase().includes(token)) value += 7;
        if (doc.type.toLowerCase().includes(token)) value += 4;
        if (doc.area.toLowerCase().includes(token)) value += 3;
        if (doc.search.includes(token)) value += 1;
      }
      return value;
    }

    function filteredDocs() {
      const query = state.query.trim().toLowerCase();
      return docs
        .map((doc) => ({ doc, relevance: score(doc, query) }))
        .filter((entry) => {
          const doc = entry.doc;
          if (query && entry.relevance === 0) return false;
          if (state.ext !== "todos" && doc.extension !== state.ext) return false;
          if (state.area !== "Todas" && doc.area !== state.area) return false;
          if (state.risk > 0 && doc.maxRisk < state.risk) return false;
          return true;
        })
        .sort((a, b) => {
          if (state.sort === "relevance") return b.relevance - a.relevance || b.doc.maxRisk - a.doc.maxRisk || a.doc.source.localeCompare(b.doc.source);
          if (state.sort === "risk") return b.doc.maxRisk - a.doc.maxRisk || b.doc.risks.length - a.doc.risks.length || a.doc.source.localeCompare(b.doc.source);
          if (state.sort === "lines") return b.doc.lines - a.doc.lines || a.doc.source.localeCompare(b.doc.source);
          if (state.sort === "type") return a.doc.type.localeCompare(b.doc.type) || a.doc.source.localeCompare(b.doc.source);
          return a.doc.source.localeCompare(b.doc.source);
        })
        .map((entry) => entry.doc);
    }

    function normalizeVsCodePath(path) {
      const normalized = String(path || "").trim().split(String.fromCharCode(92)).join("/");
      if (/^[A-Za-z]:\//.test(normalized)) {
        return normalized.charAt(0).toLowerCase() + normalized.slice(1);
      }
      return normalized;
    }
    function encodeVsCodePath(path) {
      return normalizeVsCodePath(path)
        .split("/")
        .map((segment, index) => {
          if (index === 0 && /^[a-zA-Z]:$/.test(segment)) return segment;
          return encodeURIComponent(segment);
        })
        .join("/");
    }
    function toVsCodeUri(path) { return "vscode://file/" + encodeVsCodePath(path); }
    function toCodeCommand(path) {
      const safePath = String(path || "").replace(/"/g, '\\"');
      return 'code --goto "' + safePath + '"';
    }
    function showVsCodeFallback(path, uri) {
      const fallback = els.modalBody.querySelector("[data-vscode-fallback]");
      if (!fallback) return;
      const command = toCodeCommand(path);
      fallback.classList.add("is-visible");
      fallback.querySelector("[data-vscode-uri-value]").textContent = uri;
      fallback.querySelector("[data-vscode-command-value]").textContent = command;
      fallback.querySelector("[data-copy-vscode-uri]").onclick = () => copyText(uri);
      fallback.querySelector("[data-copy-vscode-command]").onclick = () => copyText(command);
    }
    function openVsCode(path) {
      if (!path) { showToast("Caminho não encontrado"); return; }
      const uri = toVsCodeUri(path);
      const selectedId = state.selected;
      const link = document.createElement("a");
      link.href = uri;
      link.rel = "noopener";
      document.body.appendChild(link);
      link.click();
      link.remove();
      window.clearTimeout(openVsCode.timer);
      openVsCode.timer = window.setTimeout(() => {
        if (state.selected === selectedId) showVsCodeFallback(path, uri);
      }, 900);
    }

    function renderStats() {
      const parts = String(summary.generatedAt || "").split(" ");
      const genDate = parts[0] || "";
      const hm = (parts[1] || "").slice(0, 5);
      els.brandIndexed.textContent = summary.generatedAt;
      els.syncAt.textContent = summary.generatedAt;
      if (summary.title) { els.brandTitle.textContent = summary.title; document.title = summary.title; }

      const dist = summary.riskDistribution || {};
      const order = ["Baixa", "Média", "Alta", "Crítica"];
      const distColors = { "Baixa": "var(--risk-baixa)", "Média": "var(--risk-media)", "Alta": "var(--risk-alta)", "Crítica": "var(--risk-critica)" };

      const bar = order.map((k) => `<span style="flex:${dist[k] || 0};background:${distColors[k]}" title="${k} · ${dist[k] || 0}"></span>`).join("");
      const legend = order.map((k) => `<div><span class="dot" style="background:${distColors[k]}"></span><span class="k">${k}</span><span class="n">${dist[k] || 0}</span></div>`).join("");

      els.stats.innerHTML = `
        <div class="stat">
          <div class="stat-label">Fontes</div>
          <div class="stat-value">${nf(summary.total)}</div>
          <div class="stat-sub">${nf(summary.tlpp)} TLPP · ${nf(summary.prw)} PRW</div>
        </div>
        <div class="stat">
          <div class="stat-label">Linhas</div>
          <div class="stat-value">${nf(summary.lines)}</div>
          <div class="stat-sub">média ${nf(summary.avgLines)} / fonte</div>
        </div>
        <div class="stat">
          <div class="stat-label">Alertas</div>
          <div class="stat-value alta">${nf(summary.alerts)}</div>
          <div class="stat-sub">${nf(summary.risk.high)} alta+ · ${nf(summary.risk.critical)} crítica</div>
        </div>
        <div class="stat">
          <div class="stat-label">Última indexação</div>
          <div class="stat-value">${h(hm || "--:--")}</div>
          <div class="stat-sub">${h(genDate)} · auto-watch</div>
        </div>
        <div class="stat">
          <div class="stat-label">Distribuição de risco</div>
          <div class="riskbar">${bar}</div>
          <div class="risklegend">${legend}</div>
        </div>
      `;
    }

    function renderFilters() {
      els.ext.innerHTML = extOptions.map((o) => `<button class="pill ext mono" type="button" data-value="${h(o.value)}" aria-pressed="${o.value === state.ext}">${h(o.label)}</button>`).join("");
      els.risk.innerHTML = riskOptions.map((o) => `<button class="pill soft" type="button" data-value="${o.value}" aria-pressed="${o.value === state.risk}"><span class="dot" style="background:${o.color}"></span>${h(o.label)} <span class="n">${riskCounts[o.value]}</span></button>`).join("");
      const areas = ["Todas"].concat(unique(docs.map((d) => d.area)));
      els.area.innerHTML = areas.map((a) => `<button class="pill soft" type="button" data-value="${h(a)}" aria-pressed="${a === state.area}">${h(a)}</button>`).join("");

      els.ext.querySelectorAll("button").forEach((b) => b.addEventListener("click", () => { state.ext = b.dataset.value; render(); }));
      els.risk.querySelectorAll("button").forEach((b) => b.addEventListener("click", () => { state.risk = Number(b.dataset.value); render(); }));
      els.area.querySelectorAll("button").forEach((b) => b.addEventListener("click", () => { state.area = b.dataset.value; render(); }));
    }

    function riskPill(rank) {
      const r = RISK[rank] || RISK[0];
      return `<span class="risk-pill risk-${r.cls} bg"><span class="dot" style="background:var(--risk-${r.cls})"></span>${r.label}</span>`;
    }

    function cardHtml(doc) {
      const r = RISK[doc.maxRisk] || RISK[0];
      const alerts = doc.risks.length;
      const alertColor = alerts === 0 ? "var(--text-3)" : (alerts > 8 ? "var(--risk-critica)" : "var(--risk-alta)");
      const tags = (doc.tags || []).slice(0, 4).map((t) => `<span class="tag">${h(t)}</span>`).join("");
      const updated = doc.updated ? ` <span style="color:var(--text-3)">· ${h(doc.updated.split(" ")[0])}</span>` : "";
      return `
        <button class="card${doc.id === state.selected ? " is-active" : ""}" type="button" data-id="${doc.id}">
          <span class="card-stripe" style="background:var(--risk-${r.cls})"></span>
          <div class="card-row1">
            <div class="card-id">
              <div class="card-title-line">
                <span class="card-name">${h(doc.title)}</span>
                <span class="ext-tag">${h(doc.extension.toUpperCase())}</span>
                ${riskPill(doc.maxRisk)}
              </div>
              <div class="card-path">${h(doc.source)}</div>
            </div>
            <div class="card-metrics">
              <div class="card-lines">${nf(doc.lines)} <small>linhas</small></div>
              <div class="card-alerts" style="color:${alertColor}"><span>⚠</span>${alerts} alertas</div>
            </div>
          </div>
          <p class="card-resumo">${h(doc.objective || "Sem objetivo textual extraído.")}</p>
          <div class="card-row3">
            <div class="card-tags">${tags}</div>
            <div class="card-mini">
              <span><strong>${nf(doc.functions)}</strong> funções</span>
              <span><strong>${nf(doc.tables.length)}</strong> tabelas</span>${updated}
            </div>
          </div>
        </button>
      `;
    }

    function renderList(list) {
      els.listCount.textContent = "· " + list.length + " de " + docs.length;
      if (!list.length) {
        els.list.innerHTML = `<div class="empty">Nenhum fonte encontrado para os filtros atuais.</div>`;
        return;
      }
      els.list.innerHTML = list.map(cardHtml).join("");
      els.list.querySelectorAll(".card").forEach((card) => {
        card.addEventListener("click", () => openModal(Number(card.dataset.id)));
      });
    }

    function renderTable(items, columns, emptyText) {
      if (!items.length) return `<p class="sec-text" style="color:var(--text-3)">${h(emptyText)}</p>`;
      const head = columns.map((c) => `<th class="${c.mono ? "mono" : ""}">${h(c.label)}</th>`).join("");
      const body = items.slice(0, 24).map((item) => "<tr>" + columns.map((c) => `<td class="${c.mono ? "mono" : ""}">${c.render ? c.render(item) : h(c.value(item))}</td>`).join("") + "</tr>").join("");
      return `<div class="data-table"><table><thead><tr>${head}</tr></thead><tbody>${body}</tbody></table></div>`;
    }

    function renderRisks(doc) {
      if (!doc.risks.length) return `<p class="sec-text" style="color:var(--text-3)">Nenhum alerta objetivo registrado neste documento.</p>`;
      return `<ul class="risk-list">` + doc.risks.map((risk) => `
        <li class="risk-item r${risk.rank}">
          <span class="sev risk-${(RISK[risk.rank] || RISK[0]).cls}">${h(risk.severity)}</span> — ${h(risk.message)}
          ${risk.reference ? `<small>${h(risk.reference)}</small>` : ""}
        </li>`).join("") + `</ul>`;
    }

    function renderDetail() {
      const doc = docs.find((d) => d.id === state.selected);
      if (!doc) { els.modalBody.innerHTML = `<div class="empty" style="margin:40px">Selecione um fonte.</div>`; return; }

      const tags = (doc.tags || []).map((t) => `<span class="tag">${h(t)}</span>`).join("");

      const endpoints = renderTable(doc.endpoints, [
        { label: "Verbo", mono: true, render: (i) => `<span class="verb verb-${h(i.verb)}">${h(i.verb)}</span>` },
        { label: "Rota", mono: true, value: (i) => i.path },
        { label: "Linha", mono: true, value: (i) => i.line },
      ], "Nenhuma rota REST detectada.");

      const tables = renderTable(doc.tables, [
        { label: "Alias", mono: true, value: (i) => i.name },
        { label: "Uso", value: (i) => i.use },
        { label: "Campos", mono: true, value: (i) => truncate(i.fields, 130) },
      ], "Nenhuma tabela detectada.");

      const params = renderTable(doc.params, [
        { label: "Parâmetro", mono: true, value: (i) => i.name },
        { label: "Default", value: (i) => i.defaultValue },
        { label: "Uso", value: (i) => truncate(i.use, 130) },
      ], "Nenhum parâmetro detectado.");

      const refs = renderTable(doc.refs, [
        { label: "Referência", value: (i) => i.title },
        { label: "URL", value: (i) => i.url },
      ], "Nenhuma referência oficial extraída.");

      const tableChips = doc.tables.length
        ? `<div class="chip-wrap">` + doc.tables.slice(0, 24).map((t) => `<span class="table-chip">${h(t.name)}</span>`).join("") + `</div>`
        : "";

      const tabs = [["summary", "Resumo"], ["risks", "Riscos"], ["data", "Dados"], ["markdown", "Markdown"]];
      const tabsHtml = tabs.map((entry) => {
        const key = entry[0], label = entry[1];
        const badge = key === "risks" && doc.risks.length ? `<span class="count">${doc.risks.length}</span>` : "";
        return `<button class="dt-tab" type="button" role="tab" data-tab="${key}" aria-selected="${state.tab === key}">${h(label)}${badge}</button>`;
      }).join("");

      els.modalBody.innerHTML = `
        <div class="dt-head">
          <div class="dt-dir">${h(dirOf(doc.source))}</div>
          <h2 class="dt-name">${h(doc.title)}</h2>
          <div class="dt-badges">${riskPill(doc.maxRisk)}${tags}</div>
        </div>
        <div class="dt-metrics">
          <div class="dt-metrics-grid">
            <div class="dt-metric"><div class="l">Linhas</div><div class="v">${nf(doc.lines)}</div></div>
            <div class="dt-metric"><div class="l">Riscos</div><div class="v ${doc.risks.length ? "alta" : ""}">${nf(doc.risks.length)}</div></div>
            <div class="dt-metric"><div class="l">Tabelas</div><div class="v">${nf(doc.tables.length)}</div></div>
            <div class="dt-metric"><div class="l">Rotas</div><div class="v">${nf(doc.endpoints.length)}</div></div>
          </div>
        </div>
        <div class="dt-actions">
          <button class="act act-primary" type="button" data-open-vscode="markdown"><span>↗</span> Abrir Markdown no VS Code</button>
          <button class="act" type="button" data-open-vscode="source">Abrir Fonte no VS Code</button>
          <a class="act" href="./${encodeURI(doc.doc)}">Abrir Markdown no navegador</a>
          <button class="act" type="button" data-copy="${h(doc.source)}">Copiar caminho</button>
        </div>
        <div class="vsfallback" data-vscode-fallback aria-live="polite">
          <div><strong>Se o VS Code não abrir automaticamente</strong><div class="hint">Copie a URI ou execute o comando abaixo.</div></div>
          <div class="pair"><span>URI</span><code data-vscode-uri-value></code></div>
          <div class="pair"><span>Comando</span><code data-vscode-command-value></code></div>
          <div class="vsactions">
            <button class="pill" type="button" data-copy-vscode-uri>Copiar URI</button>
            <button class="pill" type="button" data-copy-vscode-command>Copiar comando</button>
          </div>
        </div>
        <div class="dt-tabs" role="tablist">${tabsHtml}</div>
        <div class="dt-content">
          <section class="dt-panel ${state.tab === "summary" ? "is-active" : ""}" data-panel="summary">
            <div><div class="sec-label">OBJETIVO</div><p class="sec-text">${h(doc.objective || "Sem objetivo textual extraído.")}</p></div>
            <div><div class="sec-headrow"><div class="sec-label">ROTAS · ${doc.endpoints.length}</div></div>${endpoints}</div>
            ${tableChips ? `<div><div class="sec-label">TABELAS · ${doc.tables.length}</div>${tableChips}</div>` : ""}
          </section>
          <section class="dt-panel ${state.tab === "risks" ? "is-active" : ""}" data-panel="risks">
            <div><div class="sec-label">PONTOS DE ATENÇÃO E DIVERGÊNCIAS</div><div style="margin-top:12px">${renderRisks(doc)}</div></div>
          </section>
          <section class="dt-panel ${state.tab === "data" ? "is-active" : ""}" data-panel="data">
            <div><div class="sec-label">TABELAS / ALIASES</div>${tables}</div>
            <div><div class="sec-label">PARÂMETROS DO SISTEMA</div>${params}</div>
            <div><div class="sec-label">REFERÊNCIAS OFICIAIS DA TOTVS</div>${refs}</div>
          </section>
          <section class="dt-panel ${state.tab === "markdown" ? "is-active" : ""}" data-panel="markdown">
            <pre class="md-view scroll-area">${h(doc.content)}</pre>
          </section>
        </div>
      `;

      els.modalBody.querySelectorAll(".dt-tab").forEach((tab) => {
        tab.addEventListener("click", () => { state.tab = tab.dataset.tab; renderDetail(); });
      });
      els.modalBody.querySelectorAll("[data-open-vscode]").forEach((button) => {
        button.addEventListener("click", () => {
          const target = button.dataset.openVscode === "source" ? doc.sourceAbs : doc.docAbs;
          openVsCode(target);
        });
      });
      const copyBtn = els.modalBody.querySelector("[data-copy]");
      if (copyBtn) copyBtn.addEventListener("click", (e) => copyText(e.currentTarget.dataset.copy));
    }

    function openModal(id) {
      state.selected = id;
      state.tab = "summary";
      state.open = true;
      document.body.classList.add("modal-open");
      renderDetail();
      renderList(filteredDocs());
      els.modalBody.scrollTop = 0;
    }
    function closeModal() {
      state.open = false;
      document.body.classList.remove("modal-open");
    }
    function navigate(direction) {
      if (!state.open) return;
      const list = filteredDocs();
      const index = list.findIndex((d) => d.id === state.selected);
      if (index === -1) return;
      const nextIndex = Math.min(list.length - 1, Math.max(0, index + direction));
      openModal(list[nextIndex].id);
    }

    async function copyText(text) {
      try { await navigator.clipboard.writeText(text); showToast("Copiado"); }
      catch (err) { showToast("Não foi possível copiar"); }
    }
    function showToast(message) {
      els.toast.textContent = message;
      els.toast.classList.add("show");
      window.clearTimeout(showToast.timer);
      showToast.timer = window.setTimeout(() => els.toast.classList.remove("show"), 1600);
    }
    function resetFilters() {
      state.query = ""; state.ext = "todos"; state.risk = 0; state.area = "Todas"; state.sort = "relevance";
      els.search.value = ""; els.sort.value = "relevance";
      render();
    }
    function render() {
      renderFilters();
      renderList(filteredDocs());
    }

    els.search.addEventListener("input", (e) => { state.query = e.target.value; render(); });
    els.sort.addEventListener("change", (e) => { state.sort = e.target.value; render(); });
    els.reset.addEventListener("click", resetFilters);
    els.copyList.addEventListener("click", () => copyText(filteredDocs().map((d) => d.source).join("\n")));
    els.copyWatch.addEventListener("click", () => copyText("build-advpl-docs-viewer.ps1 -Watch"));
    els.overlay.addEventListener("click", closeModal);
    els.close.addEventListener("click", closeModal);
    els.prev.addEventListener("click", () => navigate(-1));
    els.next.addEventListener("click", () => navigate(1));
    window.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && state.open) { closeModal(); return; }
      if (state.open && e.key === "ArrowLeft") { navigate(-1); return; }
      if (state.open && e.key === "ArrowRight") { navigate(1); return; }
      if (e.key === "/" && document.activeElement !== els.search && !state.open) {
        e.preventDefault();
        els.search.focus();
      }
    });

    renderStats();
    render();
  </script>
</body>
</html>
'@

    return $template.Replace("__DOCS_JSON__", $json)
}

function Invoke-BuildViewer {
    $payload = Get-ViewerPayload
    $html = New-ViewerHtml -Payload $payload
    $target = Join-Path $DocsRoot $OutputName
    [System.IO.File]::WriteAllText($target, $html, $Utf8NoBom)

    [pscustomobject]@{
        Output = $target
        Docs = $payload.docs.Count
        IndexedAt = $payload.summary.generatedAt
        Bytes = (Get-Item -LiteralPath $target).Length
    }
}

if ($Watch) {
    Invoke-BuildViewer | ConvertTo-Json
    $watcher = [System.IO.FileSystemWatcher]::new($DocsRoot, "*.md")
    $watcher.IncludeSubdirectories = $true
    $watcher.EnableRaisingEvents = $true

    $subscriptions = @(
        Register-ObjectEvent -InputObject $watcher -EventName Changed -SourceIdentifier "DocsViewerChanged"
        Register-ObjectEvent -InputObject $watcher -EventName Created -SourceIdentifier "DocsViewerCreated"
        Register-ObjectEvent -InputObject $watcher -EventName Deleted -SourceIdentifier "DocsViewerDeleted"
        Register-ObjectEvent -InputObject $watcher -EventName Renamed -SourceIdentifier "DocsViewerRenamed"
    )

    try {
        Write-Host "Observando alterações em $DocsRoot. Pressione Ctrl+C para encerrar."
        while ($true) {
            $event = Wait-Event -Timeout 1
            if ($null -eq $event) { continue }
            Get-Event | Remove-Event
            Start-Sleep -Milliseconds 350
            Get-Event | Remove-Event
            Invoke-BuildViewer | ConvertTo-Json
        }
    } finally {
        foreach ($subscription in $subscriptions) {
            Unregister-Event -SubscriptionId $subscription.Id -ErrorAction SilentlyContinue
        }
        $watcher.Dispose()
    }
} else {
    Invoke-BuildViewer | ConvertTo-Json
}
