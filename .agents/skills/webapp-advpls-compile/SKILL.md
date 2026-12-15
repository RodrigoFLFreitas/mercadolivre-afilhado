---
name: webapp-advpls-compile
description: 'Compila fontes AdvPL/TLPP (Protheus), gera/aplica patches (.ptm/.upd/.pak) e REMOVE programas do RPO de forma headless pela linha de comando com "advpls cli <script.ini>" (TDS Language Server), sem abrir o VS Code e sem depender de atalho de teclado. Cobre o wrapper Windows (PowerShell) e macOS/Linux (bash), o template de script .ini (secoes [authentication]/[compile]/[authorization]/[patchGen]/[patchApply]/[deleteProg]), descoberta automatica do binario advpls na extensao TOTVS.tds-vscode, e o tratamento da senha (fica no .ini do usuario, nunca lida nem ecoada pelo agente). Use quando o usuario quer "compilar headless", "compilar sem VS Code", "compilar via CLI/terminal", "advpls cli", "tds-cli", "build automatizado/CI", "gerar patch", "gerar .ptm", "patchGen", "patch para aplicar no portal/TCloud", "remover fonte do RPO", "apagar programa do RPO", "deleteProg", ou quando um agente precisa enviar fontes ao RPO sem UI. Para compilar DENTRO do VS Code com a extensao TDS, use a skill advpl-tlpp-compile.'
license: MIT
metadata:
  domain: Protheus
  maintainer: Customizacoes ADVPL/TLPP
  author: Vinicius Barbosa
  version: '1.5.1'
  category: Build and Compilation
  source: 'TOTVS tds-ls (advpls cli script): https://github.com/totvs/tds-ls/blob/master/TDS-cli-script.md'
---

# AdvPL/TLPP Compile Headless (advpls cli)

## Overview

Compila AdvPL/TLPP **sem VS Code e sem teclado**, rodando o binario `advpls` (TDS Language Server, que ja vem dentro da extensao `TOTVS.tds-vscode`) no modo `cli`, que executa um **script `.ini`** descrevendo conexao + compilacao. Isso da a um agente (ou a um CI) uma forma real de enviar fontes ao RPO por terminal.

Esta skill e a variante **headless/CLI** da `advpl-tlpp-compile` (que compila pela UI da extensao no VS Code). Quando o agente nao consegue disparar comandos do VS Code nem usar atalho (ex.: rodando fora do VS Code, ou tier "IDE" do computer-use bloqueando tecla), use esta.

## CRITICO

1. **NAO usar o modo legado `tds-cli` / `tdscli.bat` / `--tdsCliArguments=`.** Em `advpls` 2.0.16 esse argumento virou flag-sem-valor e toda chamada falha com `ERROR: Unexpected value after '--tdsCliArguments'`. O formato plano `key=value` (`compile @arquivo.txt`) **nao funciona** nessa versao. Use sempre `advpls cli <script.ini>`.
2. **NUNCA pedir a senha no chat, ler, ecoar, gravar em log/memoria nem transmitir.** Transcript e memoria persistem em texto puro e passam pelo contexto do agente — sao os PIORES lugares para um segredo. A senha vem do **cofre do SO** (DPAPI no Windows via `set-secret.ps1`; Keychain/libsecret no macOS/Linux via `set-secret.sh`), e quem a digita e o usuario, no proprio terminal. O wrapper injeta a senha num `.ini` **transiente** (temp do SO, apagado apos compilar) e o agente nunca ve o valor. O modo legado `-Ini`/`compile.ini` (senha em arquivo gitignorado) so como fallback.
3. **Nunca compilar sem OK explicito do usuario** (regra do CLAUDE.md do backend). Gere o `.ini`, peca confirmacao, so entao rode.
4. **Confirmar o servidor-alvo na PRIMEIRA compilacao de cada sessao — sempre, mesmo com perfil ja configurado.** Antes do primeiro compile de uma sessao, leia do perfil (`compile.profile.ini`; NUNCA a senha) `server:port` + `environment` + `user` e mostre ao usuario: _"Vou compilar em `<server>:<port>`, ambiente `<environment>`, usuario `<user>`. Confirma esse servidor?"_ — so compile apos o OK. Um perfil herdado pode apontar pro servidor errado (ex.: producao); a precaucao e enviar fonte ao alvo certo. Se o usuario negar, troque o alvo (ver `servers.json` / tabela de servidores em [references/advpls-cli-reference.md](references/advpls-cli-reference.md)) e reconfirme. Depois da 1a confirmacao **na mesma sessao** nao reperguntar o servidor a cada compile — mas o OK do item 3 continua valendo por compile. Ver detalhe em [Confirmacao do servidor-alvo](#confirmacao-do-servidor-alvo-1a-vez-na-sessao).
5. **Pre-requisitos do compilador:** acesso **exclusivo ao RPO**; fontes em **CP-1252** (UTF-8 compila com mojibake — ver skill `utf8-to-cp1252-conversion`); **chave `.aut`** somente se o fonte tiver `Function`/`Main Function` (secao `[authorization]`).
6. **Ler o resultado antes de declarar sucesso.** Conferir `[SUCCESS] ... compiled successfully` / `All files compiled successfully` e `EXIT CODE: 0`. Exit != 0 ou ausencia de `[SUCCESS]` = falha. Em runs de **patchGen** os marcadores sao outros — `Patch generated successfully.` + `Generate patch finished.` (o `[SUCCESS] ... compiled` NAO aparece; ver secao "Geracao de patch").

## Onde gravar os artefatos (perguntar SEMPRE)

Os wrappers usam uma **pasta de trabalho** (`WorkDir`) que guarda: o perfil `compile.profile.ini` (sem senha), os logs por-run e — no Windows — o blob de senha cifrado `<nome>.psw`. **Antes de configurar, PERGUNTE ao usuario onde criar essa pasta.** Ofereca opcoes:

| Opcao | Caminho sugerido |
|---|---|
| Efemera no repo (default) | `<repo>/tmp/advpls` |
| Fixa no repo | `<repo>/.advpls` (ou outro nome) |
| Fora do repo | `~/.advpls/<projeto>` (mac/Linux) · `%LOCALAPPDATA%\advpls\<projeto>` (Windows) |

**Git — auto-ignore (nada a editar na raiz):** ao criar a `WorkDir`, os wrappers (`compile.ps1`/`compile.sh`/`set-secret.ps1`) gravam dentro dela um **`.gitignore` com uma unica linha `*`**. Isso faz o git ignorar **tudo** dentro da pasta (perfil, logs, blob de senha e o proprio `.gitignore`) — mesmo que a pasta fique versionada dentro do repo, e sem tocar no `.gitignore` da raiz. Um `.gitignore` ja existente na pasta **nao** e sobrescrito. Alem disso, quando a `WorkDir` fica dentro de `<repo>/tmp` (caso do default `tmp/advpls`), os wrappers gravam o **mesmo `.gitignore` com `*` tambem na propria `tmp/`** — TODO o conteudo de `tmp/` fica fora do git, nao so a `WorkDir`. Portanto qualquer das 3 opcoes acima ja nasce fora do git.

**Apos o usuario aceitar uma opcao:** passe o caminho aos wrappers via `-WorkDir <dir>` (PowerShell) / `--workdir <dir>` (bash); a `set-secret.ps1` aceita o mesmo `-WorkDir`. Sem o parametro, o default e `<repo>/tmp/advpls`. Nao e preciso editar o `.gitignore` da raiz — a pasta se auto-ignora.

## Confirmacao do servidor-alvo (1a vez na sessao)

**Compilar manda fonte pro RPO de um servidor — mandar pro errado (ex.: producao) e caro.** Por isso, na **primeira compilacao de cada sessao**, confirme o alvo com o usuario ANTES de rodar — mesmo que o perfil ja esteja pronto (um perfil herdado/antigo pode apontar pro lugar errado).

Fluxo:

1. Abra `<WorkDir>/compile.profile.ini` e leia so os campos **nao-secretos**: `server`, `port`, `environment`, `user`. **Nunca leia nem ecoe `psw=`.**
2. Mostre o alvo e peca OK, ex.:
   > Vou compilar em **`192.0.2.10:5250`**, ambiente **`NOME_ENV`**, usuario **`admin`**. Confirma esse servidor?
3. **OK** → segue pro compile (ainda vale o OK explicito do compile, item 3 do CRITICO).
   **Nao** → troque `server`/`port`/`environment`/`user` no perfil (tipos de slot e o que esperar de cada um em [references/advpls-cli-reference.md](references/advpls-cli-reference.md)) e reconfirme.
4. Confirmado uma vez, **nao repergunte o servidor** nos proximos compiles da MESMA sessao. Sessao nova = confirma de novo.

Se ainda nao ha perfil (primeira configuracao), a escolha do servidor ja acontece ao montar o `.ini` — mesmo assim, ecoe o alvo final e confirme antes do primeiro run.

## Quick start (cofre do SO — recomendado)

0. **Escolher onde gravar** — perguntar ao usuario (secao acima). `<WorkDir>` = caminho aceito; default `<repo>/tmp/advpls`. Ao criar a pasta os wrappers ja gravam um `.gitignore` com `*` dentro dela (auto-ignorada) — nao precisa editar o `.gitignore` da raiz.
1. Copiar `assets/compile.profile.ini.template` para `<WorkDir>/compile.profile.ini` e ajustar `server`/`port`/`environment`/`user` (ver `servers.json`), `program=` (caminho ABSOLUTO, `;` ou `,`) e `includes=`. **Sem senha** — a linha fica `psw=__PSW__`.
2. Guardar a senha **uma vez**, no proprio terminal (interativo):
   - Windows: `assets/set-secret.ps1 [-SecretName default] [-WorkDir <dir>]`
   - macOS/Linux: `assets/set-secret.sh [default]`  (segredo vai pro Keychain/libsecret, nao depende de WorkDir)
3. Compilar (o wrapper puxa a senha do cofre, gera um `.ini` transiente, roda, apaga). **Se for o 1o compile da sessao, confirme antes o servidor-alvo** (ver [Confirmacao do servidor-alvo](#confirmacao-do-servidor-alvo-1a-vez-na-sessao)):
   - Windows: `assets/compile.ps1 [-SecretName default] [-WorkDir <dir>]`
   - macOS/Linux: `assets/compile.sh [--secret default] [--workdir <dir>]`
4. Conferir `EXIT CODE: 0` + `[SUCCESS]`.

Os wrappers **descobrem o binario** na extensao `TOTVS.tds-vscode-*` mais recente sozinhos (sobrevivem a upgrade).

**Fallback (arquivo direto):** um `.ini` COMPLETO com `psw=` (gitignorado) via `assets/compile.ini.template` -> `tmp/advpls/compile.ini`, rodando `compile.ps1 -Ini <...>` / `compile.sh --ini <...>`. Menos seguro (senha parada em disco) — preferir o cofre.

**As acoes do CLI vao MUITO alem de `compile`.** O `advpls cli` aceita `authentication`, `authorization`, `compile`, `validate`, `deleteProg`, `defragRPO`, `patchGen`, `patchValidate`, `patchApply`, `patchInfo` e `getID`. O `--help` do binario **nao lista nenhuma delas** — quem so olha o `--help` conclui que a acao nao existe. A referencia completa, com a tabela de parametros de cada acao, esta no `TDS-cli-script.md` oficial, que vem DENTRO da extensao instalada:

```
<extensao TOTVS.tds-vscode>/node_modules/@totvs/tds-ls/TDS-cli-script.md
```

Consultar esse arquivo antes de concluir que algo "so da para fazer pelo VS Code".

## Geracao de patch (`[patchGen]`)

O mesmo `advpls cli` **gera patch** (.ptm/.upd/.pak) a partir de um RPO — perfil com `[authentication]` + `[patchGen]`, rodado pelos MESMOS wrappers (`compile.ps1 -Profile <ini>` / `compile.sh --profile <ini>`; eles executam qualquer perfil com `__PSW__`, nada muda nos assets). Validado em 21/08/2026 (exit 0, patch de 2 fontes baixado do appserver).

```ini
[patchGen]
action=patchGen
fileResource=fonte1.tlpp;fonte2.prw
patchType=PTM
patchName=meu_patch
saveLocal=D:/caminho/local/patch/
```

- `fileResource` = nomes dos objetos **como estao no RPO** (nome do arquivo-fonte, SEM caminho), separados por `;`/`,`. Alternativa: `fileResourceList=<arquivo com a lista>`.
- `patchType` = `PTM` | `UPD` | `PAK`. `patchName` e opcional (sem ele o nome e gerado).
- `saveLocal` = pasta local: o patch e gerado no servidor e **baixado** para ela (`Patch sent from appserver to user machine.`). `saveRemote` grava no lado do servidor.
- **Sucesso** = `Patch generated successfully.` + `Generate patch finished.` + `EXIT CODE: 0`. O wrapper imprime "OK - compilado." em qualquer exit 0 — nao confiar nessa linha; os marcadores `[SUCCESS] ... compiled` NAO aparecem em patchGen.
- O servidor pode negar com `Insufficient privileges for BUILD_PATCH` (analogo ao de compile). Existe tambem `[patchApply]` (aplicacao via CLI) — chaves em [references/advpls-cli-reference.md](references/advpls-cli-reference.md).

**Quando usar:** alvo que nao aceita compile direto (ex.: TOTVS Cloud, onde a porta de servico nega compile e o RPO fica preso por outra instancia). Fluxo que funciona: compilar os fontes num **RPO local** (`[compile]`) -> gerar o `.ptm` desse RPO (`[patchGen]`) -> aplicar no alvo pelo portal/aplicador. Regras de confirmacao (itens 3 e 4 do CRITICO) valem igual: patchGen tambem autentica num servidor.

## Remocao do RPO (`[deleteProg]`)

O mesmo `advpls cli` **apaga programa do RPO** — nao precisa do VS Code. Perfil com `[authentication]` + `[deleteProg]`, rodado pelos MESMOS wrappers. Validado em 04/09/2026 (exit 0, dois compatibilizadores aposentados removidos do RPO de homologacao).

```ini
[deleteProg]
action=deleteProg
program=UPDEXP.PRW;UPDFEP01.PRW
```

- `program` = nomes dos arquivos e/ou diretorios **como estao no RPO**, separados por `;` ou `,`. Alternativa: `programList=<arquivo com um nome por linha>`. Informar **um ou outro, nunca os dois**.
- Depende da secao `[authentication]`. Se a remocao exigir token de compilacao, criar a secao `[authorization]` ANTES desta.
- **Sucesso** = `Starting program deletion.` + `All programs successfully deleted from RPO.` + `Committing end build.` + `EXIT CODE: 0`. Como em qualquer build, `Aborting end build (rollback changes)` descarta o lote inteiro.
- **Irreversivel pelo CLI**: nao ha "undo". Restaurar exige recompilar o fonte, entao confirmar que ele ainda existe no repositorio (ou no historico do git) ANTES de remover. As regras de confirmacao (itens 3 e 4 do CRITICO) valem igual — e com mais razao, porque aqui se destroi objeto em vez de criar.

**Quando usar:** aposentar rotina que saiu do repositorio (compatibilizador substituido, fonte renomeado que deixou orfao no RPO), ou limpar simbolo duplicado.

## Logs (com horario)

O log nativo do `advpls` (`logToFile` do perfil) **nao** carimba hora por linha. Os wrappers geram, em cada run, um log proprio com **timestamp por linha** (`[yyyy-MM-dd HH:mm:ss] ...`) em `<WorkDir>/logs/compile_<yyyyMMdd_HHmmss>.log` — nome por-run (nao sobrescreve, mantem historico). O exit code reportado e o do `advpls` (preservado via `$LASTEXITCODE`/`${PIPESTATUS[0]}`, nao o do filtro de timestamp). Os logs nao vao ao git: o `<WorkDir>` tem um `.gitignore` com `*` gravado pelos wrappers na criacao (auto-ignora tudo dentro).

## Cross-platform

| SO | Binario (dentro da extensao TDS) | Wrapper |
|---|---|---|
| Windows | `node_modules/@totvs/tds-ls/bin/windows/advpls.exe` | `assets/compile.ps1` |
| macOS | `.../bin/mac/advpls` | `assets/compile.sh` |
| Linux | `.../bin/linux/advpls` | `assets/compile.sh` |

O mesmo script `.ini` serve nos tres. No macOS o binario e nao-assinado: o wrapper faz `chmod +x` e remove a quarentena do Gatekeeper (`xattr -d com.apple.quarantine`). Caminhos no `.ini` usam `/` (funciona em todos). Ver setup macOS detalhado em [references/advpls-cli-reference.md](references/advpls-cli-reference.md).

## Formato do script .ini (resumo)

Encoding **CP1252/ANSI**; comentarios com `;` ou `#`; secoes `[...]`; executa as secoes em ordem.

```ini
logToFile=/caminho/abs/tds-compile.log
showConsoleOutput=true

[authentication]
action=authentication
server=192.0.2.10
port=5250
secure=0
build=AUTO
environment=NOME_ENV
user=USUARIO
psw=SENHA

[compile]
action=compile
program=/abs/fonte1.tlpp;/abs/fonte2.tlpp
recompile=T
includes=D:/Totvs/include
```

`secure`=0/1 (SSL). `build`=`AUTO` (detecta) ou a versao exata. `recompile=T` forca rebuild. `[authorization]` com `authtoken=<chave>` antes de `[compile]` so quando ha `Function`/`Main Function`. Esquema completo + tabela de campos em [references/advpls-cli-reference.md](references/advpls-cli-reference.md).

## Gestao da senha (cofre do SO)

- **Windows — DPAPI.** `set-secret.ps1` cifra a senha com a Data Protection API (`ConvertFrom-SecureString`, escopo CurrentUser) e grava o blob em `<WorkDir>/<nome>.psw` — so este usuario/maquina decifra. Escolha proposital sobre o `SecretManagement`/`SecretStore`: o SecretStore exige uma senha de unlock que **travaria** o compile dirigido por agente (tool nao-interativa); DPAPI le sem prompt.
- **macOS — Keychain** (`security`); **Linux — libsecret** (`secret-tool`). `set-secret.sh` grava; `compile.sh` le em runtime.
- Um segredo por servidor, se quiser: `set-secret.ps1 -SecretName mistral-demo` + `compile.ps1 -SecretName mistral-demo`.
- `set-secret.*` e **interativo** — roda no terminal do usuario; um agente nao-interativo nao consegue (e esse e o ponto: a senha so passa pelas maos do usuario).

## Assets

- **`assets/compile.profile.ini.template`** — PERFIL `.ini` SEM senha (`psw=__PSW__`); copiar para `tmp/advpls/compile.profile.ini` e ajustar.
- **`assets/set-secret.ps1`** — Windows; guarda a senha cifrada (DPAPI). Interativo.
- **`assets/set-secret.sh`** — macOS (Keychain) / Linux (libsecret); guarda a senha. Interativo.
- **`assets/compile.ps1`** — wrapper Windows; modo cofre (`-SecretName`, perfil -> `.ini` transiente apagado) ou legado (`-Ini`). Descobre `advpls.exe`. Nao imprime senha.
- **`assets/compile.sh`** — wrapper macOS/Linux; modo cofre (`--secret`/`--profile`) ou legado (`--ini`); `chmod +x`/`xattr` no mac.
- **`assets/compile.ini.template`** — (fallback) `.ini` COMPLETO com `psw=`; modo legado `-Ini`/`--ini`.

## Troubleshooting

| Sintoma | Causa | Fix |
|---|---|---|
| `Unexpected value after '--tdsCliArguments'` | usou o modo legado `tds-cli` | use `advpls cli <ini>` |
| `Unexpected value` lendo um `@arquivo.txt` | formato legado plano | converta para `.ini` (secoes) |
| Mojibake / sintaxe invalida pos-compile | fonte em UTF-8 | converter para CP-1252 e recompilar |
| `exclusive access to the objects repository` | outro user/JOB segura o RPO | desconectar, ou `BuildKillUsers` no appserver.ini |
| `COMPILEERROR-300 Failed to open repository` + `The process cannot access the file because it is being used by another process` (exit `40910`) | **o servico REST do proprio produto segura o RPO** — e o suspeito n1 em projeto que expoe API (portal, integracao): ele fica no ar o tempo todo e nao aparece como "usuario logado". Nao confundir com processo local: os `advpls.exe` da maquina costumam ser o **Language Server do VS Code** (classifique por `CommandLine` — sem ` cli ` = language server) e matar nao ajuda; sessoes de browser/WebApp tambem nao seguravam | parar o servico REST (ou o job/servico que consome o ambiente), recompilar e subir de novo. Confirmado em 13/08/2026: duas tentativas falhando identico, sucesso imediato apos parar o REST. **Lembrar de religar o servico** — o portal fica fora do ar enquanto isso |
| `Function`/`Main Function` rejeitado | sem chave de compilacao | secao `[authorization]` com `authtoken` |
| macOS: binario nao executa / "cannot be opened" | sem permissao / quarentena Gatekeeper | `chmod +x` + `xattr -d com.apple.quarantine` (o wrapper ja faz) |

Servidores conhecidos e mais detalhes em [references/advpls-cli-reference.md](references/advpls-cli-reference.md).
