---
name: webapp-probat-browser-run
description: 'Executa runners ProBat (U_runTest<Area>, ex.: U_runTestCompras) abrindo o WebApp Protheus no browser com a playwright-cli, em modo headed ou headless: digita o programa inicial na tela de startup (DOM), preenche o dialogo de parametros do harness (u_paramDlg, canvas — checkpoint com aria snapshot + screenshot antes do Confirmar), aguarda o run (que e mudo: a janela de progresso fica desligada no harness) ate a tela de veredito, e captura o XML do run — pelo arquivo carimbado em disco (unico canal completo; a aba XML da tela de veredito e uma previa de ~60KB) ou, em run pequeno sem acesso a pasta, pelo canal snapshot da aba XML (textbox do overlay de acessibilidade, funciona headless sem clipboard). Toda espera e event-driven por run-code + waitFor (Promise.any), nunca sleep fixo nem poll de shell. Exige o marcador probat-harness.json do projeto (empresa/filial confirmadas) como pre-condicao bloqueante — sem ele a sessao nem abre. Dois modos: scriptado (assets/run-probat-playwright.ps1 roda S0-S6 num comando, para lote/CI) e assistido (o agente dirige estado a estado e decide em anomalia). Use quando o usuario quer "rodar teste ProBat no webapp", "executar U_runTest pelo browser", "rodar probat headless", "automatizar run de teste Protheus" ou "abrir o webapp e rodar um programa inicial". Para escrever fixtures/asserts use webapp-probat-testing; para montar o harness/runner use webapp-probat-suite-setup; para compilar os fontes antes use webapp-advpls-compile.'
license: MIT
metadata:
  domain: Protheus
  maintainer: Customizacoes ADVPL/TLPP
  author: Vinicius Barbosa
  version: '2.0.4'
  category: Testing
  source: 'playwright-cli: https://github.com/microsoft/playwright (npm @playwright/cli)'
---

# ProBat Browser Run — executar o runner pelo WebApp no browser

## Overview

Fecha o elo de EXECUCAO da familia ProBat: o WebApp Protheus e dirigido no
browser (headed ou headless) pela `playwright-cli` — digita o programa inicial
(`U_runTest<Area>`), preenche o dialogo de parametros do harness, aguarda o run
e captura o XML JUnit do resultado.

> **Fluxo do harness atual (validado 14/07/2026 no CCM):** o runner abre um
> **dialogo proprio** (`test.common.u_paramDlg` — "Testes ProBat - <area>",
> campos + combo Suite + botoes **Confirmar/Cancelar**) que NAO depende de
> env e abre ~5-10s apos o OK do startup (so o boot da thread). Apos
> Confirmar: **nada** — o run e MUDO (a janela de progresso "ProBat -
> Executando testes" esta desligada desde 12/08/2026, ver o box no S4) — e,
> no fim, a **tela de veredito** "ProBat - Resultado do run". Harness antigo
> (ParamBox) segue o mesmo playbook, mas o dialogo demora +~5s para abrir
> (RpcSetEnv antes do input).

## Familia ProBat

| Skill | Responsabilidade |
|---|---|
| [`webapp-probat-testing`](../webapp-probat-testing/SKILL.md) | Escrever fixtures `@TestFixture`/`@Test` e asserts |
| [`webapp-probat-suite-setup`](../webapp-probat-suite-setup/SKILL.md) | Harness: runner, config cross-thread, stamp XML, probat-viewer |
| **`webapp-probat-browser-run`** (esta) | **Executar** o runner pelo WebApp no browser e capturar o resultado |
| [`webapp-advpls-compile`](../webapp-advpls-compile/SKILL.md) | Pre-requisito: compilar os fontes no RPO antes do run |

## CRITICO (regras de ouro)

1. **Estado por texto, print no checkpoint.** Antes de cada acao, ler o estado
   pelo canal TEXTO — `snapshot` (arvore de acessibilidade: refs `eN`, papeis e
   o VALUE dos campos), `eval "el => el.value" eN` (valor de um campo),
   `snapshot --filename=<arquivo>` (arvore inteira em disco, para
   conferencia/diff). Os controles interativos do canvas (botoes, abas,
   checkbox, campos de texto) tem **overlay de acessibilidade DOM** que expoe
   refs, o VALUE dos campos e ate os TITULOS das janelas como texto — e a base
   tanto da deteccao de tela quanto da captura do XML. Screenshot e OBRIGATORIO
   so em: (a) checkpoint pre-Confirmar no S3 (parametro errado roda teste errado
   em silencio), (b) qualquer timeout ou tela inesperada. Nunca agir sem o
   estado confirmado — por texto no caminho feliz, por print no
   checkpoint/anomalia.
2. **Espera event-driven por `run-code` + `waitFor`, nunca sleep fixo nem poll
   de shell.** Uma unica chamada `run-code` com `Promise.any([...])` corre as
   hipoteses em paralelo (dialogo alvo, veredito, erro TLPP) e devolve a
   primeira que acontecer, com o deadline do perfil (`paramboxSec`, `runSec`)
   como timeout do proprio `waitFor`. **Deadline sem hit = anomalia ->
   screenshot + parar.** Nada de `Start-Sleep`/`sleep` chutado entre estados.
   O overlay expoe os titulos das janelas como texto acessivel, entao
   `getByText('Resultado do run')` casa (validado 21/08/2026) — nao e preciso
   grepar snapshot em loop.
3. **Dentro de `run-code`, locator; fora, ref do snapshot imediato — e `name`
   sempre com `exact: true`.** Os refs `eN` sao reatribuidos a cada snapshot:
   dentro de um `run-code` (que roda depois da pagina mudar) use
   `getByRole`/`getByText`, nunca refs. E `getByRole(..., { name })` casa por
   **substring**: na tela de veredito, `{ name: 'XML' }` pega o botao
   **"Copiar XML"** do rodape em vez da aba `XML` — clique sem erro, aba que
   nao troca, captura do Resumo (~410 bytes) no lugar do XML. Sempre
   `{ name: '...', exact: true }` quando o rotulo puder ser prefixo de outro.
4. **Tela inesperada = parar.** Dialog de erro TLPP, "programa nao existe",
   desconexao de websocket, OU timeout de um `waitFor`: mostrar o screenshot ao
   usuario e aguardar decisao. Nao improvisar cliques.
5. **Falha de teste != falha da skill.** Run completo + XML capturado =
   sucesso da skill; failed/errors sao RESULTADO a reportar.
6. **Sessao nomeada + cleanup.** Sempre `-s=probat` e sempre
   `playwright-cli -s=probat close` ao final (sucesso ou erro).
7. **Sem segredos.** O ambiente-alvo nao tem tela de login. Se um dia
   houver, a senha segue o padrao cofre do SO da `webapp-advpls-compile`
   (agente nunca ve, nunca em perfil/chat/log).

## Pre-requisitos

- `probat-harness.json` presente no projeto (empresa/filial confirmadas) — ver
  o **Gate de ambiente** da [`webapp-probat-suite-setup`](../webapp-probat-suite-setup/SKILL.md).
  **Ausente = pare aqui**: rodar o gate antes de abrir sessao. Runner com
  empresa de outro ambiente aborta no check de dicionario e queima uma sessao +
  um run inteiros.
- `playwright-cli` disponivel: `npx --no-install playwright-cli --version`; se
  nao houver local, `npm install -g @playwright/cli@latest`.
- Fontes do harness compilados no RPO (runner, config-helper, fixtures) —
  ver `webapp-advpls-compile`.
- AppServer com WebApp no ar (URL do perfil).

## Perfil de configuracao (WorkDir — perguntar SEMPRE)

A skill usa uma pasta de trabalho para o perfil e as evidencias do run.
**Antes de configurar, PERGUNTE ao usuario onde criar** (mesmo padrao da
`webapp-advpls-compile`):

| Opcao | Caminho sugerido | `.gitignore` |
|---|---|---|
| Efemera no repo (default) | `<repo>/tmp/webapp-run` | ja coberto por `tmp/` |
| Fixa no repo | `<repo>/.webapp-run` | **adicionar ao `.gitignore`** |
| Fora do repo | `~/.webapp-run/<projeto>` (mac/Linux) / `%LOCALAPPDATA%\webapp-run\<projeto>` (Windows) | nao precisa |

Depois copiar `assets/run.profile.json.template` para
`<WorkDir>/run.profile.json` e ajustar com o usuario:

| Campo | Significado |
|---|---|
| `webappUrl` | URL do WebApp (ex.: `http://localhost:8080/webapp/`) |
| `environment` | Ambiente do combo "Ambiente no servidor" da startup (ex.: `meu_ambiente_dev`). O WebApp preenche esse campo com o default do SERVIDOR, que nem sempre e o do teste — no ambiente errado o runner nao existe e o S3 espera calado. Vazio = nao mexe no campo (comportamento anterior) |
| `startProg` | Runner default (ex.: `U_runTestCompras`); pedido no chat sobrepoe |
| `params` | Defaults do dialogo de parametros (branch/product/supplier/request/emp/fil). **Precedencia de `emp`/`fil`: `run.profile.json` > `probat-harness.json` do projeto > ERRO** — nunca chutar. `params.emp`/`params.fil` VAZIOS contam como AUSENTES e caem para o marcador (mesma regra do Gate de ambiente da `webapp-probat-suite-setup`: "`env.emp` ou `env.fil` vazios -> tratar como 'nao achou'") — um profile com `emp`/`fil` vazio NAO e o profile "vencendo" com valor vazio. Ao montar o perfil, preencher `params.emp`/`params.fil` com `env.emp`/`env.fil` do marcador. Para os DEMAIS campos (branch/product/supplier/request) vale a regra normal: vazio segue aceitando o prefill da ultima config |
| `xmlExportDir` | Dir LOCAL onde o XML carimbado fica acessivel (appserver local: o proprio export dir/rootpath). Vazio = appserver remoto sem acesso a pasta -> so o canal tela, que **corta em ~60KB** (ver S5); em suite grande, preencher deixa de ser preferencia e vira requisito. O espelho `u_mirrorResults`/`localXmlDir` foi removido do harness |
| `headless` | `false` (usuario acompanha a janela) / `true` (sem janela) |
| `timeouts` | `startupSec` (tela inicial), `paramboxSec` (dialogo de parametros abrir), `runSec` (run completo) |

Evidencias do run vao em `<WorkDir>/shots/` (screenshots + aria snapshots), o
XML capturado em `<WorkDir>/results/` e os snapshots automaticos da CLI em
`<WorkDir>/.playwright-cli/`. O runner scriptado executa cada chamada da
`playwright-cli` com o `cwd` apontando para o `WorkDir`, para que essa pasta
temporaria nao seja criada na raiz do projeto. No modo assistido, entrar no
`WorkDir` antes do primeiro comando e manter esse diretorio durante toda a
sessao. Nunca gravar WorkDir versionado sem `.gitignore`.

## Dois modos de execucao

| Modo | Quando | Como |
|---|---|---|
| **Scriptado** (default para run repetido) | lote, CI, "so roda e me da o resultado" | [`assets/run-probat-playwright.ps1`](assets/run-probat-playwright.ps1) — S0-S6 num comando, cronometrado por estagio |
| **Assistido** | tela nova, run que falhou, depuracao, primeira vez num ambiente | o playbook S0-S6 abaixo, o agente lendo o estado e decidindo em anomalia |

```powershell
# run completo (runner do perfil)
./run-probat-playwright.ps1 -ProfilePath <WorkDir>/run.profile.json
# so ate o paramDlg (confere parametros e sai limpo pelo Cancelar)
./run-probat-playwright.ps1 -StartProg U_runTestCompras -CancelAtParamDlg
# suite especifica
./run-probat-playwright.ps1 -StartProg U_runTestCompras -Suite compras_ultforn
```

O script le o `run.profile.json`, ajusta o ambiente da startup quando o perfil
traz `environment`, digita o programa por locator de role, espera paramDlg OU
veredito OU erro TLPP num unico `run-code` primeiro pelo `paramboxSec` e — se
nada aparecer — grava evidencia e segue ate o `runSec`, faz o checkpoint
pre-Confirmar (screenshot + `ariaSnapshot()` com gate de `emp`/`fil` contra o
perfil), aguarda o run mudo, captura o XML pelo canal disco validando
`</testsuites>` e fecha sempre.

**Medido em 21/08/2026** (WebApp local, playwright-cli 0.1.11): run E2E
`U_runTestBranding` (108 testes) em **27,8s** com appserver quente (38,3s frio);
deteccao do paramDlg em **~3s**; overhead de browser ~6s — o resto e Protheus.

## Fluxo assistido (maquina de estados)

```
S0 abrir sessao browser        S3 dialogo de parametros: checkpoint + Confirmar
S1 navegar ate a tela inicial  S4 aguardar o run (tela MUDA -> waitFor)
S2 digitar o programa inicial  S5 capturar o resultado (canal disco / aba XML)
                               S6 reportar + fechar sessao
```

### S0 — abrir sessao

No modo assistido, execute todos os comandos da `playwright-cli` a partir do
`<WorkDir>`. Em PowerShell, use `Push-Location <WorkDir>` antes de abrir a
sessao e `Pop-Location` somente depois de fecha-la. O `playwright-cli` cria
snapshots implicitos em `.playwright-cli/` relativo ao diretorio atual.

Anotar o horario de inicio do run (usado no S5 para filtrar o XML):
PowerShell `$runStart = Get-Date`; bash `RUN_START=$(date -Iseconds)`.

```bash
playwright-cli -s=probat open "<webappUrl>"     # retorna normal, ja navegado
playwright-cli -s=probat resize 1600 900
playwright-cli -s=probat snapshot               # confirma a startup por TEXTO
```

`headless: false` no perfil -> acrescentar `--headed` no `open` (e o que o
script faz; o modo vale para a sessao inteira). ⚠️ **A validar:** `--headed`
nao esta na lista de flags documentadas do `open`, e o run de 21/08/2026 correu
headless — a perna headed do script nunca foi exercitada. Se a CLI reclamar da
flag, conferir `playwright-cli open --help` na versao instalada e ajustar
(algumas versoes abrem janela por default e nem precisam da flag).

O `open` da playwright-cli **retorna** em shell nao-interativa e ja imprime
`Page URL` + `Page Title` — nao precisa de `open` desanexado nem de poll de
`get url` (isso era gotcha do agent-browser, ver
[`references/agent-browser-fallback.md`](references/agent-browser-fallback.md)).
Se o `Page URL` nao for a `<webappUrl>`, parar (regra #4).

Ler o snapshot (nao screenshot). Esperado: o textbox "Programa Inicial" + botao
`Ok` (tela HTML). Snapshot vazio, so `<canvas>`, ou nao carregou em
`startupSec` -> screenshot de diagnostico
(`playwright-cli -s=probat screenshot --filename=<WorkDir>/shots/s1-inicial.png`)
+ Troubleshooting.

### S1/S2 — tela inicial: digitar o programa

> **Pre-flight (antes de digitar):** confirmar que `probat-harness.json` existe e
> que `env.emp`/`env.fil` nao estao vazios. (Validar que esses valores batem com
> o ambiente REAL do `webappUrl` — ex.: contra a SM0 — esta fora de escopo desta
> skill; ver "O gate nao valida o ambiente" na `webapp-probat-suite-setup`.) Sem
> marcador ou com `env.emp`/`env.fil` vazios, abortar e mandar rodar o Gate de
> ambiente da `webapp-probat-suite-setup` — o erro so apareceria depois do run
> inteiro, como thread morta sem veredito.

No WebApp 10.x a tela de startup e **HTML real** (validado no CCM: combobox +
textbox "Programa Inicial", combobox "Ambiente no servidor", botao Ok), entao
locators de role funcionam direto:

```bash
# ambiente (so quando o perfil declara 'environment')
playwright-cli -s=probat select "getByRole('group', { name: 'Ambiente no servidor' }).getByRole('combobox')" "<environment>"
# programa inicial
playwright-cli -s=probat fill "getByRole('group', { name: 'Programa Inicial' }).getByRole('textbox')" "<startProg>"
playwright-cli -s=probat click "getByRole('button', { name: 'Ok', exact: true })"
```

Alternativa por ref, quando o locator nao casar: `snapshot` -> pegar o `eN` do
textbox -> `fill eN "<startProg>"`. Refs valem so ate o proximo snapshot
(regra #3).

**O combo "Ambiente no servidor" vem com o default do SERVIDOR**, que nem sempre
e o do teste — no ambiente errado o runner nao existe e o S3 espera calado ate o
deadline. Depois de ajustar, CONFERIR com
`eval "el => el.value" "getByRole('group', { name: 'Ambiente no servidor' }).getByRole('textbox')"`;
valor diferente do pedido = abortar (e o que o script faz com o `ENVFAIL`). Se o
`select` falhar (o campo nem sempre e um `<select>`), cair para `fill` no
textbox do mesmo grupo.

Conferir o programa digitado por `eval "el => el.value" eN` (texto, sem print).
O campo lembra o ultimo programa digitado (prefill em runs repetidos).

**Snapshot vazio ou so `<canvas>`** (versao antiga do WebApp, startup dentro do
canvas): cair para o modo canvas — clique por coordenada lido do screenshot +
teclado; ver [`references/browser-run-reference.md`](references/browser-run-reference.md).

Depois do `Ok`, aguardar o paramDlg num unico `run-code` que corre as tres
hipoteses em paralelo:

```js
// s3-wait.js — paramDlg OU veredito direto (runner input-less) OU erro TLPP
async page => {
  const t = PARAMBOX_MS;
  const errRe = /InterFunctionCall|ERR0032|does not exist|cannot find function|nao existe/;
  try {
    return await Promise.any([
      page.getByRole('button', { name: 'Confirmar', exact: true }).waitFor({ timeout: t }).then(() => 'PARAMDLG'),
      page.getByText('Resultado do run').first().waitFor({ timeout: t }).then(() => 'VERDICT'),
      page.getByText(errRe).first().waitFor({ timeout: t }).then(() => 'TLPPERROR'),
    ]);
  } catch { return 'TIMEOUT'; }
}
```

```bash
playwright-cli -s=probat --raw run-code --filename=s3-wait.js
```

- `PARAMDLG` -> S3. Medido: ~3s (21/08/2026).
- `VERDICT` -> runner sem dialogo de parametros; pular direto para o S5.
- `TLPPERROR` -> parar e mostrar (regra #4).
- `TIMEOUT` -> **duas pernas de proposito**: gravar evidencia
  (`screenshot --filename=<WorkDir>/shots/s3-parambox-timeout.png` +
  `snapshot --filename=<WorkDir>/shots/s3-parambox-timeout.yml`), AVISAR, e
  repetir o mesmo `run-code` com `t = runSec - paramboxSec` — runner input-less
  legitimamente demora o run todo ate pintar o veredito. Sem a perna curta, um
  erro de startup de 90s vira 10 min de tela muda. Segundo `TIMEOUT` = anomalia
  (regra #4).

### S3 — dialogo de parametros (u_paramDlg)

Esperado: janela **"Testes ProBat - <area>"** com os campos da area (texto +
combo `Suite`) JA PREENCHIDOS com a ultima config salva pelo harness (JSON
`probat_<area>_cfg.json`), e botoes **Confirmar** / **Cancelar** no rodape.

1. Ler os valores atuais por TEXTO — `snapshot` traz os campos com papel e
   VALUE inline; para um campo especifico, `eval "el => el.value" eN`. Comparar
   com os desejados (perfil `params` + pedido do usuario no chat; pedido vence).
   Sem screenshot aqui.
2. **Tudo igual** -> pular direto para o checkpoint (passo 4).
3. **Diferente** -> editar cada campo alvo:

   ```bash
   playwright-cli -s=probat fill eN "<valor>"
   playwright-cli -s=probat select eM "<suite>"     # combo Suite
   ```

   Se o `fill` nao pegar no canvas, focar o campo e editar por teclado:
   `click eN`, `press Control+a`, `type "<valor>"`, `press Tab`.
   > ⚠️ **Depois de mexer no combo, o PRIMEIRO clique em `Confirmar` e
   > engolido.** Ele apenas commita a selecao do combo no canvas; o dialogo
   > continua aberto. Medido em 09/09/2026: `apos1oClique=aberto`,
   > `apos2oClique=FECHOU`. **Clicar em laco ate o botao sumir** — a ausencia do
   > botao e o unico sinal de que o AdvPL recebeu o evento. Um clique so, seguido
   > do `waitFor` do veredito, produz um TIMEOUT MUDO que parece travamento da
   > rotina em teste: custou um diagnostico errado de 25 minutos.

4. **Checkpoint pre-Confirmar (OBRIGATORIO — regra #1).** Este e o UNICO
   screenshot garantido do run: parametro errado roda teste errado em silencio,
   e o print tambem pega dialog de erro inesperado.

   ```bash
   playwright-cli -s=probat snapshot --filename=<WorkDir>/shots/s3-checkpoint.yml
   playwright-cli -s=probat screenshot --filename=<WorkDir>/shots/s3-paramdlg.png
   ```

   **Gate de `emp`/`fil`:** conferir no aria snapshot que os campos `Empresa` e
   da filial mostram exatamente o valor da precedencia (perfil > marcador). O
   snapshot do `u_paramDlg` traz cada campo como `- text: <rotulo>` seguido do
   proprio controle (`- textbox: "01"`; no combobox, o textbox que ecoa a
   opcao). O valor de um rotulo e o do controle logo abaixo dele: nunca o de um
   textbox mais adiante, porque um campo vazio emprestaria o valor do seguinte e
   `Empresa`/`Filial` trocadas passariam. O rotulo casa inteiro e depende do
   runner: `Filial Trab` no `U_runTestCompras` (que tem tambem um campo `Filial`
   de parametro da suite, que nao e o gate) e `Filial` nos demais
   (`U_runTestUtils`, `U_runTestApprovers`). Havendo o rotulo `Filial Trab`, e
   ele que vale, mesmo sem controle logo abaixo: nesse caso o gate reprova e
   nao cai para `Filial`.
   Nao bateu = **parar**, nao corrigir no escuro. Conferir tambem os demais
   campos contra o passo 1.
5. Confirmar clicando no botao:

   ```bash
   playwright-cli -s=probat click "getByRole('button', { name: 'Confirmar', exact: true })"
   ```

   NAO usar Enter: em Get do Protheus, Enter navega ao proximo campo.

Usuario pediu para cancelar -> `click "getByRole('button', { name: 'Cancelar', exact: true })"`
(o runner sai limpo). Dialogo sumiu sem confirmacao -> abortar (S6) e reportar.

*(Harness antigo com ParamBox: mesma mecanica — a janela e a ParamBox de 6
campos e o botao e `Ok`.)*

### S4 — aguardar o run (event-driven)

O fim do run e o EVENTO "dialog de veredito `ProBat - Resultado do run`". Um
`run-code` so, sem poll, sem screenshot no caminho feliz:

```js
// s4-wait.js
async page => {
  const t = RUN_MS;
  const errRe = /InterFunctionCall|ERR0032|does not exist|cannot find function/;
  try {
    return await Promise.race([
      page.getByText('Resultado do run').first().waitFor({ timeout: t }).then(() => 'VERDICT'),
      page.getByText(errRe).first().waitFor({ timeout: t }).then(() => 'TLPPERROR'),
    ]);
  } catch { return 'TIMEOUT'; }
}
```

`VERDICT` -> S5. **`TLPPERROR`** (erro TLPP — ex.: `__CUSERID`, que derruba a
thread -> `ERR0032`) ou **`TIMEOUT`** = anomalia: screenshot
(`<WorkDir>/shots/s4-anomalia.png`) + parar (regra #4).

> ⚠️ **Entre o Confirmar e o veredito a tela fica MUDA — isso e o normal, nao
> anomalia.** Desde 12/08/2026 o harness desliga a janela de progresso "ProBat -
> Executando testes" (`lProgWin := .F.` no `u_runProbatSuites`): o `FWMsgRun`
> crasha no proprio `END` e mata a thread depois do run, levando junto a tela de
> veredito. Nao esperar essa janela, nao tratar a ausencia dela como falha, e
> **nao encurtar o `runSec` por "nao aparecer nada"** — o unico evento de fim e o
> veredito. (Harness anterior a essa data: a janela aparece e a espera e igual.)

**Harness antigo (sem tela de veredito):** o veredito nunca aparece -> detectar
"tela estatica" comparando dois `snapshot --filename=` seguidos (arvore
texto, barato); sem mudanca em 2 checagens = run terminou.

### S5 — capturar o resultado

**Canal disco (preferido — `xmlExportDir` preenchido, appserver local):**
localizar o XML stampado mais recente com mtime posterior ao inicio do run
(anotado no S0) e ler direto.

> ⚠️ **Em run grande o canal disco e o UNICO completo.** A aba XML da tela de
> veredito e uma **previa de ~60KB** (teto de 65.535 bytes do tipo `character` do
> AdvPL — ver `webapp-probat-suite-setup`), entao qualquer run acima disso perde
> a cauda pelo canal tela. Um run de 445 testes gera ~220KB de XML. Se
> `xmlExportDir` estiver vazio e o run for grande, **preencha-o** em vez de
> confiar no snapshot.

```powershell
# Windows (PowerShell)
Get-ChildItem "<xmlExportDir>" -Filter *.xml | Where-Object { $_.LastWriteTime -gt $runStart } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
```

```bash
# macOS/Linux
ls -t "<xmlExportDir>"/*.xml | head -1   # conferir mtime > inicio do run
```

Nenhum XML novo -> Troubleshooting. **Ler o arquivo ANTES de fechar a dialog de
resultado:** com o harness v2, o `Fechar` com o checkbox `Manter XML no
servidor` desmarcado (default) apaga o XML do servidor.

**Canal tela (`xmlExportDir` vazio + run pequeno, ou como confirmacao):** o
runner com o harness atual (asset `probatShowResults.tlpp` v2 da
`webapp-probat-suite-setup`) termina exibindo a dialog `ProBat - Resultado do
run` — tela de VEREDITO: topo com a chave do run + APROVADO/REPROVADO, abas
`Resumo`/`Testes`/`XML` e rodape com checkbox `Manter XML no servidor`, botao
`Copiar XML` e `Fechar`. Os controles tem overlay de acessibilidade DOM, entao
o TMultiGet da aba XML vira um textbox legivel:

```bash
# guardar o veredito (chave + APROVADO/REPROVADO + indicadores)
playwright-cli -s=probat snapshot --filename=<WorkDir>/shots/s5-veredito.yml
# abrir a aba XML — exact:true OBRIGATORIO (regra #3)
playwright-cli -s=probat click "getByRole('button', { name: 'XML', exact: true })"
# ler o conteudo do campo
playwright-cli -s=probat --raw eval "el => el.value" "getByRole('textbox')"
```

**Decodificar antes de salvar.** A saida de `--raw` pode vir JSON-encoded
(comeca com `"`, com `\n` e `\"` escapados) — redirecionar direto para `.xml`
grava o texto escapado, e ai o `<?xml` do inicio nem casa. Regra: se comeca com
`"`, passar por `ConvertFrom-Json` (PowerShell) / `jq -r .` (bash) antes de
gravar em `<WorkDir>/results/<key>.xml`. E a mesma funcao `DecodeRaw` do
[script](assets/run-probat-playwright.ps1). Havendo mais de um textbox na tela,
pegar o ref pelo `snapshot` e usar `eval "el => el.value" eN`.

Sem clipboard, sem disco, sem OCR — funciona headed E headless (validado
14/07/2026 no CCM pelo mesmo overlay). A playwright-cli nao tem comando de
clipboard; a rota do botao `Copiar XML` fica so no fallback agent-browser e nao
e necessaria.

> ⚠️ **Este canal entrega uma PREVIA de ~60KB, nao o documento.** O limite e do
> tipo `character` do AdvPL (65.535 bytes), do lado do Protheus — nao ha opcao de
> CLI que contorne. **Sempre valide o que capturou** antes de reportar: o texto
> tem de comecar com `<?xml`, terminar em `</testsuites>`, e a contagem de
> `<testcase>` tem de bater com o `tests=` do `<testsuites>` raiz. Nao bateu =
> previa cortada -> ir ao canal disco. O harness >= 1.6.0 avisa na propria tela
> ("XML incompleto") e **auto-marca `Manter XML no servidor`** quando corta,
> justamente para o arquivo integro sobreviver ao `Fechar`. **Nunca reporte
> resultado de run grande a partir do snapshot** — as suites do fim do run sao as
> que somem. Um capturado de ~410 bytes comecando por "Chave do run" e o Resumo:
> o clique caiu no `Copiar XML` por falta de `exact: true`.

**ATENCAO — exclusao ao fechar (default):** com o checkbox `Manter XML no
servidor` DESMARCADO (default), clicar `Fechar` APAGA o XML carimbado (e o
irmao `_warning`) do servidor. Consequencias: (a) capture o XML ANTES de fechar
a dialog; (b) o canal disco deixa de existir depois do `Fechar` — se a
estrategia depende do arquivo no servidor,
`click "getByRole('checkbox', { name: 'Manter XML no servidor' })"` antes.
Headless real (JOB, sem tela) nunca apaga. Excecao: quando a previa foi cortada,
o harness >= 1.6.0 ja sobe com o checkbox MARCADO — nao o desmarque, e a unica
copia integra.

A tela abre tambem em browser headless (`IsBlind()` e falso — a sessao WebApp
tem interface); so JOB puro suprime a dialog. Harness ANTIGO (runner sem
`u_showResults`): nao havera tela — usar o canal disco; se `xmlExportDir`
tambem estiver vazio, reportar o fim do run e orientar a atualizar o harness
(`webapp-probat-suite-setup`).

### S6 — reportar e fechar

Sempre fechar a sessao (mesmo apos erro):

```bash
playwright-cli -s=probat close
```

Relatorio no chat, a partir do XML capturado:
- total / passed / failed / errors por suite (`<testsuite>` do XML);
- cada assert falho com a mensagem;
- caminho do XML e `runParameters` usados (bloco `<runParameters>` do stamp);
- oferecer abrir o `probat-viewer.html` da `webapp-probat-suite-setup` via
  `file://` para inspecao visual.

## Troubleshooting

| Sintoma | Causa provavel | Fix |
|---|---|---|
| "Programa nao existe" ao iniciar | fonte nao compilado no RPO | compilar com `webapp-advpls-compile` |
| Run morre logo apos o start, sem nenhum `<testcase>`; console acusa erro de dicionario | `RpcSetEnv` com empresa que nao existe neste ambiente — tipico de harness portado com o `Default cEmp` do projeto de origem | conferir `env.emp`/`env.fil` do `probat-harness.json` contra a SM0 do ambiente; corrigir marcador + runner + `cfgDefault` (Gate de ambiente da `webapp-probat-suite-setup`) e **recompilar** |
| Conexao recusada / pagina nao carrega | appserver/WebApp fora do ar, porta errada | subir o appserver, conferir `webappUrl` |
| Dialogo de parametros nao abre | runner chamado com args, ou `IsBlind()` verdadeiro no ambiente | chamar `U_runTest<Area>` sem args, ambiente com interface |
| Clicou em `Confirmar` e o paramDlg continua na tela; o run nunca comeca e o `waitFor` do veredito estoura como timeout | depois de um `selectOption`/`select` no combo, o primeiro clique so commita a selecao no canvas | clicar ate `getByRole("button", {name:"Confirmar"}).count() === 0`; nunca clicar uma vez e ir para o `waitFor` (ja tratado no `run-probat-playwright.ps1`) |
| Suite reprova em ~4s com falha de CLASSE e "Error log" vazio, nas fixtures que chamam `RpcSetEnv` | licenca do AppServer esgotada — runs em sequencia nao devolvem a conexao na hora | conferir a DURACAO (run real leva dezenas de segundos); esperar as conexoes voltarem e repetir; nao ler como defeito do codigo em teste |
| Erro `Len()` no `MSDIALOG:END` ao fim do run | helper `probatRunSuites` antigo (End dentro do bInit) | atualizar o asset da `webapp-probat-suite-setup` (fix TTimer de 14/07/2026) e recompilar |
| Digitacao nao aparece no campo | foco nao estava no campo (canvas) | clicar no campo e re-digitar; se o `fill` por locator nao pegar, `click` + `press Control+a` + `type` |
| Run nao termina em `runSec` | suites longas / Sleeps do runner | aumentar `runSec` no perfil; conferir console do appserver |
| `waitFor` estoura o deadline (S3 ou S4) | dialog nao abriu / run travou / rotulo do controle mudou | screenshot + `snapshot --filename=` de diagnostico + regra #4; conferir o rotulo usado no locator (`Confirmar`, `Resultado do run`) contra o snapshot |
| Run crasha ao FIM (pos-run): `variable does not exist __CUSERID` -> `cannot find function ERRORDIALOG` -> `ERR0032` (conexao interrompida) | o `ProtheusTheme` e um SINGLETON criado por quem primeiro instancia um `MsApp` / abre uma `MsDialog`, e o construtor le `__cUserId`. A variavel existe no INICIO da thread do WebApp e **some ao longo do run do ProBat**. Em runner input-less a 1a dialog e a do veredito, ja depois do run -> a thread cai e a sessao morre | **abrir o env ANTES do run** (`RpcSetEnv` antes do `u_runProbatSuites`, `RpcClearEnv` depois do veredito), para o tema ser criado enquanto `__cUserId` ainda existe — template `assets/common/runTestArea.tlpp` da `webapp-probat-suite-setup` >= 1.6.0. ⚠️ **NAO** basta envolver so o `u_showResults`: com o `RpcSetEnv` DEPOIS do run ele estoura dentro do proprio `RpcSetEnv` (em `MsApp:New`), e sem `RpcSetEnv` nenhum estoura no `Activate` do veredito — as duas ordens verificadas em 31/07/2026. Runner COM dialogo de parametros nao sofre: o `u_paramDlg` ja cria o tema antes do run. Recompilar, `close` e reabrir a sessao |
| XML capturado pelo canal tela vem cortado (nao termina em `</testsuites>`; menos `<testcase>` do que o `tests=` do raiz) | a aba XML entrega uma **previa de ~60KB** — teto de 65.535 bytes do tipo `character` do AdvPL, do lado do Protheus | usar o canal disco (`xmlExportDir`); o harness >= 1.6.0 auto-marca `Manter XML no servidor` nesse caso, entao o arquivo integro sobrevive ao `Fechar` — le-lo de la |
| Captura da aba XML devolve ~410 bytes com o RESUMO (`Chave do run...`) em vez do XML | locator por nome sem `exact`: `getByRole('button', { name: 'XML' })` casa por substring com o botao **"Copiar XML"** do rodape — clica nele, a aba nao troca e nenhum erro aparece | `{ name: 'XML', exact: true }` (regra #3); a validacao de integridade do S5 (`<?xml` + `</testsuites>` + `<testcase>` == `tests=`) e o que pega isso |
| Tela de veredito nao aparece; run termina limpo e sem erro | fonte do harness editado mas **nao compilado** — o `advpls cli` compila so o que esta no `program=` do perfil, entao o RPO segue com o helper antigo (ex.: stamp legado que ignora os `_part*.xml` -> caminho vazio -> nada a exibir) | recompilar TODOS os fontes do harness alterados e repetir o run; pista: o numero de linha do erro no console nao bate com o fonte atual |
| XML nao aparece no `xmlExportDir` | export path do appserver.ini difere | conferir o path; o runner stampa com timestamp (ver `webapp-probat-suite-setup`) |
| S3 estoura sem paramDlg nem veredito, e a tela mostra a startup ou outro modulo | o combo "Ambiente no servidor" ficou no default do servidor, nao no ambiente do teste | declarar `environment` no perfil; conferir o valor com `eval "el => el.value"` antes do `Ok` (o script aborta com `ENVFAIL`) |
| WebApp abre "Falha ao conectar com o WebAgent!" depois do Ok | o ambiente exige o TOTVS WebAgent instalado e rodando na maquina que dirige o browser; perfil de browser limpo (o default da playwright-cli, que sobe em memoria) sempre bate no gate | instalar/subir o WebAgent — nao ha bypass, "Mais opcoes" so oferece outros instaladores. Perfil persistente (`open --persistent`) so ajudaria se o gate fosse de estado do browser, o que nao e o caso |
| Cliques param de funcionar depois do run; um painel escuro cobre a tela | pos-run o websocket morre e o "reconnector" do WebApp intercepta os cliques | capturar o que faltar ANTES de fechar; para continuar, `close` e reabrir do S0 |
| Saida de `--raw run-code` vem numa linha so, com `\n` e `\"` escapados | `--raw` devolve a string JSON-encoded | decodificar (`ConvertFrom-Json` no PowerShell, `jq -r .` no bash) antes de qualquer regex |
| Script/automacao acusa erro que nao existe | `-match 'Error'` do PowerShell casa com o `Console: 0 errors` da propria saida da CLI | checar `### Error` com `-cmatch` |
| `click eN` reclama de elemento inexistente logo depois de um snapshot que o mostrava | refs `eN` sao reatribuidos a cada snapshot/acao | re-`snapshot` imediatamente antes do clique, ou usar locator (`getByRole(...)`) — regra #3 |
| Comandos da CLI dando timeout | dialog JS pendente no browser | `playwright-cli -s=probat dialog-accept` / `dialog-dismiss` |
| Tela congelada / websocket caiu | sessao WebApp expirou | `close` e reabrir do S0 |

## Referencia detalhada

Tecnica de canvas (clique por coordenada, teclado), tabela de telas, timing,
canal tela (dialog de veredito) e operacao da playwright-cli:
[`references/browser-run-reference.md`](references/browser-run-reference.md).

Playbook legado com a `agent-browser` CLI (fallback, para quando a
playwright-cli nao estiver disponivel):
[`references/agent-browser-fallback.md`](references/agent-browser-fallback.md).

## Assets

- **`assets/run.profile.json.template`** — template do perfil; copiar para
  `<WorkDir>/run.profile.json` e ajustar com o usuario (secao Perfil).
- **`assets/run-probat-playwright.ps1`** — modo scriptado: S0-S6 num comando,
  com cronometro por estagio e evidencias em `<WorkDir>/shots/`.
