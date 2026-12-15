# advpls cli — referencia detalhada

Material de apoio da skill `webapp-advpls-compile`. Carregar sob demanda.

Fonte oficial: [totvs/tds-ls — TDS-cli-script.md](https://github.com/totvs/tds-ls/blob/master/TDS-cli-script.md).

---

## Por que NAO o modo legado

O modo legado `advpls tds-cli --tdsCliArguments="compile @arquivo"` (e o wrapper `tdscli.bat`/`tdscli.sh`) era a forma antiga, com params planos `serverType=... server=... psw=... program=...`. Em `advpls` **2.0.16** o `--tdsCliArguments` passou a ser tratado como flag sem valor e qualquer chamada termina com:

```
ERROR: Unexpected value after '--tdsCliArguments'.
```

Confirmado tambem que o problema independe de aspas/escape do shell (testado via `tdscli.bat` oficial, short-path 8.3, `--%`). **A forma suportada e `advpls cli <script.ini>`.**

Modos do binario (`advpls.exe [options] <mode>`): `language-server | cli | appre | tds-cli`. Usar **`cli`** (executa um script). `tds-cli` e o legado quebrado.

---

## Esquema do script .ini

Arquivo **CP1252/ANSI**, extensao `.ini`. Comentarios: `;` ou `#`. Secoes: `[nome]`. Executa em ordem; `skip=true` numa secao a ignora.

### Cabecalho (chaves de topo, antes das secoes)

| Chave | Descricao |
|---|---|
| `logToFile` | Caminho do arquivo de log (absoluto recomendado) |
| `showConsoleOutput` | `true` para ecoar no console alem do log |

### `[user]` (opcional) — variaveis reutilizaveis

```ini
[user]
INCLUDE_DIR=D:/Totvs/include
```
Referenciar depois como `${INCLUDE_DIR}`.

### `[authentication]`

| Chave | Descricao | Exemplo |
|---|---|---|
| `action` | `authentication` | |
| `server` | IP/host do AppServer | `192.0.2.10` |
| `port` | porta TDS/LSP (nao a do SmartClient) | `5250` |
| `secure` | `0` padrao / `1` SSL | `0` |
| `build` | versao do build ou `AUTO` | `AUTO` |
| `environment` | ambiente | `ENVIRONMENT` |
| `user` | usuario Protheus | `admin` |
| `psw` | senha em texto puro | (segredo) |

### `[authorization]` (opcional — antes de `[compile]`)

So necessario para fontes com `Function`/`Main Function` (exigem chave de compilacao).

```ini
[authorization]
action=authorization
authtoken=<chave_de_compilacao>
```

### `[compile]`

| Chave | Descricao |
|---|---|
| `action` | `compile` |
| `program` | fontes separados por `;` ou `,` (caminho absoluto) |
| `recompile` | `T`/`True` forca recompilacao (rebuild) |
| `includes` | pastas de include `.ch`/`.th` (`;`/`,` se varias) |

### `action = deleteProg`

Remove programas do RPO conectado. Depende da secao `[authentication]`; se a remocao exigir token de compilacao, criar `[authorization]` antes.

| Parametro | Valor | Descricao |
|---|---|---|
| `program` | nomes de arquivos e/ou diretorios separados por `,` ou `;` | programas a processar |
| `programList` | caminho relativo ou absoluto de um arquivo | arquivo com os nomes (fontes ou recursos), **um por linha** |

> Informar `program` **ou** `programList`, nunca os dois.

```ini
[deleteProg]
action=deleteProg
program=UPDEXP.PRW;UPDFEP01.PRW
```

Retorno de sucesso:

```log
[INFO] Starting program deletion.
[LOG] Starting build for environment producao.
[LOG] All programs successfully deleted from RPO.
[LOG] Committing end build.
[INFO] Program deletion finished.
```

**Irreversivel pelo CLI.** Restaurar exige recompilar o fonte.

### `[patchGen]` — geracao de patch

Gera um patch a partir do RPO do servidor autenticado. **Validado em 21/08/2026** (advpls 2.0.16, appserver 7.00.240223P): exit 0, patch com 2 fontes gerado e baixado.

| Chave | Descricao |
|---|---|
| `action` | `patchGen` |
| `fileResource` | objetos a empacotar, **nome como esta no RPO** (arquivo-fonte SEM caminho), separados por `;` ou `,` |
| `fileResourceList` | alternativa: caminho de um arquivo-texto com a lista de objetos |
| `patchType` | `PTM` \| `UPD` \| `PAK` |
| `patchName` | nome do arquivo de patch (opcional; sem ele o nome e gerado) |
| `saveLocal` | pasta LOCAL de destino — o patch e gerado no servidor e baixado pra ca |
| `saveRemote` | pasta no lado do SERVIDOR (alternativa ao saveLocal) |

Exemplo real (fluxo compilar-local -> gerar patch pra aplicar em alvo que nao aceita compile):

```ini
logToFile=D:/repo/tmp/advpls/tds-genpatch.log
showConsoleOutput=true

[authentication]
action=authentication
server=localhost
port=1234
secure=0
build=AUTO
environment=environment
user=admin
psw=__PSW__

[patchGen]
action=patchGen
fileResource=portalaprovacao.approversDBAccessRepository.tlpp;portalaprovacao.routes.tlpp
patchType=PTM
patchName=fix_ora00905_document_notes
saveLocal=D:/repo/tmp/advpls/patch/
```

Saida esperada (sucesso):

```
[INFO] Starting generate patch.
[INFO] Patch generated successfully.
[INFO] Patch fix_ora00905_document_notes.ptm generated at D:/repo/tmp/advpls/patch/
[INFO] Patch sent from appserver to user machine.
[INFO] Generate patch finished.
EXIT CODE: 0
```

Falha de permissao: `Insufficient privileges for BUILD_PATCH`. Atencao: os marcadores `[SUCCESS] ... compiled successfully` do `[compile]` NAO aparecem aqui — validar pelas linhas acima.

### `[patchApply]` — aplicacao de patch (NAO testado in loco)

Sintaxe da doc oficial (TDS-cli-script.md); privilegio exigido: `APPLY_PATCH`. Em TOTVS Cloud a aplicacao normalmente e pelo portal, nao por aqui.

| Chave | Descricao |
|---|---|
| `action` | `patchApply` |
| `patchFile` | caminho do arquivo de patch |
| `localPatch` | `True`/`T` = patch esta na maquina local; `False`/`F` = ja esta no AppServer |
| `applyOldProgram` | `True`/`T` aplica mesmo com programas de data mais antiga que a do RPO |

```ini
[patchApply]
action=patchApply
patchFile=D:/repo/tmp/advpls/patch/fix.ptm
localPatch=True
applyOldProgram=True
```

---

## Binarios por SO

Dentro da extensao instalada (`~/.vscode/extensions/totvs.tds-vscode-<versao>/node_modules/@totvs/tds-ls/`):

| SO | Caminho relativo |
|---|---|
| Windows | `bin/windows/advpls.exe` |
| macOS | `bin/mac/advpls` |
| Linux | `bin/linux/advpls` |

Os tres aceitam `advpls cli <script.ini>`. Os wrappers da skill descobrem a pasta da extensao mais recente via glob `totvs.tds-vscode-*` ordenado — sobrevive a upgrade.

Tambem distribuido via npm: `npm i -g @totvs/tds-ls` (binarios portateis), ou Releases em https://github.com/totvs/tds-ls/releases. Preferir o que ja vem na extensao para casar a versao com o que o usuario usa no VS Code.

---

## Setup macOS (binario nao-assinado)

1. **Permissao de execucao:** `chmod +x .../bin/mac/advpls` (o wrapper `compile.sh` faz).
2. **Gatekeeper / quarentena:** binario baixado via npm/extensao costuma vir com o atributo `com.apple.quarantine`, que o macOS bloqueia ("cannot be opened because the developer cannot be verified"). Remover: `xattr -d com.apple.quarantine .../bin/mac/advpls` (o wrapper tenta automaticamente). Se persistir, autorizar em System Settings > Privacy & Security apos a primeira tentativa.
3. **Apple Silicon:** se o binario for x86_64, precisa do Rosetta 2 (`softwareupdate --install-rosetta`). Verificar arquitetura com `file .../bin/mac/advpls`.
4. Caminhos no `.ini` com `/` normais; `logToFile` absoluto (ex.: `$HOME/.../tmp/advpls/tds-compile.log`).

> Nao testado in loco a partir deste ambiente (sessao Windows). A viabilidade vem de o binario macOS acompanhar a mesma extensao e aceitar o mesmo modo `cli`. Validar a primeira execucao num Mac real.

---

## Tipos de slot e o que esperar de cada um

Os servidores do seu ambiente estao em `~/.totvsls/servers.json`. **Nao versione essa
lista aqui** — ela carrega host, porta e nome de ambiente de cliente. O que vale
documentar e o comportamento por **tipo de slot**, medido em TCloud e em AppServer
proprio:

| Tipo de slot | secure | Compila pelo `advpls cli`? | Sintoma quando nao compila |
|---|---|---|---|
| AppServer proprio / on-premise | 0 | **sim** — e o alvo normal | — |
| TCloud "Servico ERP" | 1 | **nao** | TDS conecta e autentica, mas o build para em `Insufficient privileges for COMPILE`. E politica do slot, nao erro de configuracao: nao adianta mexer no `.ini` |
| TCloud "Acesso Exclusivo (desktop)" | - | **nao** | Broker SmartClient: **nao fala o protocolo TDS**. O handshake e recusado em todos os builds |
| TCloud "Acesso Exclusivo (VSCODE)" | 1 | **nao, na pratica** | TDS conecta, mas o build morre em `COMPILEERROR-300 / Resource temporarily unavailable`. A instancia desktop do acesso exclusivo sobe junto e segura o RPO desde o boot; `BuildKillUsers=1` **nao** resolve, porque o lock e de OUTRO processo |

**Consequencia pratica:** em TCloud, nenhum dos tres slots compila direto. Use o fluxo
**compilar num AppServer local + `[patchGen]`** e aplique o `.ptm` pelo portal do cliente.

`includes` do workspace (ex.: `D:/Totvs/include`) muda por maquina — ajuste no seu `.ini`.

---

## Gestao de segredo (cofre do SO) — por que e como

**Nunca** colocar a senha em: transcript do chat, memoria do agente, ou commitada. Os dois primeiros persistem em texto puro e passam pelo contexto do agente (vao para a API/logs). O fluxo dos wrappers:

```
set-secret  (interativo, terminal do usuario)  ->  cofre cifrado do SO
compile     ->  le do cofre  ->  .ini TRANSIENTE no temp (psw injetada)  ->  advpls cli  ->  apaga o .ini
```

### Pasta de trabalho (WorkDir)

Perfil, logs e (no Windows) o blob de senha ficam num `WorkDir`. **Perguntar ao usuario onde** antes de configurar — opcoes: `<repo>/tmp/advpls` (default), uma pasta fixa no repo (ex.: `.advpls/`), ou fora do repo (`~/.advpls/<projeto>`, `%LOCALAPPDATA%\advpls\<projeto>`). Passar via `-WorkDir`/`--workdir`; `set-secret.ps1` aceita o mesmo.

**Auto-ignore no git:** ao criar o `WorkDir`, os wrappers (`compile.ps1`/`compile.sh`/`set-secret.ps1`) gravam dentro dele um `.gitignore` com uma unica linha `*`. Isso ignora **tudo** na pasta (perfil, logs, blob de senha, o proprio `.gitignore`) mesmo que ela fique dentro do repo — sem editar o `.gitignore` da raiz. Um `.gitignore` ja existente na pasta nao e sobrescrito. Resultado: a `WorkDir` nunca vaza blob de senha nem logs pro git, em qualquer das 3 opcoes.

### Windows — DPAPI (sem dependencia)

```powershell
# guardar (uma vez, interativo):
ConvertFrom-SecureString -SecureString (Read-Host 'Senha' -AsSecureString) | Set-Content tmp/advpls/default.psw
# ler (runtime):
$psw = [System.Net.NetworkCredential]::new('', (ConvertTo-SecureString (Get-Content -Raw tmp/advpls/default.psw))).Password
```

`ConvertFrom-SecureString` sem `-Key` usa DPAPI (escopo CurrentUser): o blob so e decifravel pelo mesmo usuario/maquina. Preferido ao `Microsoft.PowerShell.SecretManagement`/`SecretStore` aqui porque o SecretStore exige senha de unlock (prompt interativo) que travaria o compile dirigido por agente; DPAPI le sem prompt.

### macOS — Keychain / Linux — libsecret

```bash
# macOS guardar / ler:
security add-generic-password -U -s tds-advpls -a default -w        # prompt
security find-generic-password -w -s tds-advpls -a default          # le
# Linux (libsecret):
secret-tool store --label='tds-advpls:default' service tds-advpls account default
secret-tool lookup service tds-advpls account default
```

No macOS, o primeiro acesso de um binario novo ao item do Keychain pode abrir um dialog "permitir acesso" — escolher *Always Allow* torna os proximos silenciosos.

### .ini transiente

O wrapper substitui o marcador literal `__PSW__` do perfil pela senha e grava um `.ini` em pasta temporaria do SO (nome aleatorio), executa, e apaga num `finally`/`trap`. A senha so existe: (a) cifrada no cofre e (b) por segundos no `.ini` transiente — nunca no perfil versionavel, nunca no transcript.

## Checklist de pre-requisitos

1. AppServer/ambiente acessivel na rede (VPN se remoto).
2. Usuario autenticavel.
3. Includes configurados (`.ch`/`.th`).
4. Acesso **exclusivo ao RPO** (sem outros users/JOBS travando).
5. Chave `.aut` apenas para `Function`/`Main Function`.
6. Fontes em **CP-1252**.
7. Evitar drives de nuvem (OneDrive/GDrive) — compilacao parcial.
