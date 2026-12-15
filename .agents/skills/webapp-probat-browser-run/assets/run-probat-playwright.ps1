# run-probat-playwright.ps1 — modo SCRIPTADO do playbook S0-S6 da skill webapp-probat-browser-run.
# Mesma playwright-cli do modo assistido; espera event-driven via run-code (page.waitFor).
#
# Estados (mesmos da skill):
#   S0 abrir sessao   S3 paramDlg: checkpoint + Confirmar/Cancelar
#   S1/S2 startup     S4 aguardar o run (waitFor no overlay)
#                     S5 capturar XML (canal disco preferido)  S6 fechar
#
# Uso:
#   ./run-probat-playwright.ps1 -ProfilePath <dir>/run.profile.json
#   ./run-probat-playwright.ps1 -StartProg U_runTestCompras -CancelAtParamDlg   # so mede a perna S3
param(
  [string]$ProfilePath = "run.profile.json",
  [string]$StartProg,
  [string]$Suite,
  [switch]$CancelAtParamDlg,
  [string]$Session = "probat"
)
$ErrorActionPreference = 'Stop'

$cfg = Get-Content $ProfilePath -Raw | ConvertFrom-Json
if (-not $StartProg) { $StartProg = $cfg.startProg }
$WorkDir = Split-Path (Resolve-Path $ProfilePath) -Parent
$shots = Join-Path $WorkDir 'shots'; $results = Join-Path $WorkDir 'results'
foreach ($d in @($shots, $results)) { if (-not (Test-Path $d)) { New-Item -ItemType Directory $d | Out-Null } }
$jsDir = Join-Path ([IO.Path]::GetTempPath()) "probat-pw-js"
if (-not (Test-Path $jsDir)) { New-Item -ItemType Directory $jsDir | Out-Null }

$startupMs  = [int]$cfg.timeouts.startupSec  * 1000
$paramboxMs = [int]$cfg.timeouts.paramboxSec * 1000
$runMs      = [int]$cfg.timeouts.runSec      * 1000
# 'Muitos usu' = licenca do AppServer esgotada no RpcSetEnv. Sem ele, um run
# que morre por falta de conexao vira TIMEOUT mudo e parece travamento da
# rotina testada - custou um diagnostico errado de 25 minutos em 08/09/2026.
$errRegex   = 'InterFunctionCall|ERR0032|Muitos usu|does not exist|cannot find function|nao existe'

$times = [ordered]@{}
$total = [Diagnostics.Stopwatch]::StartNew()
function Stage([string]$name, [scriptblock]$body) {
  $t = [Diagnostics.Stopwatch]::StartNew()
  $r = & $body
  $times[$name] = [math]::Round($t.Elapsed.TotalSeconds, 1)
  Write-Host ("[{0,-22}] {1,6}s  {2}" -f $name, $times[$name], ($r | Select-Object -Last 1))
  return $r
}
function Invoke-PlaywrightCli {
  param(
    [switch]$Raw,
    [object[]]$Arguments
  )

  # playwright-cli grava snapshots automaticos em .playwright-cli relativo ao cwd.
  # O WorkDir concentra todo o estado efemero do run e evita poluir a raiz do repo.
  Push-Location $WorkDir
  try {
    if ($Raw) {
      & playwright-cli "-s=$Session" --raw @Arguments 2>&1
    } else {
      & playwright-cli "-s=$Session" @Arguments 2>&1
    }
  } finally {
    Pop-Location
  }
}
function PWRaw { Invoke-PlaywrightCli -Raw -Arguments $args }
function PW    { Invoke-PlaywrightCli -Arguments $args }
function RunJs([string]$name, [string]$js) {
  $f = Join-Path $jsDir "$name.js"; Set-Content -Path $f -Value $js -Encoding UTF8
  PWRaw run-code --filename=$f
}
function DecodeRaw($out) {
  # --raw devolve strings JSON-encoded numa linha (\n, \") — decodificar quando for o caso
  $s = ($out | Where-Object { $_ }) -join "`n"
  if ($s.StartsWith('"')) { try { return ($s | ConvertFrom-Json) } catch { return $s } }
  return $s
}
# No aria snapshot do u_paramDlg cada campo e a linha "- text: <rotulo>" seguida
# do proprio controle; no combobox o valor vem no textbox que ecoa a opcao.
# Parear por posicao, e nao por proximidade de texto, impede que um campo vazio
# empreste o valor do seguinte ou que Empresa e Filial trocadas passem.
# Todo rotulo entra no mapa, mesmo sem campo ($null): assim um rotulo presente
# sem controle reprova, em vez de ceder a vez ao proximo rotulo da preferencia.
# Rotulo repetido (o snapshot e do body inteiro) e ambiguo e tambem reprova.
function Get-ParamDlgFields([string]$AriaText) {
  $fields = [System.Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
  $label = $null
  foreach ($line in $AriaText -split '\r?\n') {
    if ($line -match '^- text: "?(.*?)"?\s*$') {
      $label = $Matches[1]
      $repetido = $fields.ContainsKey($label)
      $fields[$label] = $null
      if ($repetido) { $label = $null }
      continue
    }
    if ($label -and $line -match '^- textbox(?::\s*"?(.*?)"?)?\s*$') {
      $fields[$label] = "$($Matches[1])".Trim()
      $label = $null
    }
  }
  return $fields
}
# O rotulo da filial muda por runner: 'Filial Trab' no U_runTestCompras, que tem
# outro campo 'Filial' (parametro da suite), e 'Filial' nos demais. Vence o
# primeiro rotulo de $Labels presente no dialogo, com ou sem campo; o rotulo
# casa inteiro, com caixa.
function Test-ParamDlgField([string]$AriaText, [string[]]$Labels, [string]$Want) {
  $fields = Get-ParamDlgFields $AriaText
  foreach ($label in $Labels) {
    if ($fields.ContainsKey($label)) { return $null -ne $fields[$label] -and $fields[$label] -ceq $Want }
  }
  return $false
}
function Bail([string]$why) {
  Write-Host "ANOMALIA: $why — screenshot em $shots" -ForegroundColor Red
  PW screenshot --filename=(Join-Path $shots 'anomalia.png') | Out-Null
  PW close | Out-Null
  exit 1
}

$runStart = Get-Date

# ---- S0: abrir sessao + navegar (headless e o default; --headed se o perfil pedir)
Stage 'S0 open+goto' {
  $extra = @(); if ($cfg.headless -eq $false) { $extra += '--headed' }
  $out = PW open $cfg.webappUrl @extra
  if (($out -join ' ') -cmatch '### Error') { Bail "open falhou: $out" }
  'ok'
} | Out-Null

# ---- S1/S2: startup (HTML real) — preencher programa + Ok
Stage 'S1/S2 startup' {
  $js = @'
async page => {
  const tb = page.getByRole('group', { name: 'Programa Inicial' }).getByRole('textbox');
  await tb.waitFor({ state: 'visible', timeout: __STARTUP_MS__ });
  // "Ambiente no servidor" e o SEGUNDO campo da startup e vem preenchido com o
  // default do SERVIDOR, que nem sempre e o ambiente do teste. Rodar no errado
  // nao acha o runner e o S3 espera calado ate o deadline. So mexe se o perfil
  // declarar 'environment' — sem o campo, o comportamento e o de antes.
  const envWanted = '__ENV__';
  if (envWanted) {
    const grp = page.getByRole('group', { name: 'Ambiente no servidor' });
    try { await grp.getByRole('combobox').selectOption(envWanted); }
    catch (e) { await grp.getByRole('textbox').fill(envWanted); }
    const got = await grp.getByRole('textbox').inputValue();
    if (got !== envWanted) return 'ENVFAIL:' + got;
  }
  await tb.fill('__PROG__');
  await page.getByRole('button', { name: 'Ok' }).click();
  return 'OK';
}
'@.Replace('__STARTUP_MS__', $startupMs).Replace('__PROG__', $StartProg).Replace('__ENV__', [string]$cfg.environment)
  $r = RunJs 's2-startup' $js
  if ("$r" -match 'ENVFAIL') { Bail "ambiente nao ficou em '$($cfg.environment)': $r" }
  if ("$r" -notmatch 'OK') { Bail "startup: $r" }
  $r
} | Out-Null

# ---- S3 (espera): paramDlg OU veredito direto (runner input-less) OU erro TLPP
# Duas pernas de proposito. A 1a cobra o `paramboxSec`: se nada aparece nesse
# prazo, grava evidencia e AVISA, em vez de consumir o `runSec` inteiro em
# silencio (era o efeito do antigo Max(paramboxMs, runMs) — um erro de startup
# de 90s virava 10 min de tela muda). A 2a so existe para runner input-less,
# que legitimamente demora o run todo ate pintar o veredito.
$waitJs = @'
async page => {
  const t = __WAIT_MS__;
  const wins = [
    page.getByRole('button', { name: 'Confirmar' }).waitFor({ timeout: t }).then(() => 'PARAMDLG'),
    page.getByText('Resultado do run').first().waitFor({ timeout: t }).then(() => 'VERDICT'),
    page.getByText(/__ERR__/).first().waitFor({ timeout: t }).then(() => 'TLPPERROR'),
  ];
  try { return await Promise.any(wins); } catch { return 'TIMEOUT'; }
}
'@.Replace('__ERR__', $errRegex)

$dlgState = Stage 'S3 wait dialog' {
  RunJs 's3-wait' $waitJs.Replace('__WAIT_MS__', [string]$paramboxMs)
}
$dlgState = "$($dlgState | Select-Object -Last 1)" -replace '"', ''

if ($dlgState -eq 'TIMEOUT' -and $runMs -gt $paramboxMs) {
  Write-Host ("  paramboxSec ({0}s) sem paramDlg nem veredito — evidencia em {1}; seguindo ate runSec ({2}s)" -f $cfg.timeouts.paramboxSec, $shots, $cfg.timeouts.runSec) -ForegroundColor Yellow
  PW screenshot --filename=(Join-Path $shots 's3-parambox-timeout.png') | Out-Null
  Set-Content (Join-Path $shots 's3-parambox-timeout.yml') (DecodeRaw (RunJs 's3-aria-slow' 'async page => await page.locator("body").ariaSnapshot()')) -Encoding UTF8
  $dlgState = Stage 'S3 wait (runSec)' {
    RunJs 's3-wait2' $waitJs.Replace('__WAIT_MS__', [string]($runMs - $paramboxMs))
  }
  $dlgState = "$($dlgState | Select-Object -Last 1)" -replace '"', ''
}

if ($dlgState -eq 'TLPPERROR') { Bail 'erro TLPP na abertura' }
if ($dlgState -eq 'TIMEOUT')   { Bail 'nem paramDlg nem veredito no prazo' }

# ---- S3: paramDlg — checkpoint (aria snapshot + screenshot) e Confirmar/Cancelar
if ($dlgState -eq 'PARAMDLG') {
  Stage 'S3 paramDlg' {
    $aria = RunJs 's3-aria' 'async page => await page.locator("body").ariaSnapshot()'
    $ariaText = DecodeRaw $aria
    Set-Content (Join-Path $shots 's3-checkpoint.yml') $ariaText -Encoding UTF8
    PW screenshot --filename=(Join-Path $shots 's3-paramdlg.png') | Out-Null
    # gate emp/fil: precedencia perfil > marcador; nunca chutar (regra da skill)
    $gates = @(
      @{ Labels = @('Empresa'); Want = $cfg.params.emp },
      @{ Labels = @('Filial Trab', 'Filial'); Want = $cfg.params.fil }
    )
    foreach ($g in $gates) {
      if ($g.Want -and -not (Test-ParamDlgField $ariaText $g.Labels $g.Want)) {
        Bail "checkpoint: campo '$($g.Labels -join "' ou '")' nao mostra '$($g.Want)' (ver s3-checkpoint.yml)"
      }
    }
    if ($Suite) {
      $r = RunJs 's3-suite' ('async page => { await page.getByRole("combobox").selectOption("__S__"); return "SUITE_OK"; }'.Replace('__S__', $Suite))
      if ("$r" -notmatch 'SUITE_OK') { Bail "selecao de suite: $r" }
    }
    $botao = if ($CancelAtParamDlg) { 'Cancelar' } else { 'Confirmar' }
    # Clicar ate o dialogo FECHAR, e nao uma vez so: depois de um selectOption o
    # primeiro clique no botao e engolido pelo canvas - ele apenas commita a
    # selecao do combo, e o dialogo continua aberto (medido em 09/09/2026:
    # apos1oClique=aberto, apos2oClique=FECHOU). Confirmar a AUSENCIA do botao e
    # o unico sinal confiavel de que o AdvPL recebeu o evento; o "CLICKED" que
    # estava aqui so provava que o playwright achou o elemento.
    $js = @'
async page => {
  const alvo = page.getByRole("button", { name: "__B__" });
  for (let i = 0; i < 4; i++) {
    if (await alvo.count() === 0) { return "FECHOU"; }
    await alvo.first().click();
    await page.waitForTimeout(2500);
  }
  return await alvo.count() === 0 ? "FECHOU" : "AINDA_ABERTO";
}
'@.Replace('__B__', $botao)
    $r = RunJs 's3-go' $js
    if ("$r" -notmatch 'FECHOU') { Bail "o paramDlg nao fechou apos clicar em ${botao}: $r" }
    $botao
  } | Out-Null

  if ($CancelAtParamDlg) {
    Stage 'S6 close' { PW close | Out-Null; 'ok' } | Out-Null
    Write-Host ("TOTAL (ate Cancelar): {0}s" -f [math]::Round($total.Elapsed.TotalSeconds, 1))
    exit 0
  }

  # ---- S4: aguardar o run (tela MUDA — o unico evento de fim e o veredito)
  $verdict = Stage 'S4 wait run' {
    $js = @'
async page => {
  const t = __RUN_MS__;
  try {
    return await Promise.race([
      page.getByText('Resultado do run').first().waitFor({ timeout: t }).then(() => 'VERDICT'),
      page.getByText(/__ERR__/).first().waitFor({ timeout: t }).then(() => 'TLPPERROR'),
    ]);
  } catch { return 'TIMEOUT'; }
}
'@.Replace('__RUN_MS__', [string]$runMs).Replace('__ERR__', $errRegex)
    RunJs 's4-wait' $js
  }
  if (("$($verdict | Select-Object -Last 1)" -replace '"', '') -ne 'VERDICT') { Bail "run nao chegou ao veredito: $verdict" }
}

# ---- S5: capturar — resumo do veredito (aria) + XML pelo canal disco
Stage 'S5 capture' {
  $aria = DecodeRaw (RunJs 's5-aria' 'async page => await page.locator("body").ariaSnapshot()')
  Set-Content (Join-Path $shots 's5-veredito.yml') $aria -Encoding UTF8
  $sum = if ($aria -match '([A-Z0-9_-]+ - (APROVADO|REPROVADO))') { $Matches[1] } else { 'veredito sem resumo legivel' }
  $xmlPath = $null
  if ($cfg.xmlExportDir) {
    foreach ($i in 1..10) {
      $f = Get-ChildItem $cfg.xmlExportDir -Filter *.xml -ErrorAction SilentlyContinue |
           Where-Object { $_.LastWriteTime -gt $runStart } |
           Sort-Object LastWriteTime -Descending | Select-Object -First 1
      if ($f) { $xmlPath = $f.FullName; break }; Start-Sleep 1
    }
  }
  if ($xmlPath) {
    $dest = Join-Path $results (Split-Path $xmlPath -Leaf)
    Copy-Item $xmlPath $dest -Force
    $tail = Get-Content $dest -Raw
    if ($tail -notmatch '</testsuites>\s*$') { Write-Host 'AVISO: XML nao termina em </testsuites>' -ForegroundColor Yellow }
    "$sum | XML: $dest"
  } else {
    Write-Host 'AVISO: sem XML novo no canal disco — usar a aba XML manualmente (previa ~60KB)' -ForegroundColor Yellow
    $sum
  }
} | Out-Null

# ---- S6: fechar sempre
Stage 'S6 close' { PW close | Out-Null; 'ok' } | Out-Null

Write-Host ''
Write-Host ("TOTAL: {0}s  ({1})" -f [math]::Round($total.Elapsed.TotalSeconds, 1), $StartProg)
$times.GetEnumerator() | ForEach-Object { Write-Host ("  {0,-22} {1,6}s" -f $_.Key, $_.Value) }
