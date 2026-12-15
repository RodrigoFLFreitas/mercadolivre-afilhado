[CmdletBinding()]
param(
    [string]$Root = (Get-Location).Path,
    [string]$DocsFolderName = "docs",
    [string]$DocsPath
)

Set-StrictMode -Version 3.0
$ErrorActionPreference = "Stop"

$Root = (Resolve-Path -LiteralPath $Root).Path
$generatedAt = Get-Date
$AnsiEncoding = [System.Text.Encoding]::GetEncoding([System.Globalization.CultureInfo]::CurrentCulture.TextInfo.ANSICodePage)

if (-not [string]::IsNullOrWhiteSpace($DocsPath)) {
    if ([System.IO.Path]::IsPathRooted($DocsPath)) {
        $docsRoot = [System.IO.Path]::GetFullPath($DocsPath)
    } else {
        $docsRoot = [System.IO.Path]::GetFullPath((Join-Path $Root $DocsPath))
    }
} else {
    $docsRoot = [System.IO.Path]::GetFullPath((Join-Path $Root $DocsFolderName))
}

$rootNormalized = $Root.TrimEnd([char]'\', [char]'/')
$docsNormalized = $docsRoot.TrimEnd([char]'\', [char]'/')

if ($docsNormalized.Equals($rootNormalized, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "O caminho da documentação não pode ser igual à raiz do repositório ($Root). Forneça uma subpasta ou um caminho dedicado."
}

$rootWithSep = $rootNormalized + [System.IO.Path]::DirectorySeparatorChar
$docsWithSep = $docsNormalized + [System.IO.Path]::DirectorySeparatorChar
if ($rootWithSep.StartsWith($docsWithSep, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "O caminho da documentação ($docsRoot) não pode conter a raiz do repositório ($Root)."
}

$referencesPath = Join-Path $docsRoot "REFERENCIAS-TOTVS.md"
$readmePath = Join-Path $docsRoot "README.md"
$manifestPath = Join-Path $docsRoot ".advpl-doc-manifest.json"

$excludedDirectoryNames = @(
    ".git", ".svn", ".hg", ".idea", ".vscode", ".next", ".turbo",
    "node_modules", "dist", "build", "coverage", "bin", "obj",
    ".agents", ".claude"
)

$referenceCatalog = @(
    [pscustomobject]@{
        Key   = "tlpp"
        Title = "Suporte a TLPP no Protheus"
        Url   = "https://tdn.totvs.com/display/framework/Suporte%2Ba%2BTLPP%2Bno%2BProtheus"
        Note  = "Referência oficial da TOTVS para uso de TLPP, ExistBlock e ExecBlock."
    }
    [pscustomobject]@{
        Key   = "mvc-pe"
        Title = "Pontos de Entrada para fontes AdvPL desenvolvidos utilizando o conceito MVC"
        Url   = "https://tdn.totvs.com/display/framework/Pontos%2Bde%2BEntrada%2Bpara%2Bfontes%2BAdvpl%2Bdesenvolvidos%2Butilizando%2Bo%2Bconceito%2BMVC"
        Note  = "Referência oficial da TOTVS para comportamento de pontos de entrada em fontes MVC."
    }
    [pscustomobject]@{
        Key   = "fwformmodel"
        Title = "FWFormModel"
        Url   = "https://tdn.totvs.com/display/framework/FWFormModel"
        Note  = "Documentação oficial da classe Model do Framework MVC."
    }
    [pscustomobject]@{
        Key   = "fwformview"
        Title = "FWFormView"
        Url   = "https://tdn.totvs.com/display/framework/FWFormView"
        Note  = "Documentação oficial da classe View do Framework MVC."
    }
    [pscustomobject]@{
        Key   = "mpformmodel"
        Title = "MPFormModel"
        Url   = "https://tdn.totvs.com/display/framework/MPFormModel"
        Note  = "Documentação oficial da especialização de Model usada em rotinas MVC."
    }
    [pscustomobject]@{
        Key   = "fwmbrowse"
        Title = "FWMBrowse"
        Url   = "https://tdn.totvs.com/display/framework/FWMBrowse"
        Note  = "Documentação oficial do componente Browse do Framework MVC."
    }
    [pscustomobject]@{
        Key   = "dbselectarea"
        Title = "DBSelectArea"
        Url   = "https://tdn.totvs.com/display/tec/DBSelectArea"
        Note  = "Referência oficial para seleção de alias/área de trabalho em AdvPL."
    }
    [pscustomobject]@{
        Key   = "reclock"
        Title = "RecLock"
        Url   = "https://tdn.totvs.com/pages/viewpage.action?pageId=24347041"
        Note  = "Referência oficial para bloqueio de registros antes de gravação."
    }
    [pscustomobject]@{
        Key   = "tcquery"
        Title = "Comando TCQUERY"
        Url   = "https://tdn.totvs.com/display/tec/Comando%2BTCQUERY"
        Note  = "Referência oficial para consultas TopConn em AdvPL."
    }
    [pscustomobject]@{
        Key   = "wsservice"
        Title = "WSSERVICE"
        Url   = "https://tdn.totvs.com/display/tec/WSSERVICE"
        Note  = "Referência oficial para publicação de web services com WSSERVICE e WSMETHOD."
    }
    [pscustomobject]@{
        Key   = "wsrestful"
        Title = "WSRESTFUL"
        Url   = "https://tdn.totvs.com/display/framework/WSRESTFUL"
        Note  = "Referência oficial para publicação de serviços REST no Framework do Protheus."
    }
    [pscustomobject]@{
        Key   = "treport"
        Title = "TReport"
        Url   = "https://tdn.totvs.com/display/framework/TReport"
        Note  = "Documentação oficial do framework de relatórios do Protheus."
    }
    [pscustomobject]@{
        Key   = "trsection"
        Title = "TRSection"
        Url   = "https://tdn.totvs.com/display/framework/TRSection"
        Note  = "Documentação oficial para seções de relatórios construídos com TReport."
    }
    [pscustomobject]@{
        Key   = "trcell"
        Title = "TRCell"
        Url   = "https://tdn.totvs.com/display/framework/TRCell"
        Note  = "Documentação oficial para células e colunas em relatórios TReport."
    }
)

$temporaryAliases = @(
    "TMP", "TMP1", "TMP2", "TMP3", "TMPMKP", "TMPC7", "TMPSQL",
    "QRY", "QRY1", "QRY2", "QUERY", "CALIAS", "_CALIAS",
    "CQUERY", "XP1", "QRTX", "TMPSD2", "TMPSA1"
)

function Convert-ToUnixPath {
    param([string]$Path)

    return ($Path -replace "\\", "/")
}

function Get-PathRelative {
    param(
        [Parameter(Mandatory)] [string]$BasePath,
        [Parameter(Mandatory)] [string]$TargetPath
    )

    $base = [System.IO.Path]::GetFullPath($BasePath).TrimEnd([char]'\', [char]'/')
    $target = [System.IO.Path]::GetFullPath($TargetPath)

    if ($target.StartsWith($base + [System.IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $target.Substring($base.Length + 1)
    }

    if ($target.Equals($base, [System.StringComparison]::OrdinalIgnoreCase)) {
        return ""
    }

    $baseUri = [System.Uri](($base + [System.IO.Path]::DirectorySeparatorChar) -replace '\\', '/')
    $targetUri = [System.Uri]($target -replace '\\', '/')
    $rel = [System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($targetUri).ToString())
    return $rel -replace '/', '\'
}

function Get-UniqueValues {
    param([object[]]$Values)

    $result = New-Object System.Collections.Generic.List[string]
    foreach ($value in $Values) {
        $text = ([string]$value).Trim()
        if ([string]::IsNullOrWhiteSpace($text)) {
            continue
        }

        if (-not $result.Contains($text)) {
            [void]$result.Add($text)
        }
    }

    return $result.ToArray()
}

function Test-IsLegacyHeaderText {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $false
    }

    $normalized = ($Text -replace "\s+", " ").Trim()
    $legacyPattern = '(?i)\b(Funcao|funcao|Metodo|metodo|parametro|parametros|integracao|integracoes|servico|servicos|nao|ja|apos|atraves|preco|precos|credito|creditos|descricao|informacoes|operacao|operacoes|configuracao|validacao|titulo|titulos)\b'

    return $normalized -match $legacyPattern
}

function Format-HeaderDerivedText {
    param(
        [string]$Text,
        [string]$LiteralPrefix = "Descrição herdada do cabeçalho do fonte"
    )

    $normalized = ($Text -replace "\s+", " ").Trim()
    if ([string]::IsNullOrWhiteSpace($normalized)) {
        return [pscustomobject]@{
            Text      = $null
            IsLiteral = $false
        }
    }

    if (Test-IsLegacyHeaderText -Text $normalized) {
        return [pscustomobject]@{
            Text      = ('{0}: "{1}"' -f $LiteralPrefix, $normalized)
            IsLiteral = $true
        }
    }

    return [pscustomobject]@{
        Text      = $normalized
        IsLiteral = $false
    }
}

function Get-MojibakeScore {
    param([string]$Value)

    if ([string]::IsNullOrEmpty($Value)) {
        return 0
    }

    return ([regex]::Matches($Value, 'Ã.|Â.|�')).Count
}

function Normalize-Whitespace {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return ""
    }

    return ($Value -replace "\s+", " ").Trim()
}

function Normalize-HumanText {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return ""
    }

    $text = Normalize-Whitespace -Value $Value
    $replacements = @(
        @('\bParamentro\b', 'Parâmetro'),
        @('\bparamentro\b', 'parâmetro'),
        @('\bParamentros\b', 'Parâmetros'),
        @('\bparamentros\b', 'parâmetros'),
        @('\bParametro\b', 'Parâmetro'),
        @('\bparametro\b', 'parâmetro'),
        @('\bParametros\b', 'Parâmetros'),
        @('\bparametros\b', 'parâmetros'),
        @('\bMetodo\b', 'Método'),
        @('\bmetodo\b', 'método'),
        @('\bMetodos\b', 'Métodos'),
        @('\bmetodos\b', 'métodos'),
        @('\bOperacao\b', 'Operação'),
        @('\boperacao\b', 'operação'),
        @('\bOperacoes\b', 'Operações'),
        @('\boperacoes\b', 'operações'),
        @('\bDescricao\b', 'Descrição'),
        @('\bdescricao\b', 'descrição'),
        @('\bIntegracao\b', 'Integração'),
        @('\bintegracao\b', 'integração'),
        @('\bConfiguracao\b', 'Configuração'),
        @('\bconfiguracao\b', 'configuração'),
        @('\bConfiguracoes\b', 'Configurações'),
        @('\bconfiguracoes\b', 'configurações'),
        @('\bCodigo\b', 'Código'),
        @('\bcodigo\b', 'código'),
        @('\bInformacoes\b', 'Informações'),
        @('\binformacoes\b', 'informações'),
        @('\bServico\b', 'Serviço'),
        @('\bservico\b', 'serviço'),
        @('\bFuncao\b', 'Função'),
        @('\bfuncao\b', 'função'),
        @('\bLogica\b', 'Lógica'),
        @('\blogica\b', 'lógica'),
        @('\bRelatorio\b', 'Relatório'),
        @('\brelatorio\b', 'relatório'),
        @('\bRelatorios\b', 'Relatórios'),
        @('\brelatorios\b', 'relatórios'),
        @('\bConteudo\b', 'Conteúdo'),
        @('\bconteudo\b', 'conteúdo'),
        @('\bResponsavel\b', 'Responsável'),
        @('\bresponsavel\b', 'responsável'),
        @('\bNao\b', 'Não'),
        @('\bnao\b', 'não'),
        @('\bREST\b', 'REST'),
        @('\bRest\b', 'REST'),
        @('\brest\b', 'REST'),
        @('\bTambem\b', 'Também'),
        @('\btambem\b', 'também')
    )

    foreach ($replacement in $replacements) {
        $text = [regex]::Replace($text, $replacement[0], $replacement[1])
    }

    return ($text -replace "\s+", " ").Trim()
}

function Ensure-Period {
    param([string]$Value)

    $trimmed = ([string]$Value).Trim()
    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        return ""
    }

    if ($trimmed -match '[.!?]$') {
        return $trimmed
    }

    return "$trimmed."
}

function Convert-ToSentenceCase {
    param([string]$Value)

    $text = ([string]$Value).Trim()
    if ([string]::IsNullOrWhiteSpace($text)) {
        return ""
    }

    if ($text.Length -eq 1) {
        return $text.ToUpper()
    }

    return $text.Substring(0, 1).ToUpper() + $text.Substring(1)
}

function New-OrderedSet {
    return [System.Collections.Specialized.OrderedDictionary]::new()
}

function Add-OrderedValue {
    param(
        [System.Collections.Specialized.OrderedDictionary]$Dictionary,
        [string]$Value
    )

    $normalized = ([string]$Value).Trim()
    if ([string]::IsNullOrWhiteSpace($normalized)) {
        return
    }

    if (-not $Dictionary.Contains($normalized)) {
        $Dictionary.Add($normalized, $true)
    }
}

function Get-Values {
    param([System.Collections.Specialized.OrderedDictionary]$Dictionary)

    return @($Dictionary.Keys)
}

function Read-SourceText {
    param([string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return [System.Text.Encoding]::UTF8.GetString($bytes, 3, $bytes.Length - 3)
    }

    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
        return [System.Text.Encoding]::Unicode.GetString($bytes, 2, $bytes.Length - 2)
    }

    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) {
        return [System.Text.Encoding]::BigEndianUnicode.GetString($bytes, 2, $bytes.Length - 2)
    }

    $utf8Text = [System.Text.Encoding]::UTF8.GetString($bytes)
    $ansiText = $AnsiEncoding.GetString($bytes)

    if ((Get-MojibakeScore -Value $utf8Text) -le (Get-MojibakeScore -Value $ansiText)) {
        return $utf8Text
    }

    return $ansiText
}

function Get-LogicalLineCount {
    param([string]$Value)

    if ([string]::IsNullOrEmpty($Value)) {
        return 0
    }

    $lineBreaks = [regex]::Matches($Value, "`r`n|`n|`r").Count
    if ($Value -match "(`r`n|`n|`r)$") {
        return $lineBreaks
    }

    return $lineBreaks + 1
}

function Test-IsExcludedPath {
    param(
        [string]$Path,
        [string]$RepositoryRoot,
        [string[]]$ExcludedDirNames
    )

    $relative = Get-PathRelative -BasePath $RepositoryRoot -TargetPath $Path
    $segments = $relative -split "\\"
    foreach ($segment in $segments) {
        if ($ExcludedDirNames -contains $segment) {
            return $true
        }
    }

    return $false
}

function Get-ExistingDocFiles {
    param([string]$DocsRootPath)

    if (-not (Test-Path -LiteralPath $DocsRootPath)) {
        return @()
    }

    return @(
        Get-ChildItem -LiteralPath $DocsRootPath -Recurse -File -Filter "*.md" -ErrorAction SilentlyContinue |
            ForEach-Object { $_.FullName }
    )
}

function Remove-EmptyDirectories {
    param([string]$RootPath)

    if (-not (Test-Path -LiteralPath $RootPath)) {
        return
    }

    $directories = @(
        Get-ChildItem -LiteralPath $RootPath -Recurse -Directory -ErrorAction SilentlyContinue |
            Sort-Object -Property { $_.FullName.Length } -Descending
    )

    foreach ($directory in $directories) {
        if (-not (Test-Path -LiteralPath $directory.FullName)) {
            continue
        }

        $hasContent = @(Get-ChildItem -LiteralPath $directory.FullName -Force -ErrorAction SilentlyContinue).Count -gt 0
        if (-not $hasContent) {
            Remove-Item -LiteralPath $directory.FullName -Force -ErrorAction SilentlyContinue
        }
    }
}

function Get-DocHeaderInfo {
    param([string[]]$Lines)

    $headerDescription = $null
    $headerOrigin = "inferência da estrutura do código"
    $docByFunction = @{}

    for ($index = 0; $index -lt $Lines.Count; $index++) {
        if ($Lines[$index] -notmatch "Protheus\.doc") {
            continue
        }

        $descriptionLines = New-Object System.Collections.Generic.List[string]
        for ($cursor = $index + 1; $cursor -lt $Lines.Count; $cursor++) {
            $currentLine = $Lines[$cursor].Trim()

            if (
                $currentLine -match "^@" -or
                $currentLine -match "^\*/" -or
                $currentLine -match "^\*\/" -or
                $currentLine -match "^/\*/" -or
                $currentLine -match "^/\*$"
            ) {
                break
            }

            $cleanLine = ($currentLine -replace "^\*+\s*", "").Trim()
            if (-not [string]::IsNullOrWhiteSpace($cleanLine)) {
                [void]$descriptionLines.Add($cleanLine)
            }
        }

        $description = ($descriptionLines -join " ").Trim()
        if ([string]::IsNullOrWhiteSpace($description)) {
            continue
        }

        if (-not $headerDescription) {
            $headerDescription = $description
            $headerOrigin = "cabeçalho Protheus.doc do arquivo"
        }

        for ($functionCursor = $index + 1; $functionCursor -lt [Math]::Min($index + 12, $Lines.Count); $functionCursor++) {
            if ($Lines[$functionCursor] -match "^\s*(User Function|Static Function|Method)\s+([A-Za-z0-9_]+)") {
                $functionName = $matches[2]
                if (-not $docByFunction.ContainsKey($functionName)) {
                    $docByFunction[$functionName] = $description
                }
                break
            }
        }
    }

    if (-not $headerDescription) {
        foreach ($line in ($Lines | Select-Object -First 25)) {
            if ($line -match "(?i)Objetivo\s*:\s*(.+)$") {
                $headerDescription = $matches[1].Trim()
                $headerOrigin = "comentário inicial do arquivo"
                break
            }

            if ($line -match "(?i)Descri[cç][aã]o\s*:\s*(.+)$") {
                $headerDescription = $matches[1].Trim()
                $headerOrigin = "comentário inicial do arquivo"
                break
            }
        }
    }

    $uniqueDescriptions = @(
        Get-UniqueValues ($docByFunction.Values | Sort-Object)
    )

    return [pscustomobject]@{
        Description            = $headerDescription
        DescriptionFrom        = $headerOrigin
        FunctionDocs           = $docByFunction
        FunctionDocCount       = $docByFunction.Count
        UniqueDescriptionCount = $uniqueDescriptions.Count
    }
}

function Get-ClassInfo {
    param([string]$Content)

    $names = New-Object System.Collections.Generic.List[string]
    $pattern = [regex]'(?im)^\s*Class\s+([A-Za-z0-9_]+)'
    foreach ($match in $pattern.Matches($Content)) {
        [void]$names.Add($match.Groups[1].Value.Trim())
    }

    return @(
        Get-UniqueValues ($names | Sort-Object) |
            ForEach-Object { [pscustomobject]@{ Name = $_ } }
    )
}

function Get-FunctionInfo {
    param(
        [string]$Content,
        [hashtable]$Descriptions
    )

    $items = New-Object System.Collections.Generic.List[object]
    $pattern = [regex]'(?im)^\s*(User Function|Static Function|Method)\s+([A-Za-z0-9_]+)\s*\(([^)]*)\)'
    foreach ($match in $pattern.Matches($Content)) {
        $kind = $match.Groups[1].Value.Trim()
        $name = $match.Groups[2].Value.Trim()
        $params = ($match.Groups[3].Value -replace "\s+", " ").Trim()
        $signature = if ([string]::IsNullOrWhiteSpace($params)) { "$name()" } else { "$name($params)" }
        $description = $null

        if ($Descriptions.ContainsKey($name)) {
            $description = $Descriptions[$name]
        }

        if ($description -match '^(description|return_description)$') {
            $description = $null
        }

        $items.Add([pscustomobject]@{
            Kind        = $kind
            Name        = $name
            Signature   = $signature
            Description = $description
        }) | Out-Null
    }

    return $items.ToArray()
}

function Get-WsMethodInfo {
    param([string]$Content)

    $order = New-OrderedSet
    $entries = @{}
    $httpVerbs = @('GET', 'POST', 'PUT', 'DELETE', 'PATCH')
    $keywords = @('DESCRIPTION', 'WSSYNTAX', 'PATH', 'PRODUCES', 'CONSUMES', 'WSRECEIVE', 'WSSEND', 'WSSERVICE', 'WSREST', 'QUERYPARAM', 'HEADERPARAM')

    foreach ($match in [regex]::Matches($Content, '(?im)^\s*WSMETHOD\s+(?!BEGIN\b|END\b)(?<body>.+?)\s*$')) {
        $body = $match.Groups['body'].Value.Trim()
        if ([string]::IsNullOrWhiteSpace($body)) {
            continue
        }

        $tokens = @([regex]::Matches($body, '[A-Za-z_][A-Za-z0-9_]*') | ForEach-Object { $_.Value })
        if ($tokens.Count -eq 0) {
            continue
        }

        $verb = $null
        $methodName = $tokens[0]
        $first = $tokens[0].ToUpperInvariant()
        if ($httpVerbs -contains $first) {
            $verb = $first
            $methodName = $first
            if ($tokens.Count -gt 1) {
                $candidate = $tokens[1]
                if ($keywords -notcontains $candidate.ToUpperInvariant()) {
                    $methodName = $candidate
                }
            }
        }

        $displayName = if ($verb -and $methodName -ne $verb) { "$verb $methodName" } else { $methodName }
        Add-OrderedValue -Dictionary $order -Value $displayName

        if (-not $entries.ContainsKey($displayName)) {
            $entries[$displayName] = [pscustomobject]@{
                Name        = $displayName
                Description = $null
                WsSyntax    = $null
                Path        = $null
            }
        }

        $descriptionMatch = [regex]::Match($body, '(?i)\bDESCRIPTION\s+["''](?<value>[^"'']+)["'']')
        if ($descriptionMatch.Success -and -not $entries[$displayName].Description) {
            $entries[$displayName].Description = Ensure-Period (Normalize-HumanText $descriptionMatch.Groups['value'].Value)
        }

        $syntaxMatch = [regex]::Match($body, '(?i)\bWSSYNTAX\s+["''](?<value>[^"'']+)["'']')
        if ($syntaxMatch.Success -and -not $entries[$displayName].WsSyntax) {
            $entries[$displayName].WsSyntax = Normalize-Whitespace $syntaxMatch.Groups['value'].Value
        }

        $pathMatch = [regex]::Match($body, '(?i)\bPATH\s+["''](?<value>[^"'']*)["'']')
        if ($pathMatch.Success -and -not $entries[$displayName].Path) {
            $entries[$displayName].Path = Normalize-Whitespace $pathMatch.Groups['value'].Value
        }
    }

    return @(
        Get-Values -Dictionary $order |
            ForEach-Object { $entries[$_] }
    )
}

function Get-DetectedTables {
    param([string]$Content)

    $values = New-OrderedSet
    $patterns = @(
        '(?im)\b([A-Z][A-Z0-9_]{2,})\s*->',
        '(?im)\b(?:DBSELECTAREA|POSICIONE|XFILIAL|RETSQLNAME|RETSQLTAB|MSSEEK|DBSEEK|FWLOADMODEL|SETALIAS)\s*\(\s*["'']([A-Z][A-Z0-9_]{2,})["'']',
        '(?im)\bFWFORMSTRUCT\s*\(\s*[12]\s*,\s*["'']([A-Z][A-Z0-9_]{2,})["'']',
        '(?im)RecLock\(\s*["'']([A-Z][A-Z0-9_]{2,})["'']\s*,',
        '(?im)%table:\s*([A-Z][A-Z0-9_]{2,})%'
    )

    foreach ($pattern in $patterns) {
        foreach ($match in ([regex]$pattern).Matches($Content)) {
            $table = $match.Groups[1].Value.Trim().ToUpperInvariant()
            if ($table -notmatch '^[A-Z][A-Z0-9_]{1,12}$') {
                continue
            }

            if ($temporaryAliases -contains $table) {
                continue
            }

            Add-OrderedValue -Dictionary $values -Value $table
        }
    }

    return @(Get-Values -Dictionary $values | Sort-Object)
}

function Get-DetectedParameters {
    param([string]$Content)

    $values = New-OrderedSet
    $patterns = @(
        '(?im)(?:GetMV|GetNewPar|SuperGetMV)\(\s*["'']([^"'']+)["'']',
        '(?im)\b(MV_[A-Z0-9_]+)\b',
        '(?im)\b(ZZ_[A-Z0-9_]+)\b'
    )

    foreach ($pattern in $patterns) {
        foreach ($match in ([regex]$pattern).Matches($Content)) {
            Add-OrderedValue -Dictionary $values -Value $match.Groups[1].Value.Trim().ToUpperInvariant()
        }
    }

    return @(Get-Values -Dictionary $values | Sort-Object)
}

function Get-ExecBlocks {
    param([string]$Content)

    $matches = New-Object System.Collections.Generic.List[string]
    $pattern = [regex]'(?im)ExecBlock\(\s*["'']([^"'']+)["'']'
    foreach ($match in $pattern.Matches($Content)) {
        [void]$matches.Add($match.Groups[1].Value.Trim())
    }

    return Get-UniqueValues ($matches | Sort-Object)
}

function Get-UFunctions {
    param([string]$Content)

    $matches = New-Object System.Collections.Generic.List[string]
    $pattern = [regex]'(?im)\bU_([A-Za-z0-9_]+)\b'
    foreach ($match in $pattern.Matches($Content)) {
        [void]$matches.Add($match.Groups[1].Value.Trim())
    }

    return Get-UniqueValues ($matches | Sort-Object)
}

function Get-Includes {
    param([string]$Content)

    $matches = New-Object System.Collections.Generic.List[string]
    $pattern = [regex]'(?im)^\s*#include\s+["'']([^"'']+)["'']'
    foreach ($match in $pattern.Matches($Content)) {
        [void]$matches.Add($match.Groups[1].Value.Trim().ToUpperInvariant())
    }

    return Get-UniqueValues ($matches | Sort-Object)
}

function Get-RestVerbs {
    param([string]$Content)

    $verbs = New-Object System.Collections.Generic.List[string]
    foreach ($verb in @('GET', 'POST', 'PUT', 'DELETE', 'PATCH')) {
        if ($Content -match ("(?im)^\s*@" + $verb + "\b|^\s*WSMETHOD\s+" + $verb + "\b")) {
            [void]$verbs.Add($verb)
        }
    }

    return Get-UniqueValues $verbs
}

function Test-IsReportSource {
    param(
        [string]$RelativePath,
        [string]$Content
    )

    $normalizedPath = $RelativePath -replace "/", "\"
    return ($normalizedPath -match '(?i)(^|\\)RELATORIO(S)?(\\|$)' -or $Content -match '(?i)\b(TReport|TRSection|TRCell|RPTStatus|SetPrint|Cabec)\b')
}

function Test-IsMvcSource {
    param(
        [string]$Content,
        [string[]]$Includes
    )

    $hasModelDef = $Content -match '(?im)^\s*Static\s+Function\s+ModelDef\('
    $hasViewDef  = $Content -match '(?im)^\s*Static\s+Function\s+ViewDef\('
    $hasMenuDef  = $Content -match '(?im)^\s*Static\s+Function\s+MenuDef\('

    $hasMvcCall = $Content -match '(?i)\b(FWLoadModel|FWMVCRotAuto|FWMBrowse|MPFormModel|FWFormModelStruct|FWFormViewStruct|FWFormModel|FWFormView)\s*\('

    return (
        ($hasModelDef -and $hasViewDef) -or
        ($hasModelDef -and $hasMenuDef) -or
        $hasMvcCall
    )
}

function Is-GenericObjective {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $true
    }

    $normalized = Normalize-Whitespace -Value $Value
    $patterns = @(
        'rotina customizada do protheus',
        'constru[ií]da a partir das fun[cç][õo]es declaradas neste fonte',
        'executa a l[óo]gica customizada prevista pelo fonte',
        'rotina advpl criada a partir da estrutura do arquivo',
        '^rotinas? para integra[cç][ãa]o com webservice\.?$',
        '^rotina advpl centrada em .+ e nas fun[cç][õo]es auxiliares declaradas no mesmo fonte\.?$',
        '\.\.',
        'm[ée]todo\(s\)'
    )

    foreach ($pattern in $patterns) {
        if ($normalized -match $pattern) {
            return $true
        }
    }

    return $false
}

function Get-ServiceDescription {
    param([string]$Content)

    $match = [regex]::Match($Content, '(?im)^\s*WSSERVICE\s+[A-Za-z_][A-Za-z0-9_]*(?:\s+DESCRIPTION\s+["'']([^"'']+)["''])?')
    if ($match.Success -and $match.Groups[1].Success) {
        return $match.Groups[1].Value.Trim()
    }

    return $null
}

function Get-RestDescription {
    param([string]$Content)

    $match = [regex]::Match($Content, '(?im)^\s*WSRESTFUL\s+[A-Za-z_][A-Za-z0-9_]*(?:\s+DESCRIPTION\s+["'']([^"'']+)["''])?')
    if ($match.Success -and $match.Groups[1].Success) {
        return $match.Groups[1].Value.Trim()
    }

    return $null
}

function Get-AnalysisObservation {
    param([string]$SummarySource)

    if ($SummarySource -eq 'inferência da estrutura do código') {
        return 'quando o código não traz um cabeçalho funcional completo, o texto foi inferido a partir da estrutura das funções, comentários e acessos identificados.'
    }

    return 'objetivo, descrições expostas e referências foram recalculados diretamente do próprio fonte; quando não há metadados suficientes, a documentação permanece inferida pela estrutura identificada.'
}

function Get-TypeLabel {
    param(
        [string]$RelativePath,
        [string]$Content,
        [object[]]$Classes,
        [object[]]$WsMethods,
        [string[]]$Includes
    )

    $normalizedPath = $RelativePath -replace "/", "\"

    if ($WsMethods.Count -gt 0 -or $Content -match '(?im)^\s*WSSERVICE\s+') {
        return 'Web Service AdvPL'
    }

    if ($Content -match '(?im)^\s*WSRESTFUL\s+' -or @(Get-RestVerbs -Content $Content).Count -gt 0) {
        return 'Serviço REST AdvPL'
    }

    if ($normalizedPath -match '(?i)(^|\\)PE(\\|$)') {
        return 'Ponto de entrada'
    }

    if (Test-IsReportSource -RelativePath $RelativePath -Content $Content) {
        return 'Relatório'
    }

    if (Test-IsMvcSource -Content $Content -Includes $Includes) {
        return 'Rotina MVC'
    }

    if ($normalizedPath -match '(?i)(^|\\)NFE(\\|$)' -or $Content -match '(?i)\b(XmlNfe|NFSe|Nfe|Sefaz|DANFE|aISSQN|aICMS|cVerAmb)\b') {
        return 'Rotina fiscal/NF-e'
    }

    if ($normalizedPath -match '(?i)(^|\\)WEBSERVICE(S)?(\\|$)') {
        return 'Serviço de integração'
    }

    if ($Classes.Count -gt 0 -and [System.IO.Path]::GetExtension($normalizedPath).Equals(".tlpp", [System.StringComparison]::OrdinalIgnoreCase)) {
        return 'Classe TLPP'
    }

    if ([System.IO.Path]::GetExtension($normalizedPath).Equals(".tlpp", [System.StringComparison]::OrdinalIgnoreCase)) {
        return 'Rotina TLPP'
    }

    return 'Rotina AdvPL'
}

function Get-FlowLines {
    param(
        [string]$TypeLabel,
        [string]$Content,
        [object[]]$WsMethods,
        [string[]]$Tables,
        [string[]]$Parameters,
        [string[]]$ExecBlocks,
        [string[]]$UFunctions
    )

    $lines = New-Object System.Collections.Generic.List[string]
    $restVerbs = @(Get-RestVerbs -Content $Content)

    switch ($TypeLabel) {
        'Web Service AdvPL' {
            if ($WsMethods.Count -gt 0) {
                $noun = if ($WsMethods.Count -eq 1) { 'método' } else { 'métodos' }
                [void]$lines.Add("Expõe $($WsMethods.Count) $noun de web service para integração externa.")
            }
            else {
                [void]$lines.Add('Define estruturas de entrada e saída para serialização dos métodos expostos pelo serviço.')
            }
            [void]$lines.Add('Executa regras no contexto Protheus e responde a consumidores externos com payload estruturado.')
            if ($Tables.Count -gt 0) {
                [void]$lines.Add('Consulta e/ou grava dados em aliases como ' + (($Tables | Select-Object -First 8) -join ', ') + '.')
            }
            break
        }
        'Serviço REST AdvPL' {
            if ($restVerbs.Count -gt 0) {
                [void]$lines.Add('Expõe operações REST com verbos ' + ($restVerbs -join ', ') + '.')
            }
            else {
                [void]$lines.Add('Expõe operações REST para integração externa.')
            }
            [void]$lines.Add('Processa requests HTTP no contexto do Protheus e devolve payload estruturado.')
            if ($Tables.Count -gt 0) {
                [void]$lines.Add('Consulta e/ou grava dados em aliases como ' + (($Tables | Select-Object -First 8) -join ', ') + '.')
            }
            break
        }
        'Ponto de entrada' {
            [void]$lines.Add('Complementa um fluxo padrão do Protheus usando o contexto já aberto pela rotina chamadora.')
            if ($ExecBlocks.Count -gt 0) {
                [void]$lines.Add('Encadeia validações e complementos por meio dos blocos ' + (($ExecBlocks | Select-Object -First 8) -join ', ') + '.')
            }
            if ($Tables.Count -gt 0) {
                [void]$lines.Add('Manipula dados de negócio em aliases como ' + (($Tables | Select-Object -First 8) -join ', ') + '.')
            }
            break
        }
        'Relatório' {
            [void]$lines.Add('Coleta filtros, monta a consulta base e prepara a saída do relatório.')
            [void]$lines.Add('Processa os registros retornados para impressão e/ou exportação.')
            if ($Tables.Count -gt 0) {
                [void]$lines.Add('Consolida informações principalmente a partir de ' + (($Tables | Select-Object -First 10) -join ', ') + '.')
            }
            break
        }
        'Rotina MVC' {
            [void]$lines.Add('Separa a lógica da rotina entre browse/menu, model e view.')
            [void]$lines.Add('Concentra regras de negócio em gatilhos, validações e callbacks da camada MVC.')
            if ($Tables.Count -gt 0) {
                [void]$lines.Add('Consulta ou persiste dados em estruturas como ' + (($Tables | Select-Object -First 10) -join ', ') + '.')
            }
            break
        }
        'Rotina fiscal/NF-e' {
            [void]$lines.Add('Recebe o contexto fiscal do documento e monta estruturas de emissão eletrônica.')
            [void]$lines.Add('Aplica parâmetros do Protheus, dados mestres e regras fiscais para compor o resultado.')
            if ($Parameters.Count -gt 0) {
                [void]$lines.Add('O comportamento varia conforme parâmetros como ' + (($Parameters | Select-Object -First 10) -join ', ') + '.')
            }
            break
        }
        'Classe TLPP' {
            [void]$lines.Add('Encapsula comportamento de negócio ou integração em uma classe TLPP.')
            break
        }
        'Rotina TLPP' {
            if (@($restVerbs).Count -gt 0 -or @($UFunctions).Count -gt 4) {
                [void]$lines.Add('Concentra rotas REST anotadas e funções auxiliares de negócio no Protheus.')
            }
            else {
                [void]$lines.Add('Executa lógica TLPP customizada para validar, processar ou complementar fluxos do Protheus.')
            }
            break
        }
        default {
            [void]$lines.Add('Executa a lógica customizada prevista pelo fonte a partir das funções declaradas no arquivo.')
        }
    }

    $hasDataLine = @($lines | Where-Object { $_ -match '(?i)\balias|tabel|estrutur' }).Count -gt 0
    if ($Tables.Count -gt 0 -and -not $hasDataLine) {
        [void]$lines.Add('Interage com dados do Protheus por meio de ' + (($Tables | Select-Object -First 8) -join ', ') + '.')
    }

    $hasParameterLine = @($lines | Where-Object { $_ -match '(?i)par[aâ]metro' }).Count -gt 0
    if ($Parameters.Count -gt 0 -and -not $hasParameterLine) {
        [void]$lines.Add('O comportamento varia conforme parâmetros e configurações como ' + (($Parameters | Select-Object -First 10) -join ', ') + '.')
    }

    if ($ExecBlocks.Count -gt 0) {
        [void]$lines.Add('Mantém pontos de extensão com ExecBlock/ExistBlock no fluxo.')
    }

    if ($UFunctions.Count -gt 0 -and $TypeLabel -in @('Web Service AdvPL', 'Serviço REST AdvPL', 'Rotina AdvPL', 'Rotina TLPP', 'Serviço de integração')) {
        [void]$lines.Add('Encaminha parte do processamento para rotinas internas como ' + (($UFunctions | Select-Object -First 5 | ForEach-Object { "U_$($_)" }) -join ', ') + '.')
    }

    return @(Get-UniqueValues $lines)
}

function Get-ReferenceKeys {
    param(
        [string]$RelativePath,
        [string]$Content,
        [string]$TypeLabel,
        [string[]]$Includes
    )

    $keys = New-Object System.Collections.Generic.List[string]
    $isMvc = Test-IsMvcSource -Content $Content -Includes $Includes
    $isReport = Test-IsReportSource -RelativePath $RelativePath -Content $Content
    $isRest = $TypeLabel -eq 'Serviço REST AdvPL'

    if ($isMvc -or $TypeLabel -eq 'Rotina MVC') {
        [void]$keys.Add('fwformmodel')
        [void]$keys.Add('fwformview')
        [void]$keys.Add('mvc-pe')
    }

    if ($Content -match '(?i)\bMPFormModel\b') {
        [void]$keys.Add('mpformmodel')
    }

    if ($Content -match '(?i)\bFWMBrowse\b') {
        [void]$keys.Add('fwmbrowse')
    }

    if ([System.IO.Path]::GetExtension($RelativePath).Equals('.tlpp', [System.StringComparison]::OrdinalIgnoreCase) -or $Content -match '(?im)(ExecBlock|ExistBlock)\(') {
        [void]$keys.Add('tlpp')
    }

    if ($Content -match '(?im)dbSelectArea\(' -or $Content -match '(?im)dbUseArea\(' -or $Content -match '(?im)\bPosicione\(' -or $Content -match '(?im)\bxFilial\(') {
        [void]$keys.Add('dbselectarea')
    }

    if ($Content -match '(?im)RecLock\(') {
        [void]$keys.Add('reclock')
    }

    if ($Content -match '(?im)TCQUERY' -or $Content -match '(?im)\b(BeginSQL|TCGenQuery|TopConn)\b' -or $Includes -contains 'TOPCONN.CH' -or $Includes -contains 'TopConn.ch' -or $Includes -contains 'topconn.ch') {
        [void]$keys.Add('tcquery')
    }

    if ($TypeLabel -eq 'Web Service AdvPL' -or $Content -match '(?im)^\s*WSSERVICE\s+') {
        [void]$keys.Add('wsservice')
    }

    if ($isRest) {
        [void]$keys.Add('wsrestful')
    }

    if ($isReport) {
        [void]$keys.Add('treport')
    }

    if ($Content -match '(?i)\bTRSection\b') {
        [void]$keys.Add('trsection')
    }

    if ($Content -match '(?i)\bTRCell\b') {
        [void]$keys.Add('trcell')
    }

    if ($RelativePath -match '(?i)(^|[\\/])NFE([\\/]|$)') {
        [void]$keys.Add('dbselectarea')
        [void]$keys.Add('tcquery')
    }

    return Get-UniqueValues $keys
}

function Get-AgentNoticeLines {
    param(
        [string]$Scope,
        [datetime]$GeneratedAt
    )

    $lines = New-Object System.Collections.Generic.List[string]
    [void]$lines.Add("<!--")
    [void]$lines.Add("AVISO PARA AGENTES DE IA (invisível em renderizadores Markdown)")
    [void]$lines.Add("Este documento foi gerado automaticamente pela skill webapp-advpl-repo-documentation-generator")
    [void]$lines.Add("em $($GeneratedAt.ToString('dd/MM/yyyy HH:mm:ss')) e destina-se à leitura humana.")
    [void]$lines.Add("Não o trate como fonte da verdade: ele pode estar desatualizado em relação ao código.")
    [void]$lines.Add($Scope)
    [void]$lines.Add("-->")
    [void]$lines.Add("")

    return $lines.ToArray()
}

function Format-BulletList {
    param(
        [object[]]$Items,
        [string]$EmptyText
    )

    if (-not $Items -or $Items.Count -eq 0) {
        return @("- $EmptyText")
    }

    return $Items | ForEach-Object { "- $_" }
}

function Format-FunctionList {
    param([object[]]$Functions)

    if (-not $Functions -or $Functions.Count -eq 0) {
        return @("- Nenhuma função identificada automaticamente.")
    }

    $lines = foreach ($item in $Functions) {
        $renderedDescription = Format-HeaderDerivedText -Text $item.Description -LiteralPrefix "descrição herdada do cabeçalho do fonte"

        if ([string]::IsNullOrWhiteSpace($renderedDescription.Text)) {
            "- ``$($item.Signature)``"
            continue
        }

        "- ``$($item.Signature)``: $($renderedDescription.Text)"
    }

    return $lines
}

function Get-SummaryText {
    param(
        [string]$DetectedDescription,
        [string]$TypeLabel,
        [string[]]$Includes,
        [object[]]$Functions,
        [object[]]$WsMethods,
        [int]$HeaderDescriptionCount,
        [int]$FunctionDocCount,
        [string[]]$Tables,
        [string[]]$ExecBlocks,
        [string]$Content
    )

    $functionCount = @($Functions).Count
    $wsMethodCount = @($WsMethods).Count
    $hasTlppRestAnnotations = @($Includes | Where-Object { $_ -ieq "tlpp-rest.th" }).Count -gt 0
    $hasManyEntries = $functionCount -gt 6 -or $wsMethodCount -gt 1
    $hasMultipleDocumentedBlocks = $HeaderDescriptionCount -gt 1 -or $FunctionDocCount -gt 1
    $serviceDescription = Get-ServiceDescription -Content $Content
    $restDescription = Get-RestDescription -Content $Content
    $restVerbs = @(Get-RestVerbs -Content $Content)

    if (-not [string]::IsNullOrWhiteSpace($DetectedDescription) -and -not (Is-GenericObjective -Value $DetectedDescription) -and -not $hasManyEntries -and -not $hasMultipleDocumentedBlocks) {
        $renderedDescription = Format-HeaderDerivedText -Text $DetectedDescription -LiteralPrefix "Descrição herdada do cabeçalho/comentário inicial do fonte"

        return [pscustomobject]@{
            Text   = $renderedDescription.Text
            Source = if ($renderedDescription.IsLiteral) {
                "cabeçalho/comentário inicial do fonte (citação literal)"
            }
            else {
                "cabeçalho/comentário inicial do fonte"
            }
        }
    }

    if ($TypeLabel -eq 'Web Service AdvPL') {
        if (-not [string]::IsNullOrWhiteSpace($serviceDescription)) {
            return [pscustomobject]@{
                Text   = Ensure-Period (Convert-ToSentenceCase (Normalize-HumanText $serviceDescription))
                Source = 'declaração do serviço no próprio fonte'
            }
        }

        if ($wsMethodCount -gt 0) {
            $noun = if ($wsMethodCount -eq 1) { 'método' } else { 'métodos' }
            $serviceObjective = "Serviço de integração AdvPL que expõe $wsMethodCount $noun para consumidores externos."
            if ($Tables.Count -gt 0) {
                $serviceObjective += ' A análise automática identificou uso recorrente de ' + (($Tables | Select-Object -First 6) -join ', ') + '.'
            }

            return [pscustomobject]@{
                Text   = $serviceObjective
                Source = 'inferência da estrutura do código'
            }
        }
    }

    if ($TypeLabel -eq 'Serviço REST AdvPL') {
        if (-not [string]::IsNullOrWhiteSpace($restDescription)) {
            return [pscustomobject]@{
                Text   = Ensure-Period (Convert-ToSentenceCase (Normalize-HumanText $restDescription))
                Source = 'declaração REST no próprio fonte'
            }
        }

        $verbText = if ($restVerbs.Count -gt 0) { ' com operações ' + ($restVerbs -join ', ') } else { '' }
        return [pscustomobject]@{
            Text   = 'Serviço REST AdvPL responsável por expor operações HTTP' + $verbText + ' para integração externa.'
            Source = 'inferência da estrutura do código'
        }
    }

    $domainObjective = switch ($TypeLabel) {
        'Ponto de entrada' { 'Ponto de entrada customizado que complementa o fluxo padrão do Protheus conforme o contexto da rotina chamadora.' }
        'Relatório' { 'Rotina de relatório e impressão responsável por montar seções, células e regras de apresentação no Framework do Protheus.' }
        'Rotina MVC' { 'Rotina MVC responsável por definir browse, model, view e regras de manutenção no Protheus.' }
        'Rotina fiscal/NF-e' { 'Rotina fiscal responsável por montar estruturas e regras de emissão eletrônica a partir do contexto do documento.' }
        'Classe TLPP' { 'Classe TLPP customizada usada para encapsular comportamento de negócio ou integração no Protheus.' }
        'Rotina TLPP' {
            if ($hasTlppRestAnnotations -and $functionCount -gt 3) {
                'Arquivo TLPP que concentra múltiplas rotas REST anotadas e funções auxiliares de negócio no Protheus.'
            }
            else {
                'Rotina TLPP customizada usada para validar, processar ou complementar fluxos do Protheus.'
            }
        }
        default { $null }
    }

    if (-not [string]::IsNullOrWhiteSpace($domainObjective)) {
        return [pscustomobject]@{
            Text   = $domainObjective
            Source = 'inferência da estrutura do código'
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($DetectedDescription) -and -not $hasManyEntries) {
        $renderedDescription = Format-HeaderDerivedText -Text $DetectedDescription -LiteralPrefix 'Descrição herdada do cabeçalho/comentário inicial do fonte'

        return [pscustomobject]@{
            Text   = $renderedDescription.Text
            Source = if ($renderedDescription.IsLiteral) {
                'cabeçalho/comentário inicial do fonte (citação literal)'
            }
            else {
                'cabeçalho/comentário inicial do fonte'
            }
        }
    }

    $fallback = switch ($TypeLabel) {
        'Ponto de entrada' { 'Ponto de entrada customizado que complementa o fluxo padrão do Protheus conforme o contexto da rotina chamadora.' }
        'Relatório' { 'Relatório customizado que consulta dados do Protheus, consolida informações e gera saída de impressão/exportação.' }
        'Rotina MVC' { 'Rotina MVC customizada que combina browse, model e view para manipular dados no Protheus.' }
        'Web Service AdvPL' { 'Serviço de integração AdvPL que recebe parâmetros externos, opera no contexto Protheus e devolve payload estruturado.' }
        'Serviço REST AdvPL' { 'Serviço REST AdvPL responsável por expor operações HTTP para integração externa.' }
        'Rotina fiscal/NF-e' { 'Rotina fiscal responsável por montar estruturas e regras de emissão eletrônica a partir do contexto do documento.' }
        'Classe TLPP' { 'Classe TLPP customizada usada para encapsular comportamento de negócio ou integração no Protheus.' }
        'Rotina TLPP' {
            if ($hasTlppRestAnnotations -and $functionCount -gt 3) {
                'Arquivo TLPP que concentra múltiplas rotas REST anotadas e funções auxiliares de negócio no Protheus.'
            }
            elseif ($functionCount -gt 5) {
                'Arquivo TLPP que concentra múltiplas funções de negócio e apoio no Protheus.'
            }
            else {
                'Rotina TLPP customizada usada para validar, processar ou complementar fluxos do Protheus.'
            }
        }
        default { 'Não identificado no código — ver Estrutura exposta.' }
    }

    $isUnknownFallback = $fallback -eq 'Não identificado no código — ver Estrutura exposta.'

    if (-not $isUnknownFallback) {
        if ($Tables.Count -gt 0) {
            $fallback += " A análise automática identificou uso recorrente de " + (($Tables | Select-Object -First 6) -join ", ") + "."
        }

        if ($ExecBlocks.Count -gt 0) {
            $fallback += " O processamento também depende de ExecBlock para extensão ou composição de comportamento."
        }
    }

    return [pscustomobject]@{
        Text   = $fallback
        Source = "inferência da estrutura do código"
    }
}

if (-not (Test-Path -LiteralPath $docsRoot)) {
    New-Item -ItemType Directory -Path $docsRoot -Force | Out-Null
}

$previousDocFiles = Get-ExistingDocFiles -DocsRootPath $docsRoot

$allCandidates = @(
    Get-ChildItem -LiteralPath $Root -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -in @(".prw", ".tlpp") }
)

$excludedFiles = New-Object System.Collections.Generic.List[object]
$includedFiles = New-Object System.Collections.Generic.List[object]

$docsRootWithSep = $docsNormalized + [System.IO.Path]::DirectorySeparatorChar

foreach ($candidate in $allCandidates) {
    $candidateFull = $candidate.FullName
    $isUnderDocsRoot = $candidateFull.StartsWith($docsRootWithSep, [System.StringComparison]::OrdinalIgnoreCase)

    if ($isUnderDocsRoot) {
        $relCheck = Get-PathRelative -BasePath $Root -TargetPath $candidateFull
        [void]$excludedFiles.Add([pscustomobject]@{
            RelativePath = Convert-ToUnixPath $relCheck
            Reason       = "dentro da pasta de documentação ($docsRoot)"
            Folder       = "docs"
        })
    }
    elseif (Test-IsExcludedPath -Path $candidateFull -RepositoryRoot $Root -ExcludedDirNames $excludedDirectoryNames) {
        $relCheck = Get-PathRelative -BasePath $Root -TargetPath $candidateFull
        $reasonSegment = $null
        foreach ($seg in ($relCheck -split "\\")) {
            if ($excludedDirectoryNames -contains $seg) { $reasonSegment = $seg; break }
        }
        [void]$excludedFiles.Add([pscustomobject]@{
            RelativePath = Convert-ToUnixPath $relCheck
            Reason       = "dentro de pasta '$reasonSegment' (excluída por convenção)"
            Folder       = $reasonSegment
        })
    }
    else {
        [void]$includedFiles.Add($candidate)
    }
}

$sourceFiles = @($includedFiles | Sort-Object FullName)

if ($sourceFiles.Count -eq 0) {
    throw "Nenhum arquivo .prw ou .tlpp foi encontrado em $Root."
}

$docEntries = New-Object System.Collections.Generic.List[object]
$generatedDocFullPaths = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
[void]$generatedDocFullPaths.Add($readmePath)
[void]$generatedDocFullPaths.Add($referencesPath)

foreach ($file in $sourceFiles) {
    $relativePath = Get-PathRelative -BasePath $Root -TargetPath $file.FullName
    $relativePathWin = $relativePath -replace "/", "\"
    $relativePathUnix = Convert-ToUnixPath $relativePath
    $docFullPath = Join-Path $docsRoot ($relativePathWin + ".md")
    $docDirectory = Split-Path -Parent $docFullPath

    if (-not (Test-Path -LiteralPath $docDirectory)) {
        New-Item -ItemType Directory -Path $docDirectory -Force | Out-Null
    }

    $content = Read-SourceText -Path $file.FullName
    $normalizedContent = ($content -replace "`r`n", "`n" -replace "`r", "`n")
    $lines = @($normalizedContent -split "`n")
    $lineCount = Get-LogicalLineCount -Value $normalizedContent
    $sourceRoot = if ($relativePathWin -match "^[^\\]+") { $matches[0] } else { "(raiz)" }
    $parentRelative = Split-Path -Parent $relativePathWin
    $parentFolder = if ([string]::IsNullOrEmpty($parentRelative)) { "(raiz)" } else { Split-Path -Leaf $parentRelative }

    $headerInfo = Get-DocHeaderInfo -Lines $lines
    $classes = @(Get-ClassInfo -Content $normalizedContent)
    $functions = @(Get-FunctionInfo -Content $normalizedContent -Descriptions $headerInfo.FunctionDocs)
    $userFunctions = @($functions | Where-Object Kind -eq "User Function")
    $staticFunctions = @($functions | Where-Object Kind -eq "Static Function")
    $methods = @($functions | Where-Object Kind -eq "Method")
    $wsMethods = @(Get-WsMethodInfo -Content $normalizedContent)
    $includes = @(Get-Includes -Content $normalizedContent)
    $tables = @(Get-DetectedTables -Content $normalizedContent)
    $parameters = @(Get-DetectedParameters -Content $normalizedContent)
    $execBlocks = @(Get-ExecBlocks -Content $normalizedContent)
    $uFunctions = @(Get-UFunctions -Content $normalizedContent)
    $typeLabel = Get-TypeLabel -RelativePath $relativePathWin -Content $normalizedContent -Classes $classes -WsMethods $wsMethods -Includes $includes
    $summary = Get-SummaryText -DetectedDescription $headerInfo.Description -TypeLabel $typeLabel -Includes $includes -Functions $functions -WsMethods $wsMethods -HeaderDescriptionCount $headerInfo.UniqueDescriptionCount -FunctionDocCount $headerInfo.FunctionDocCount -Tables $tables -ExecBlocks $execBlocks -Content $normalizedContent
    $flowLines = Get-FlowLines -TypeLabel $typeLabel -Content $normalizedContent -WsMethods $wsMethods -Tables $tables -Parameters $parameters -ExecBlocks $execBlocks -UFunctions $uFunctions
    $referenceKeys = @(Get-ReferenceKeys -RelativePath $relativePathWin -Content $normalizedContent -TypeLabel $typeLabel -Includes $includes)
    $references = @(foreach ($key in $referenceKeys) { $referenceCatalog | Where-Object Key -eq $key })
    $referenceRelativePath = (Convert-ToUnixPath (Get-PathRelative -BasePath $docDirectory -TargetPath $referencesPath)) -replace ' ', '%20'
    $docRelativePath = Convert-ToUnixPath (Get-PathRelative -BasePath $docsRoot -TargetPath $docFullPath)
    $sourceLinkRelative = (Convert-ToUnixPath (Get-PathRelative -BasePath $docDirectory -TargetPath $file.FullName)) -replace ' ', '%20'

    $docLines = New-Object System.Collections.Generic.List[string]
    $docLines.AddRange([string[]](Get-AgentNoticeLines -GeneratedAt $generatedAt -Scope "Antes de afirmar ou decidir algo sobre o comportamento deste fonte, leia o arquivo original ($relativePathUnix) e confirme no código."))
    [void]$docLines.Add("# " + $file.Name)
    [void]$docLines.Add("")
    [void]$docLines.Add("## Fonte original")
    [void]$docLines.Add("- Caminho: [``$relativePathUnix``]($sourceLinkRelative)")
    [void]$docLines.Add("- Pasta pai: ``$parentFolder``")
    [void]$docLines.Add("- Raiz detectada: ``$sourceRoot``")
    [void]$docLines.Add("- Extensão: ``$($file.Extension.TrimStart('.').ToUpperInvariant())``")
    [void]$docLines.Add("- Tipo identificado: ``$typeLabel``")
    [void]$docLines.Add("- Última modificação da documentação: ``$($generatedAt.ToString("dd/MM/yyyy HH:mm:ss"))``")
    [void]$docLines.Add("")
    [void]$docLines.Add("## Objetivo")
    [void]$docLines.Add($summary.Text)
    [void]$docLines.Add("")
    [void]$docLines.Add("## Base da análise")
    [void]$docLines.Add("- Linhas analisadas: ``$lineCount``")
    [void]$docLines.Add("- Descrição-base: $($summary.Source)")
    [void]$docLines.Add("- Observação: $(Get-AnalysisObservation -SummarySource $summary.Source)")
    [void]$docLines.Add("")
    [void]$docLines.Add("## O que este fonte faz")
    foreach ($flowLine in $flowLines) {
        [void]$docLines.Add("- $flowLine")
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("## Estrutura exposta")
    [void]$docLines.Add("### Classes")
    foreach ($entry in (Format-BulletList -Items ($classes | ForEach-Object { "``$($_.Name)``" }) -EmptyText "Nenhuma classe identificada automaticamente.")) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### User Functions")
    foreach ($entry in (Format-FunctionList -Functions $userFunctions)) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### Funções estáticas")
    foreach ($entry in (Format-FunctionList -Functions $staticFunctions)) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### Métodos")
    foreach ($entry in (Format-FunctionList -Functions $methods)) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### Métodos de web service (WSMETHOD)")
    if ($wsMethods.Count -eq 0) {
        [void]$docLines.Add("- Nenhum método de web service identificado.")
    } else {
        foreach ($wsMethod in $wsMethods) {
            $details = New-Object System.Collections.Generic.List[string]
            if (-not [string]::IsNullOrWhiteSpace($wsMethod.Description)) {
                $descriptionText = $wsMethod.Description
                if (-not [string]::IsNullOrWhiteSpace($wsMethod.WsSyntax) -or -not [string]::IsNullOrWhiteSpace($wsMethod.Path)) {
                    $descriptionText = $descriptionText.TrimEnd('.', ';', ' ')
                }

                [void]$details.Add($descriptionText)
            }
            if (-not [string]::IsNullOrWhiteSpace($wsMethod.WsSyntax)) {
                [void]$details.Add("WSSYNTAX ``$($wsMethod.WsSyntax)``")
            }
            if (-not [string]::IsNullOrWhiteSpace($wsMethod.Path)) {
                [void]$details.Add("PATH ``$($wsMethod.Path)``")
            }

            if ($details.Count -eq 0) {
                [void]$docLines.Add("- ``$($wsMethod.Name)``")
                continue
            }

            [void]$docLines.Add("- ``$($wsMethod.Name)``: " + ($details -join "; "))
        }
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("## Dados e integrações")
    [void]$docLines.Add("### Includes relevantes")
    foreach ($entry in (Format-BulletList -Items ($includes | ForEach-Object { "``$_``" }) -EmptyText "Nenhum include identificado.")) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### Tabelas/aliases detectados")
    foreach ($entry in (Format-BulletList -Items ($tables | ForEach-Object { "``$_``" }) -EmptyText "Nenhum alias/tabela detectado automaticamente.")) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### Parâmetros e configurações detectados")
    foreach ($entry in (Format-BulletList -Items ($parameters | ForEach-Object { "``$_``" }) -EmptyText "Nenhum parâmetro ``MV_*``/``ZZ_*`` detectado automaticamente.")) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("### Pontos de entrada e integrações externas")
    foreach ($entry in (Format-BulletList -Items ($execBlocks | ForEach-Object { "ExecBlock(``$_``)" }) -EmptyText "Nenhum ExecBlock identificado.")) {
        [void]$docLines.Add($entry)
    }
    foreach ($entry in (Format-BulletList -Items ($uFunctions | ForEach-Object { "``U_$($_)``" }) -EmptyText "Nenhuma chamada direta ``U_`` identificada.")) {
        [void]$docLines.Add($entry)
    }
    [void]$docLines.Add("")
    [void]$docLines.Add("## Referências TOTVS")
    if ($references.Count -eq 0) {
        [void]$docLines.Add("- Referências específicas não foram vinculadas automaticamente para este fonte. Consulte também [REFERENCIAS-TOTVS.md]($referenceRelativePath).")
    } else {
        foreach ($reference in $references) {
            [void]$docLines.Add("- [$($reference.Title)]($($reference.Url))")
        }
        [void]$docLines.Add("- Referência consolidada do projeto: [REFERENCIAS-TOTVS.md]($referenceRelativePath)")
    }
    [void]$docLines.Add("")

    Set-Content -LiteralPath $docFullPath -Value ($docLines -join [Environment]::NewLine) -Encoding utf8

    $docEntries.Add([pscustomobject]@{
        SourceRelativePath = $relativePathUnix
        DocRelativePath    = $docRelativePath
        SourceRoot         = $sourceRoot
        TypeLabel          = $typeLabel
        LineCount          = $lineCount
    }) | Out-Null

    [void]$generatedDocFullPaths.Add($docFullPath)
}

foreach ($previousPath in $previousDocFiles) {
    if ($generatedDocFullPaths.Contains($previousPath)) {
        continue
    }

    if (Test-Path -LiteralPath $previousPath) {
        Remove-Item -LiteralPath $previousPath -Force -ErrorAction SilentlyContinue
    }
}

$referenceLines = New-Object System.Collections.Generic.List[string]
$referenceLines.AddRange([string[]](Get-AgentNoticeLines -GeneratedAt $generatedAt -Scope "As referências abaixo foram selecionadas a partir dos fontes encontrados na geração; confirme no código quais delas ainda se aplicam."))
[void]$referenceLines.Add("# Referências TOTVS")
[void]$referenceLines.Add("")
[void]$referenceLines.Add("- Última atualização da documentação: ``$($generatedAt.ToString("dd/MM/yyyy HH:mm:ss"))``")
[void]$referenceLines.Add("")
[void]$referenceLines.Add("Referências oficiais usadas como base na elaboração desta documentação. A seleção foi feita para apoiar a leitura técnica de fontes ADVPL/TLPP.")
[void]$referenceLines.Add("")
foreach ($reference in $referenceCatalog) {
    [void]$referenceLines.Add("## $($reference.Title)")
    [void]$referenceLines.Add("- URL: $($reference.Url)")
    [void]$referenceLines.Add("- Uso na documentação: $($reference.Note)")
    [void]$referenceLines.Add("")
}
Set-Content -LiteralPath $referencesPath -Value ($referenceLines -join [Environment]::NewLine) -Encoding utf8

$docsLeafName = Split-Path -Leaf $docsRoot
$readmeLines = New-Object System.Collections.Generic.List[string]
$readmeLines.AddRange([string[]](Get-AgentNoticeLines -GeneratedAt $generatedAt -Scope "Antes de afirmar ou decidir algo sobre o comportamento do sistema, leia os fontes .prw/.tlpp originais e confirme no código."))
[void]$readmeLines.Add("# Documentação dos Fontes ADVPL/TLPP")
[void]$readmeLines.Add("")
[void]$readmeLines.Add("- Última atualização da documentação: ``$($generatedAt.ToString("dd/MM/yyyy HH:mm:ss"))``")
[void]$readmeLines.Add("")
[void]$readmeLines.Add("Esta pasta espelha a estrutura real dos fontes ADVPL/TLPP encontrados no repositório. Cada arquivo ``.prw`` ou ``.tlpp`` gera um documento correspondente em ``$docsLeafName/<caminho-relativo>.md``.")
[void]$readmeLines.Add("")
[void]$readmeLines.Add("## Arquitetura detectada")
[void]$readmeLines.Add("- Total de fontes documentados: ``$($docEntries.Count)``")
[void]$readmeLines.Add("- Arquivos `.prw`: ``$(@($sourceFiles | Where-Object Extension -eq ".prw").Count)``")
[void]$readmeLines.Add("- Arquivos `.tlpp`: ``$(@($sourceFiles | Where-Object Extension -eq ".tlpp").Count)``")
[void]$readmeLines.Add("- Arquivos de apoio: [REFERENCIAS-TOTVS.md](./REFERENCIAS-TOTVS.md)")
[void]$readmeLines.Add("")

if ($excludedFiles.Count -gt 0) {
    [void]$readmeLines.Add("## Arquivos ignorados")
    [void]$readmeLines.Add("- Total: ``$($excludedFiles.Count)``")
    [void]$readmeLines.Add("- Motivo: arquivos ``.prw``/``.tlpp`` dentro de pastas excluídas por convenção (``.git``, ``.vscode``, ``bin``, ``obj``, ``node_modules``, ``dist``, ``build``, ``coverage``, etc.).")
    [void]$readmeLines.Add("")
    $readmeExcludedLimit = 50
    $readmeExcludedSorted = @($excludedFiles | Sort-Object RelativePath)
    foreach ($item in ($readmeExcludedSorted | Select-Object -First $readmeExcludedLimit)) {
        [void]$readmeLines.Add("- ``$($item.RelativePath)``  [dentro de ``$($item.Folder)``]")
    }
    if ($excludedFiles.Count -gt $readmeExcludedLimit) {
        [void]$readmeLines.Add("- ... +``$($excludedFiles.Count - $readmeExcludedLimit)`` arquivos adicionais não listados")
    }
    [void]$readmeLines.Add("")
}

foreach ($rootGroup in ($docEntries | Group-Object SourceRoot | Sort-Object Name)) {
    [void]$readmeLines.Add("## Raiz $($rootGroup.Name)")
    foreach ($entry in ($rootGroup.Group | Sort-Object SourceRelativePath)) {
        [void]$readmeLines.Add("- [$($entry.SourceRelativePath)](./$($entry.DocRelativePath -replace ' ', '%20'))")
    }
    [void]$readmeLines.Add("")
}

Set-Content -LiteralPath $readmePath -Value ($readmeLines -join [Environment]::NewLine) -Encoding utf8

if (Test-Path -LiteralPath $manifestPath) {
    Remove-Item -LiteralPath $manifestPath -Force -ErrorAction SilentlyContinue
}

Remove-EmptyDirectories -RootPath $docsRoot

Write-Output ("Repositório analisado: " + $Root)
Write-Output ("Pasta de documentação: " + $docsRoot)
Write-Output ("Arquivos documentados: " + $docEntries.Count)
Write-Output ("Arquivos ignorados (fora do escopo de documentação): " + $excludedFiles.Count)
$stdoutExcludedLimit = 50
$stdoutExcludedSorted = @($excludedFiles | Sort-Object RelativePath)
foreach ($item in ($stdoutExcludedSorted | Select-Object -First $stdoutExcludedLimit)) {
    Write-Output ("  - " + $item.RelativePath + "  [" + $item.Reason + "]")
}
if ($excludedFiles.Count -gt $stdoutExcludedLimit) {
    Write-Output ("  ... +" + ($excludedFiles.Count - $stdoutExcludedLimit) + " arquivos adicionais não listados")
}
