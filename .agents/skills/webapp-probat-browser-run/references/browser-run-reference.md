# Browser Run — referencia detalhada

Complemento do [SKILL.md](../SKILL.md): tecnica de canvas, telas em detalhe,
timing, canal tela (dialog de veredito) e operacao da `playwright-cli`.

## O canvas e o overlay de acessibilidade

O WebApp Protheus e um cliente de terminal grafico: o appserver envia desenhos
via websocket e a pagina rasteriza tudo num unico `<canvas>`. Seletores CSS nao
alcancam a UI desenhada, e o `innerText` da pagina nao contem nada do que esta
na tela.

O que salva o playbook e o **overlay de acessibilidade DOM**: o WebApp publica
os controles interativos (botoes, abas, checkbox, campos de texto) e os titulos
das janelas como nos acessiveis. Consequencias praticas:

- `snapshot` (arvore de acessibilidade) mostra os controles com papel, nome,
  ref `eN` e o VALUE dos campos;
- locators de role (`getByRole`, `getByText`) casam nesses nos — inclusive nos
  TITULOS das janelas, o que torna `waitFor` viavel para detectar dialogo;
- eventos de teclado/mouse no canvas SAO entregues ao appserver.

O que o overlay NAO cobre: o desenho em si (cores, layout, textos puramente
pintados). Para isso, screenshot — e por isso o checkpoint pre-Confirmar do S3
continua exigindo print.

**Excecao util:** a TELA INICIAL (startup, campo "Programa Inicial") e HTML real
fora do canvas nas versoes 10.x — locators funcionam sem depender do overlay.

**Deteccao de tela — o que funciona e o que NAO:**

| Tecnica | Vale? | Nota |
|---|---|---|
| `snapshot` (controles como `eN` + papel + value) | ✔ | botoes/abas/textboxes viram refs; textbox mostra o VALUE inline |
| `snapshot --filename=<f>` | ✔ | grava a arvore em disco: evidencia do checkpoint e base de diff |
| `eval "el => el.value" eN` | ✔ | valor de um campo, sem print |
| `run-code` + `getByRole(...).waitFor()` | ✔ | espera event-driven; e o mecanismo dos S3/S4 |
| `run-code` + `getByText('Resultado do run').waitFor()` | ✔ | **o titulo da janela canvas casa** pelo overlay (validado 21/08/2026) |
| `getByRole(..., { name })` sem `exact` | ✘ | casa por SUBSTRING: `{ name: 'XML' }` pega o botao "Copiar XML" |
| refs `eN` guardados entre comandos | ✘ | sao reatribuidos a cada snapshot/acao — re-snapshot ou locator |
| `Start-Sleep`/`sleep` entre estados | ✘ | ou estoura cedo, ou joga tempo fora; usar `waitFor` |

## Espera event-driven com `run-code`

O padrao do playbook e um `run-code` que corre as hipoteses em paralelo e
devolve a primeira. `Promise.any` quando qualquer uma serve; `Promise.race`
quando so ha dois desfechos.

```js
async page => {
  const t = 30000;
  try {
    return await Promise.any([
      page.getByRole('button', { name: 'Confirmar', exact: true }).waitFor({ timeout: t }).then(() => 'PARAMDLG'),
      page.getByText('Resultado do run').first().waitFor({ timeout: t }).then(() => 'VERDICT'),
      page.getByText(/ERR0032|does not exist/).first().waitFor({ timeout: t }).then(() => 'TLPPERROR'),
    ]);
  } catch { return 'TIMEOUT'; }
}
```

```bash
playwright-cli -s=probat --raw run-code --filename=wait.js
```

Notas de operacao:

- `--filename=` e mais confiavel que passar o codigo inline: o quoting de
  PowerShell e de bash morde arrow functions e chaves.
- A saida de `--raw` vem **JSON-encoded numa linha** (`\n`, `\"` escapados).
  Decodificar antes de qualquer regex: `ConvertFrom-Json` (PowerShell),
  `jq -r .` (bash).
- `Promise.any` engole a rejeicao individual; o `catch` externo so dispara
  quando TODAS falharam — que e exatamente o caso do `TIMEOUT`.
- Todo `waitFor` recebe o deadline do perfil. Deadline sem hit = anomalia, nao
  motivo para tentar de novo mais alto sem olhar a tela.

## Tecnica: locator, ref e coordenada (nessa ordem)

1. **Locator** — robusto a viewport, zoom e re-render. Obrigatorio dentro de
   `run-code`. A CLI aceita locator como alvo direto:

   ```bash
   playwright-cli -s=probat click "getByRole('button', { name: 'Confirmar', exact: true })"
   playwright-cli -s=probat fill "getByRole('group', { name: 'Programa Inicial' }).getByRole('textbox')" "U_runTestCompras"
   ```

2. **Ref `eN`** — vindo do snapshot IMEDIATAMENTE anterior. Serve quando o
   rotulo do controle e ambiguo ou nao existe:

   ```bash
   playwright-cli -s=probat snapshot
   playwright-cli -s=probat fill e12 "0101"
   ```

   Os refs mudam a cada snapshot/acao — nunca reutilizar um `eN` de duas
   telas atras.

3. **Coordenada** — FALLBACK, so quando o overlay nao expoe o controle
   (versao antiga do WebApp com a propria startup dentro do canvas):

   ```bash
   playwright-cli -s=probat mousemove <x> <y>
   playwright-cli -s=probat mousedown
   playwright-cli -s=probat mouseup
   ```

   Coordenadas saem do ULTIMO screenshot lido. Com `resize 1600 900` (sem
   fator de escala) o screenshot sai 1600x900 e o pixel da imagem equivale 1:1
   a coordenada de mouse. Mirar o CENTRO do alvo; apos QUALQUER clique por
   coordenada, novo screenshot antes do proximo passo.

## Tecnica: teclado no canvas

```bash
playwright-cli -s=probat press Control+a   # seleciona o conteudo do Get
playwright-cli -s=probat type "VALOR"
playwright-cli -s=probat press Tab          # proximo campo
playwright-cli -s=probat press Escape       # fecha dialog (cancelar)
```

- `type` digita no foco atual (o que o canvas repassa ao Get ativo).
- Enter em Get do Protheus NAVEGA ao proximo campo — nunca usar Enter como
  "OK" de dialog; confirmar sempre clicando o botao.
- Ctrl+A pode nao selecionar em campos nao-texto (combo, check). Nos Gets do
  dialogo de parametros do runner funciona.
- `fill` ja limpa o campo antes de escrever; a sequencia
  `click` + `Control+a` + `type` so e necessaria quando o `fill` nao pega.

## Telas do fluxo (o que procurar)

| Tela | Como reconhecer | Acao |
|---|---|---|
| Startup do WebApp | campo "Programa Inicial" (ou "Initial Program") + botao Ok — tela HTML/DOM: `snapshot` retorna refs, `getByRole('group', { name: 'Programa Inicial' })` casa | S2: digitar `<startProg>` |
| Dialogo de parametros | janela `Testes ProBat - <area>`, campos da area + combo Suite, botoes **Confirmar/Cancelar** (harness antigo: ParamBox com Ok) | S3: conferir/preencher + Confirmar |
| Run em andamento | **nenhuma tela** — o run e mudo (janela de progresso desligada no harness desde 12/08/2026; harness antigo: dialog `ProBat - Executando testes` com "Rodando <suite> (n/N)...") | S4: `waitFor` no veredito; ausencia de tela **nao** e anomalia |
| Tela de veredito | dialog `ProBat - Resultado do run`: chave + APROVADO/REPROVADO, abas Resumo/Testes/XML, rodape com checkbox + "Copiar XML" + "Fechar" | S5 canal tela |
| Dialog de erro TLPP | janela de erro com stack/mensagem (ex.: "variable does not exist") | PARAR: mostrar ao usuario |
| "Programa nao existe" | dialog de erro logo apos o S2 | fonte nao compilado -> `webapp-advpls-compile` |
| Painel escuro cobrindo a tela pos-run | "reconnector" do WebApp — o websocket morreu no fim do run e ele intercepta cliques | capturar antes de fechar; para continuar, `close` e reabrir do S0 |

## Captura do XML (canal tela)

> ⚠️ **O canal tela entrega no maximo ~60KB.** A aba XML e o `Copiar XML` sao
> uma **previa**, nao o documento: o tipo `character` do AdvPL para em 65.535
> bytes, e o corte acontece do lado do Protheus — nenhuma opcao da CLI muda
> isso. Para run grande (um run de 445 testes gera ~220KB) use o **canal disco**
> (`xmlExportDir`); o canal tela serve para run pequeno ou como confirmacao.

1. **Guardar o veredito inteiro em texto** (chave, APROVADO/REPROVADO,
   indicadores do Resumo) — util no relatorio mesmo quando o XML vier do disco:

   ```bash
   playwright-cli -s=probat snapshot --filename=<WorkDir>/shots/s5-veredito.yml
   ```

2. **Abrir a aba XML e ler o campo.** O `exact: true` nao e detalhe:
   `{ name: 'XML' }` casa por substring com o botao **"Copiar XML"** do rodape,
   clica nele sem erro nenhum, a aba nao troca e a captura devolve o Resumo
   (~410 bytes comecando por "Chave do run").

   ```bash
   playwright-cli -s=probat click "getByRole('button', { name: 'XML', exact: true })"
   playwright-cli -s=probat --raw eval "el => el.value" "getByRole('textbox')"
   ```

   Havendo mais de um textbox na tela, pegar o ref pelo `snapshot` e usar
   `eval "el => el.value" eN`.

   **Decodificar antes de gravar:** a saida de `--raw` pode vir JSON-encoded
   (comeca com `"`, `\n` e `\"` escapados). Redirecionar direto para `.xml`
   grava o texto escapado e a validacao `<?xml` falha por motivo errado. Se
   comeca com `"`, passar por `ConvertFrom-Json` / `jq -r .` — e o que a funcao
   `DecodeRaw` do [script](../assets/run-probat-playwright.ps1) faz.

3. **Validar sempre — e nao basta o inicio:** o texto tem de **comecar** com
   `<?xml`, **terminar** em `</testsuites>` e ter tantos `<testcase>` quanto o
   `tests=` declarado no `<testsuites>` raiz. Comeco certo + fim faltando =
   previa cortada; nao reportar esse XML como resultado do run, ir ao canal
   disco. O harness >= 1.6.0 sinaliza na propria tela ("XML incompleto") e
   auto-marca `Manter XML no servidor` para o arquivo integro sobreviver ao
   `Fechar`.

A `playwright-cli` nao tem comando de clipboard, e nao precisa: o canal acima
le o mesmo conteudo que o botao `Copiar XML` copiaria, e funciona headed E
headless. A rota via clipboard existe so no
[fallback agent-browser](agent-browser-fallback.md).

## Timing

- O `open` da `playwright-cli` **retorna** em shell nao-interativa e ja imprime
  `Page URL` + `Page Title`. Neste WebApp a carga inicial leva ~30-40s (por
  isso `startupSec` do perfil e ~40); nao envolver o `open` num `timeout` curto.
- Depois da carga inicial o websocket fica sempre ativo — nao existe
  "networkidle" util no meio do fluxo. Toda transicao seguinte e por `waitFor`
  num controle/titulo especifico.
- O dialogo de parametros abre ~5-10s apos o Ok do startup (boot da thread +
  carga do RPO). Medido com `waitFor` no botao `Confirmar`: **~3s**
  (21/08/2026, playwright-cli 0.1.11) — contra ~11s do antigo poll de snapshot
  do fluxo agent-browser, que so olhava a cada 2-3s.
- O fim do run e o EVENTO "dialog `ProBat - Resultado do run`". `waitFor` com
  deadline `runSec`, correndo em paralelo com o `waitFor` do regex de erro
  TLPP (thread caida).
- Runner tem Sleeps internos (~2s entre suites; sem discovery desde
  14/07/2026) alem do tempo dos testes; `runSec` default 300 cobre suites
  pequenas. Suites de integracao com ExecAuto podem precisar de bem mais.
  Esse tempo e o PISO do wall-clock — otimizar aqui e no harness
  (`webapp-probat-suite-setup`), nao no wrapper browser.
- E2E medido (21/08/2026): `U_runTestBranding`, 108 testes — **27,8s** com
  appserver quente, 38,3s frio; overhead de browser ~6s.
- Deteccao de "tela estatica" (harness antigo, fim do run sem tela de
  veredito): gravar dois `snapshot --filename=` seguidos e comparar;
  sem mudanca em 2 checagens = run terminou.

## Canal tela: a dialog `ProBat - Resultado do run` (tela de veredito v2)

O harness atual da `webapp-probat-suite-setup` (asset `probatShowResults.tlpp`
v2, 2026-07-14) encerra o run chamando `u_showResults`, que abre uma `MsDialog`
com:

- titulo fixo **`ProBat - Resultado do run`** (o alvo do `waitFor` do S4 —
  inalterado entre v1 e v2);
- topo fixo: `TSay` grande com a chave do run + **APROVADO** (verde) /
  **REPROVADO** (vermelho) / **RESULTADO INDISPONIVEL** (cinza), e uma linha
  de contexto (data/hora, duracao, nº de suites);
- **abas `TFolder`**: `Resumo` (indicadores; e a aba ATIVA por default),
  `Testes` (todos os casos `[OK]`/`[FALHA]`, com as falhas repetidas num bloco
  no TOPO — util quando so da para ler o comeco da aba), `XML` (**previa** de
  ~60KB do arquivo, rotulada como tal quando corta);
- rodape fixo: checkbox **`Manter XML no servidor`** (desmarcado por default,
  mas **auto-MARCADO** quando a previa foi cortada), botao **`Copiar XML`** e
  botao `Fechar`.

**Mudanca critica vs v1:** o `TMultiGet` visivel por default contem o RESUMO,
nao o XML — capturar sem trocar de aba pega o veredito e FALHA a validacao
`<?xml`. Trocar para a aba `XML` com `exact: true`.

Fluxo do agente ao reconhecer a dialog:

1. `snapshot --filename=<WorkDir>/shots/s5-veredito.yml` — o veredito
   inteiro em texto.
2. `click "getByRole('button', { name: 'XML', exact: true })"`.
3. `--raw eval "el => el.value" "getByRole('textbox')"`, **decodificado** se
   vier JSON-encoded -> deve comecar com `<?xml` **e terminar em
   `</testsuites>`**. Terminou no meio de uma tag = previa cortada -> canal
   disco.
4. Salvar em `<WorkDir>/results/<key>.xml`.
5. **Decidir a retencao ANTES de fechar:** `Fechar` com o checkbox desmarcado
   (default) APAGA o XML carimbado (+ irmao `_warning`) do servidor. Se a
   estrategia precisa do arquivo em disco, clicar
   `getByRole('checkbox', { name: 'Manter XML no servidor' })` primeiro — e se
   ele ja veio marcado, NAO desmarque: a previa foi cortada e o arquivo e a
   unica copia completa.
6. Fechar a dialog: `click "getByRole('button', { name: 'Fechar', exact: true })"`.

Notas:
- A dialog abre TAMBEM em browser headless: `IsBlind()` e falso numa sessao
  WebApp (ha interface). So JOB puro (sem interface) suprime a tela — nesse
  caso `u_showResults` apenas loga o caminho e **nunca apaga o XML** (headless
  preserva o artefato para captura via disco).
- O espelho local (`u_mirrorResults`/`localXmlDir`) foi REMOVIDO do harness;
  nao ha mais TSay de status de espelho na dialog.
- Harness antigo (runner sem `u_showResults`, ou com a tela v1 de XML cru): a
  dialog nao existe ou o TMultiGet inicial e o proprio XML; detectar pela
  presenca das abas no snapshot.

## Operacao da playwright-cli

- Diretorio de trabalho: execute todos os comandos a partir do `<WorkDir>`.
  A CLI grava snapshots automaticos em `.playwright-cli/` relativo ao `cwd`.
  Em PowerShell, use `Push-Location <WorkDir>` antes de `open` e `Pop-Location`
  somente depois de `close`, para nao criar essa pasta na raiz do projeto.
- Sessao dedicada: SEMPRE `-s=probat` (nao conflita com outras automacoes do
  agente) e `close` no final — inclusive em abort. `playwright-cli list` mostra
  as sessoes vivas; `close-all` derruba todas.
- Headed/headless: `--headed` no `open` quando o perfil pede janela. O default
  variou entre versoes da CLI — confirmar no primeiro run do ambiente.
- Perfil de browser: o default sobe em memoria (nao persiste nada entre
  sessoes). `open --persistent` / `--profile=<dir>` existem, mas nao ajudam no
  gate do TOTVS WebAgent, que e um requisito da MAQUINA, nao do browser.
- Evidencias: `screenshot --filename=<WorkDir>/shots/<nome>.png` e
  `snapshot --filename=<WorkDir>/shots/<nome>.yml`, sempre com caminho
  explicito (a pasta e gitignorada junto com o WorkDir).
- Dialogs JS do BROWSER (nao do Protheus) bloqueiam comandos; se tudo comecar a
  dar timeout: `dialog-accept` / `dialog-dismiss`.
- Diagnostico do lado do browser: `console` (mensagens) e `network`
  (requisicoes) ajudam quando a tela nao carrega ou o websocket cai.
- Automacao em PowerShell: `-match 'Error'` casa com o `Console: 0 errors` da
  propria saida da CLI — checar `### Error` com `-cmatch`.

## Limitacoes conhecidas

- Leitura automatica do resultado exige harness com `u_showResults` encadeado
  (captura pela aba XML) OU `xmlExportDir` acessivel lido ANTES de fechar a
  dialog (runner antigo + appserver remoto = so reporta o fim do run).
- **Run acima de ~60KB de XML nao e capturavel pelo canal tela** — o teto e do
  tipo `character` do AdvPL (65.535 bytes), do lado do Protheus. Nessa faixa (a
  partir de ~120 testes, conforme o detalhamento das mensagens) o
  `xmlExportDir` deixa de ser preferencia e vira requisito; appserver remoto
  sem acesso a pasta = so da para reportar o Resumo e as falhas que a tela
  mostra, nao o XML do run.
- Ambiente que exige o TOTVS WebAgent bloqueia o run logo apos o Ok da startup,
  e nao ha bypass pelo browser — o agente tem de estar instalado e rodando na
  maquina que dirige a sessao.
- Nao cobre login com usuario/senha (ambiente-alvo nao tem; padrao cofre da
  `webapp-advpls-compile` se aparecer).
- Parametros de URL do WebApp para pular a tela de startup: nao usado; fica
  como investigacao futura de otimizacao.
