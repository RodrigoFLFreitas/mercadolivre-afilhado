[CmdletBinding()]
param(
    [string]$FixtureRoot,
    [switch]$KeepArtifacts
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($FixtureRoot)) {
    $FixtureRoot = Join-Path $PSScriptRoot 'fixtures\sample-repo'
}

function Assert-True {
    param(
        [bool]$Condition,
        [string]$Message
    )

    if (-not $Condition) {
        throw $Message
    }
}

function Assert-FileExists {
    param(
        [string]$Path,
        [string]$Message
    )

    Assert-True -Condition (Test-Path -LiteralPath $Path -PathType Leaf) -Message $Message
}

function Assert-PathNotExists {
    param(
        [string]$Path,
        [string]$Message
    )

    Assert-True -Condition (-not (Test-Path -LiteralPath $Path)) -Message $Message
}

function Assert-Contains {
    param(
        [string]$Path,
        [string]$ExpectedText,
        [string]$Message
    )

    $content = Get-Content -LiteralPath $Path -Raw -Encoding utf8
    Assert-True -Condition $content.Contains($ExpectedText) -Message $Message
}

function Assert-Matches {
    param(
        [string]$Path,
        [string]$Pattern,
        [string]$Message
    )

    $content = Get-Content -LiteralPath $Path -Raw -Encoding utf8
    Assert-True -Condition ([regex]::IsMatch($content, $Pattern)) -Message $Message
}

function Assert-NotContains {
    param(
        [string]$Path,
        [string]$UnexpectedText,
        [string]$Message
    )

    $content = Get-Content -LiteralPath $Path -Raw -Encoding utf8
    Assert-True -Condition (-not $content.Contains($UnexpectedText)) -Message $Message
}

$skillRoot = Split-Path -Parent $PSScriptRoot
$generatorPath = Join-Path $skillRoot 'scripts\generate-advpl-repo-docs.ps1'
$fixtureRoot = [System.IO.Path]::GetFullPath($FixtureRoot)

Assert-FileExists -Path $generatorPath -Message 'Gerador oficial não encontrado.'
Assert-True -Condition (Test-Path -LiteralPath $fixtureRoot -PathType Container) -Message 'Fixture de teste não encontrado.'

$tempRoot = Join-Path $env:TEMP ('advpl-doc-tests-' + [Guid]::NewGuid().ToString('N'))
$repoRoot = Join-Path $tempRoot 'repo'
$docsRoot = Join-Path $tempRoot 'docs'

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
Copy-Item -LiteralPath $fixtureRoot -Destination $repoRoot -Recurse

try {
    & $generatorPath -Root $repoRoot -DocsPath $docsRoot | Out-Null

    $readmePath = Join-Path $docsRoot 'README.md'
    $referencesPath = Join-Path $docsRoot 'REFERENCIAS-TOTVS.md'
    $wsDocPath = Join-Path $docsRoot 'services\wscliente.prw.md'
    $mvcDocPath = Join-Path $docsRoot 'mvc\cadastro.prw.md'
    $restDocPath = Join-Path $docsRoot 'api\pedido.tlpp.md'

    Assert-FileExists -Path $readmePath -Message 'README.md não foi gerado.'
    Assert-FileExists -Path $referencesPath -Message 'REFERENCIAS-TOTVS.md não foi gerado.'
    Assert-FileExists -Path $wsDocPath -Message 'Documento do web service não foi gerado.'
    Assert-FileExists -Path $mvcDocPath -Message 'Documento MVC não foi gerado.'
    Assert-FileExists -Path $restDocPath -Message 'Documento REST não foi gerado.'

    $agentNoticePattern = '(?s)\A\uFEFF?<!--\r?\nAVISO PARA AGENTES DE IA \(invis\u00EDvel em renderizadores Markdown\)\r?\n.*?N\u00E3o o trate como fonte da verdade.*?-->\r?\n\r?\n# '
    Assert-Matches -Path $readmePath -Pattern $agentNoticePattern -Message 'README.md nao comeca pelo aviso para agentes de IA.'
    Assert-Matches -Path $referencesPath -Pattern $agentNoticePattern -Message 'REFERENCIAS-TOTVS.md nao comeca pelo aviso para agentes de IA.'
    Assert-Matches -Path $wsDocPath -Pattern $agentNoticePattern -Message 'Documento do web service nao comeca pelo aviso para agentes de IA.'
    Assert-Matches -Path $mvcDocPath -Pattern $agentNoticePattern -Message 'Documento MVC nao comeca pelo aviso para agentes de IA.'
    Assert-Matches -Path $restDocPath -Pattern $agentNoticePattern -Message 'Documento REST nao comeca pelo aviso para agentes de IA.'
    Assert-Contains -Path $wsDocPath -ExpectedText 'leia o arquivo original (services/wscliente.prw)' -Message 'Aviso para agentes de IA nao apontou o caminho relativo do fonte.'
    Assert-Contains -Path $referencesPath -ExpectedText 'quais delas ainda se aplicam.' -Message 'Aviso para agentes de IA do REFERENCIAS-TOTVS.md nao trouxe o texto especifico.'

    Assert-Contains -Path $readmePath -ExpectedText '- Total de fontes documentados: `3`' -Message 'README.md nao registrou a quantidade correta de fontes documentados.'
    Assert-Contains -Path $readmePath -ExpectedText '- Total: `1`' -Message 'README.md nao registrou a quantidade correta de arquivos ignorados.'
    Assert-Contains -Path $readmePath -ExpectedText 'node_modules/legado.prw' -Message 'README.md nao listou o arquivo ignorado esperado.'
    Assert-Contains -Path $readmePath -ExpectedText '- Arquivos de apoio: [REFERENCIAS-TOTVS.md](./REFERENCIAS-TOTVS.md)' -Message 'README.md nao vinculou o arquivo consolidado de referencias.'

    Assert-Contains -Path $referencesPath -ExpectedText '## WSSERVICE' -Message 'REFERENCIAS-TOTVS.md nao listou a referencia WSSERVICE.'
    Assert-Contains -Path $referencesPath -ExpectedText '## FWFormModel' -Message 'REFERENCIAS-TOTVS.md nao listou a referencia FWFormModel.'
    Assert-NotContains -Path $referencesPath -UnexpectedText '## Linguagem e fundamentos' -Message 'REFERENCIAS-TOTVS.md do modo padrao nao deveria estar agrupado por categoria funcional.'

    Assert-Matches -Path $wsDocPath -Pattern 'Servi\u00E7o de consulta de clientes\.' -Message 'Objetivo do web service nao foi inferido corretamente.'
    Assert-Contains -Path $wsDocPath -ExpectedText '`GET LIST`: lista clientes; WSSYNTAX `/clientes`; PATH `/clientes`' -Message 'Bloco WSMETHODs do web service nao foi gerado corretamente.'
    Assert-Contains -Path $wsDocPath -ExpectedText '[WSSERVICE](https://tdn.totvs.com/display/tec/WSSERVICE)' -Message 'Referencia WSSERVICE nao foi vinculada.'
    Assert-Contains -Path $wsDocPath -ExpectedText '## Estrutura exposta' -Message 'Documento do web service nao trouxe a secao Estrutura exposta.'
    Assert-Contains -Path $wsDocPath -ExpectedText '### User Functions' -Message 'Documento do web service nao trouxe a secao User Functions.'
    Assert-Matches -Path $wsDocPath -Pattern '### Fun\u00E7\u00F5es est\u00E1ticas' -Message 'Documento do web service nao trouxe a secao de funcoes estaticas.'
    Assert-Matches -Path $wsDocPath -Pattern '### M\u00E9todos de web service \(WSMETHOD\)' -Message 'Documento do web service nao trouxe a secao WSMETHOD esperada.'
    Assert-Contains -Path $wsDocPath -ExpectedText '### Includes relevantes' -Message 'Documento do web service nao trouxe a secao de includes.'

    Assert-Matches -Path $mvcDocPath -Pattern 'Rotina MVC respons\u00E1vel por definir browse, model, view e regras de manuten\u00E7\u00E3o no Protheus\.' -Message 'Objetivo MVC nao foi inferido corretamente.'
    Assert-Contains -Path $mvcDocPath -ExpectedText '`SB1`' -Message 'Tabela SB1 nao foi detectada no fonte MVC.'
    Assert-Contains -Path $mvcDocPath -ExpectedText '[FWFormModel](https://tdn.totvs.com/display/framework/FWFormModel)' -Message 'Referencia FWFormModel nao foi vinculada.'
    Assert-Contains -Path $mvcDocPath -ExpectedText '### Classes' -Message 'Documento MVC nao trouxe a secao de classes.'
    Assert-Matches -Path $mvcDocPath -Pattern '### M\u00E9todos' -Message 'Documento MVC nao trouxe a secao de metodos.'
    Assert-Contains -Path $mvcDocPath -ExpectedText '### Includes relevantes' -Message 'Documento MVC nao trouxe a secao de includes.'

    Assert-Matches -Path $restDocPath -Pattern 'Servi\u00E7o REST de pedidos\.' -Message 'Objetivo REST nao foi inferido corretamente.'
    Assert-Contains -Path $restDocPath -ExpectedText '`MV_PEDIDO`' -Message 'Parametro MV_PEDIDO nao foi detectado.'
    Assert-Contains -Path $restDocPath -ExpectedText '`U_ProcessaPedido`' -Message 'Chamada U_ProcessaPedido nao foi detectada.'
    Assert-Matches -Path $restDocPath -Pattern '## Dados e integra\u00E7\u00F5es' -Message 'Documento REST nao trouxe a secao Dados e integracoes.'
    Assert-Matches -Path $restDocPath -Pattern '### Pontos de entrada e integra\u00E7\u00F5es externas' -Message 'Documento REST nao trouxe a secao de integracoes externas.'

    $manifestPath = Join-Path $docsRoot '.advpl-doc-manifest.json'
    Assert-PathNotExists -Path $manifestPath -Message 'O gerador deixou .advpl-doc-manifest.json apos a primeira execucao.'

    $orphanFolder = Join-Path $docsRoot 'obsolete'
    $orphanDocPath = Join-Path $orphanFolder 'antigo.md'
    $keepFolder = Join-Path $docsRoot 'assets'
    $keepAssetPath = Join-Path $keepFolder 'keep.txt'

    New-Item -ItemType Directory -Path $orphanFolder -Force | Out-Null
    New-Item -ItemType Directory -Path $keepFolder -Force | Out-Null
    Set-Content -LiteralPath $orphanDocPath -Value '# arquivo antigo' -Encoding utf8
    Set-Content -LiteralPath $keepAssetPath -Value 'preservar' -Encoding utf8
    Set-Content -LiteralPath $manifestPath -Value '{}' -Encoding utf8

    & $generatorPath -Root $repoRoot -DocsPath $docsRoot | Out-Null

    Assert-PathNotExists -Path $orphanDocPath -Message 'O gerador nao removeu o Markdown orfao da documentacao.'
    Assert-PathNotExists -Path $manifestPath -Message 'O gerador nao removeu o manifesto legado apos a regeneracao.'
    Assert-FileExists -Path $keepAssetPath -Message 'O gerador removeu um arquivo nao Markdown que deveria ser preservado.'
    Assert-PathNotExists -Path $orphanFolder -Message 'O gerador nao removeu a subpasta vazia resultante da limpeza.'

    Write-Host 'OK: gerador padrão validado com sucesso, incluindo limpeza de órfãos e preservação de arquivos não Markdown.'
}
finally {
    if (-not $KeepArtifacts -and (Test-Path -LiteralPath $tempRoot)) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}