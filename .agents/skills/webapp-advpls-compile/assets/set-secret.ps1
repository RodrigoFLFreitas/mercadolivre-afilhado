<#
.SYNOPSIS
  webapp-advpls-compile - guarda a senha do TDS no cofre DPAPI (Windows).
.DESCRIPTION
  Pede a senha de forma interativa (SecureString) e grava cifrada com DPAPI
  (Data Protection API): so este USUARIO nesta MAQUINA consegue decifrar.
  O blob fica em <WorkDir>/<SecretName>.psw. A senha nunca aparece em texto
  puro, nem no console, nem no git (o WorkDir ganha um .gitignore com "*",
  auto-ignorando tudo dentro dele).

  IMPORTANTE: rode isto NO SEU TERMINAL (e interativo). Um agente nao consegue
  rodar (a tool e nao-interativa e o prompt travaria) - e esse e o ponto:
  a senha so passa pelas suas maos, nunca pelo contexto do agente.
.PARAMETER SecretName
  Nome do segredo. Default 'default'. Use um por servidor se quiser (ex.: 'mistral-demo').
.PARAMETER WorkDir
  Pasta onde gravar o blob. Default: <repo>/tmp/advpls. Use a mesma pasta passada
  ao compile.ps1 -WorkDir. A pasta ganha um .gitignore com "*" (auto-ignorada).
.EXAMPLE
  ./set-secret.ps1
.EXAMPLE
  ./set-secret.ps1 -SecretName mistral-demo -WorkDir C:\Users\vinic\.advpls\portal
#>
[CmdletBinding()]
param(
  [string]$SecretName = 'default',
  [string]$WorkDir
)
$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
if (-not $WorkDir) { $WorkDir = Join-Path $repoRoot 'tmp\advpls' }
if (-not (Test-Path -LiteralPath $WorkDir)) { New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null }
# auto-ignorar no git: .gitignore com "*" na pasta mantem o blob de senha fora
# do git sem depender do .gitignore da raiz. Nao sobrescreve um existente.
$giFile = Join-Path $WorkDir '.gitignore'
if (-not (Test-Path -LiteralPath $giFile)) { Set-Content -LiteralPath $giFile -Value '*' -Encoding ASCII }

# se o WorkDir fica dentro de <repo>/tmp, garantir tambem um .gitignore com "*"
# na propria tmp/: TODO o conteudo de tmp/ fica fora do git, nao so o WorkDir.
$tmpDir = Join-Path $repoRoot 'tmp'
$workDirFull = [IO.Path]::GetFullPath($WorkDir)
if ($workDirFull.StartsWith($tmpDir + [IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase) -or
    $workDirFull.Equals($tmpDir, [System.StringComparison]::OrdinalIgnoreCase)) {
  $tmpGi = Join-Path $tmpDir '.gitignore'
  if (-not (Test-Path -LiteralPath $tmpGi)) { Set-Content -LiteralPath $tmpGi -Value '*' -Encoding ASCII }
}
$blob = Join-Path $WorkDir ("{0}.psw" -f $SecretName)

$sec = Read-Host "Senha TDS para '$SecretName'" -AsSecureString
if (-not $sec -or $sec.Length -eq 0) { throw 'Senha vazia - nada gravado.' }

$enc = ConvertFrom-SecureString -SecureString $sec   # DPAPI (CurrentUser)
[IO.File]::WriteAllText($blob, $enc, [System.Text.Encoding]::ASCII)
$sec.Dispose()

Write-Host "OK - segredo '$SecretName' gravado cifrado (DPAPI): $blob"
Write-Host "Decifravel so por este usuario/maquina. A pasta '$WorkDir' tem um .gitignore com '*' (auto-ignorada)."
