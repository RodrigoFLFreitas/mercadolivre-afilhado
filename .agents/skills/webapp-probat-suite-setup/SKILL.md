---
name: webapp-probat-suite-setup
description: 'Bootstrap and run a portable ProBat test harness in any AdvPL/TLPP (Protheus) project, plus the probat-viewer. Covers the per-area runner (run/export/stamp via u_runProbatSuites), the env-free generic param dialog (u_paramDlg, ParamBox drop-in), cross-thread JSON config, XML stamping with <runParameters>, post-run results delivery (MsDialog copiavel + download no probat-viewer), fixture templates, and the standalone probat-viewer.html. Inclui o gate de ambiente: empresa/filial so entram em fonte apos confirmacao do usuario, registrada em probat-harness.json. Use when a user says "ProBat", "rodar testes TLPP", "runner ProBat", "infra de teste TLPP", "bootstrap teste Protheus", "configurar testes num projeto Protheus novo", "carimbar XML ProBat", or "probat-viewer". For writing the fixtures/asserts themselves, see the webapp-probat-testing skill.'
license: MIT
metadata:
  domain: Protheus
  maintainer: Customizacoes ADVPL/TLPP
  author: Vinicius Barbosa
  version: '1.8.2'
  category: Testing
  source: 'https://github.com/totvs/tlpp-probat-samples (official TOTVS samples) + TDN PROBAT'
---

# ProBat Suite Setup — Harness portavel + probat-viewer

## Overview

Esta skill empacota a **infra completa de testes ProBat** de forma portavel: o runner por area (pipeline `u_runProbatSuites`: run, export, stamp — sem tela de progresso, ver o gotcha do `FWMsgRun`), o dialogo de parametros generico sem env (`u_paramDlg`, drop-in do ParamBox), o helper de stamp/inject de `<runParameters>` no XML, o helper de config cross-thread via JSON, os templates de fixture prontos para parametrizacao, e o **probat-viewer v2.3.0** para visualizacao off-line dos resultados. O foco e **harness** — como montar, conectar e rodar a infra em qualquer projeto AdvPL/TLPP Protheus — e nao como escrever asserts ou fixtures (isso e responsabilidade da skill irma `webapp-probat-testing`). Todos os templates sao ASCII-only (CP-1252 safe) e usam placeholders parametrizaveis, de modo que o mesmo conjunto de arquivos serve tanto neste projeto quanto em um projeto Protheus zerado.

## Relacao com as skills irmas

| Skill | Responsabilidade |
|---|---|
| **`webapp-probat-suite-setup`** (esta) | Harness, runner, config cross-thread, stamp/export, viewer, portabilidade |
| **[`webapp-probat-testing`](../webapp-probat-testing/SKILL.md)** | Authoring: fixtures `@TestFixture`/`@Test`, API completa de asserts, lifecycle setup/teardown, exemplos de testes de integracao |
| **[`webapp-probat-browser-run`](../webapp-probat-browser-run/SKILL.md)** | Execucao: dirige o WebApp no browser (playwright-cli), digita o runner, preenche a ParamBox e captura o XML |

Nao e repetida aqui a tabela de asserts nem o ciclo de lifecycle — carregue `webapp-probat-testing` quando precisar escrever ou revisar fixtures.

## Quando usar

| Situacao | Usar esta skill |
|---|---|
| Criar a infra de testes em um projeto Protheus novo | Sim — bootstrap completo |
| Adicionar um runner para uma nova area (`<area>`) | Sim — copiar e parametrizar o template de runner |
| Carimbar XML com `<runParameters>` e visualizar no viewer | Sim — stamp + probat-viewer |
| Portar o harness para outro projeto Protheus | Sim — assets portaveis prontos |
| Escrever uma nova fixture ou escolher o assert correto | Nao — usar `webapp-probat-testing` |

## Gate de ambiente (bloqueante)

**Nenhum valor de empresa/filial entra em fonte do harness sem confirmacao do
usuario para ESTE projeto.** O gate vale para toda acao desta skill que **gere,
edite ou dispare** um runner — bootstrap, area nova, port de outro projeto, ou
um pedido de "roda os testes". Nao e passo de bootstrap: e pre-condicao.

O estado fica em `<test-root>/probat-harness.json` (asset
`assets/common/probat-harness.json.template`), commitado junto com o projeto:

```json
{
  "contract": "probat-harness/1",
  "testRoot": "server/test",
  "env": { "emp": "01", "fil": "0101" },
  "author": "Vinicius M. Barbosa",
  "confirmedAt": "2026-08-14"
}
```

O marcador e fonte de verdade **do agente**, nao e lido em runtime: nenhum fonte
TLPP passa a ler o arquivo, o `cfgDefault` continua sendo a fonte unica em AdvPL.
O marcador governa o que o agente tem permissao de escrever nos templates.

**Algoritmo:**

1. Procurar `probat-harness.json` no projeto (glob `**/probat-harness.json`).
2. **Achou** -> usar `env.emp` / `env.fil`. Nao perguntar. O marcador responde
   tambem os outros dois inputs do passo 0, quando preenchidos: `testRoot` e a
   pasta de teste (passo 0(a) — nao re-perguntar onde fica; areas novas nascem
   em `<testRoot>/<area>/`) e `author` e o nome do header ProtheusDOC
   (passo 0(c)).
   - `contract` diferente de `probat-harness/1` -> **parar** e pedir orientacao;
     nao assumir compatibilidade.
   - `env.emp` ou `env.fil` vazios -> tratar como "nao achou" (passo 3).
   - `testRoot` vazio ou divergente do lugar onde o proprio marcador esta ->
     **o disco vence**: o marcador vive dentro da pasta de teste, entao a
     localizacao real e a verdade e o campo esta desatualizado; corrigir o campo
     e seguir. `testRoot` e registro, nao localizador — o marcador se acha por
     glob.
   - `author` vazio -> perguntar so o autor (passo 0(c)) e gravar no marcador.
   - Mais de um marcador no projeto -> perguntar qual vale; nao escolher sozinho.
3. **Nao achou** -> varrer `runTest*.tlpp` e `*TestConfig.tlpp` do projeto por
   `Default cEmp :=`, `Default cFil :=` e `cfgDefault`:
   - **achou valores** -> mostrar valor + `arquivo:linha` e perguntar, deixando
     explicito de onde provavelmente vieram:
     > "Achei `emp=99` / `fil=01` em `server/test/nta/runTestNta.tlpp:33`. Esses
     > valores costumam vir junto quando o harness e portado de outro projeto.
     > Qual empresa/filial deste ambiente devo usar?"
   - **nao achou** -> perguntar do zero. **Sem sugerir par default** (nem
     `99`/`01`, nem os exemplos desta skill).
4. Com a resposta: gravar o marcador **antes** de gerar ou editar qualquer fonte.
5. Propagar para os **tres** pontos que carregam os valores:
   `assets/common/runTestArea.tlpp` (`Default cEmp`/`cFil`),
   `assets/area/areaTestConfig.tlpp` (`cfgDefault`) e `assets/area/test_target.tlpp`
   (`#define _EMP_`/`_FIL_`). Este ultimo e o **mais perigoso** dos tres: e
   fallback SILENCIOSO da fixture — quando o JSON de config esta ausente ou
   vazio, `test.<area>.u_<area>TestCfg("emp", _EMP_)` cai no valor chumbado no
   `#define` sem nenhum aviso. (`assets/area/runTestArea.tlpp` NAO entra nesta
   lista: nao tem placeholder `<emp>`/`<fil>` — ele **consome** os valores que
   chegam do `u_paramDlg` ou do config helper, nao os chumba.) Se o projeto ja
   tinha runner ou fixture com valor divergente do confirmado, **corrigir
   todos** — o marcador e a fonte unica — e avisar o que mudou.

**Proibido:** gerar runner, compilar ou disparar run sem marcador presente;
escrever `<emp>`/`<fil>` a partir de exemplo desta skill.

**O gate nao valida o ambiente.** Ele garante que um humano escolheu o valor,
nao que a empresa existe no AppServer — conferir contra a SM0 continua sendo do
usuario (ver o gotcha do `RpcSetEnv` abaixo).

### Red flags

| Pensamento | Realidade |
|---|---|
| "O projeto ja tem harness, entao ja esta configurado" | Harness portado traz o emp/fil do projeto de ORIGEM. Sem marcador, ninguem confirmou nada |
| "`99`/`01` e o padrao TOTVS" | Nao e padrao de nada — e o valor do ambiente de quem escreveu o exemplo |
| "O exemplo da skill usa `99`, uso tambem" | Os exemplos sao ilustrativos; copiar valor de exemplo para fonte compilado e o bug |
| "Pergunto depois, primeiro gero os arquivos" | O valor entra em tres arquivos; gerar antes de perguntar cria o retrabalho que o gate evita |
| "O usuario nao respondeu, uso o que estava la" | Sem resposta, o gate nao abre. Parar e perguntar de novo |

## Bootstrap "novo projeto"

Checklist operacional para montar a infra do zero em qualquer projeto AdvPL/TLPP:

**Passo 0 — Coletar do usuario antes de criar qualquer arquivo:**

- **(a) Local da pasta de teste (`<test-root>`):** com marcador presente, o valor vem de `testRoot` — nao perguntar de novo. Sem marcador: perguntar onde criar a estrutura. Default: `test/` na raiz do projeto. Aceitar caminho alternativo se o usuario informar (ex.: `server/test/`, convencao deste repo). Nao assumir `server/` automaticamente.
- **(b) Empresa (`<emp>`) e Filial (`<fil>`):** rodar o **[Gate de ambiente](#gate-de-ambiente-bloqueante)** — perguntar, gravar `<test-root>/probat-harness.json` (copia de `assets/common/probat-harness.json.template`) e so entao gerar fonte. Sem marcador gravado, nao gerar o runner.
- **(c) Autor (`<author>`):** nome para o header ProtheusDOC; gravar tambem no marcador para nao re-perguntar.

1. Criar `<test-root>/common/`, `<test-root>/<area>/`, `<test-root>/tools/` e `<test-root>/tools/files/`; criar `<test-root>/tools/files/.gitignore` com o conteudo `*.xml` (os XMLs de run vivem no workspace, mas nunca sao commitados).
2. Copiar `assets/common/probatStampResults.tlpp`, `assets/common/probatParseXml.tlpp`, `assets/common/probatShowResults.tlpp`, `assets/common/probatRunSuites.tlpp` e `assets/common/probatParamDlg.tlpp` para `<test-root>/common/` (quase intactos — so substituir `<author>`; o showResults depende do parseXml).
3. Escolher o runner conforme a area precisa de inputs:
   - **Sem inputs** (fixture de funcao pura): `assets/common/runTestArea.tlpp` → `<test-root>/common/runTest<Area>.tlpp`
   - **Com inputs em runtime** (ExecAuto, rotinas com env): `assets/area/runTestArea.tlpp` → `<test-root>/<area>/runTest<Area>.tlpp` — o input usa `test.common.u_paramDlg` (dialogo generico, **nao** ParamBox)
4. Quando houver inputs em runtime, copiar `assets/area/areaTestConfig.tlpp` → `<test-root>/<area>/<area>TestConfig.tlpp`.
5. Adicionar a primeira fixture:
   - Com env: `assets/area/test_target.tlpp` → `<test-root>/<area>/test_<target>.tlpp`
   - Sem env: `assets/common/test_pure.tlpp` → `<test-root>/common/test_<target>.tlpp`
6. Substituir todos os placeholders nos arquivos copiados:
   - `<area>` — namespace e pasta de teste (ex.: `compras`)
   - `<mod>` — modulo Protheus (ex.: `COM`)
   - `<emp>` / `<fil>` — empresa/filial coletados no passo 0
   - `<author>` — nome para o header ProtheusDOC
   - `<target>` — funcao ou classe sob teste (ex.: `pcNecessidades`)
   - `<target-ns>` — namespace qualificado do simbolo sob teste (ex.: `portalaprovacao.u_pcNecessidades`)
7. Garantir os includes no topo de cada fonte: `tlpp-core.th`, `totvs.ch`, `tlpp-probat.th`; runners com SQL adicionam `topconn.ch`. O RPO deve conter os fontes compilados.
8. Rodar via SmartClient ("Programa inicial": `U_runTest<Area>`), console TDS, ou pelo browser (WebApp) com a skill [`webapp-probat-browser-run`](../webapp-probat-browser-run/SKILL.md).
9. Abrir `assets/tools/probat-viewer.html` via `file://` no browser e carregar o XML carimbado (arquivo, drag & drop, ou colagem via botao "Colar XML"/Ctrl+V); "Baixar XML" salva o run como arquivo.

> Para detalhes de parametrizacao de cada template, ver [`references/harness-reference.md`](references/harness-reference.md).

## Fluxo do runner

Cadeia canonica do runner completo (com inputs):

```
test.common.u_paramDlg(aDefs, cTitle, @aRet)   // dialogo generico, SEM env — abre imediato (guardado por IsBlind())
  -> u_<area>TestCfgSet(jCfg)                  // grava o JSON inteiro com MemoWrite
  -> cNew := test.common.u_runProbatSuites("<AREA>", aRun, jCfg, lTela)
       // pipeline compartilhado: module check -> por suite: run (SILENCIOSO -
       // janela de progresso desligada, ver gotcha FWMsgRun)
       // + export com chave propria (<cKey>-S<n>) + espera adaptativa + rename do
       // parcial <cKey>_part<NN>.xml -> stamp (agrega os parciais num XML unico
       // via u_mergeProbatXml + injeta <runParameters>)
  -> u_showResults(cNew, lTela)                // MsDialog de VEREDITO (abas Resumo/Testes/XML + "Copiar XML"); lTela = !IsBlind() capturado no inicio
```

**Por que u_paramDlg e nao ParamBox:** `ParamBox` chama `xFilial()` internamente e
exige `RpcSetEnv` **antes** de abrir (~5s de carga de dicionarios na frente do
usuario; sem env falha com `variable does not exist CFILANT`). O `u_paramDlg`
aceita o mesmo array de definicao (tipos 1 e 2) e nao depende de env — o input
abre imediato e o env fica a cargo dos fixtures (ou do runner, apos a
confirmacao, se ele precisar de DB p/ validacao). **Sem `discovery()` manual:**
ambientes com descoberta automatica rejeitam a chamada ("cannot be called in
this discovery mode"); o `u_runProbatSuites` ja nao chama.

## Config cross-thread

ProBat executa cada fixture em **outra thread** — um `Private` atribuido no runner e invisivel ao teste. Regras:

- Config de runtime (emp, fil, branch, produto, fornecedor, solicitacao, etc.) passa por **arquivo JSON** gravado com `MemoWrite` e lido com `MemoRead`.
- O helper `<area>TestConfig.tlpp` expoe `u_<area>TestCfgSet(jCfg)` (grava o objeto JSON inteiro) e `u_<area>TestCfg(cChave[, cDefault])` (le um valor por chave, com default opcional).
- Defaults centrais ficam em `cfgDefault` no helper; os valores de `<emp>` e `<fil>` em `cfgDefault` vem de `env.emp`/`env.fil` do `probat-harness.json` (ver [Gate de ambiente](#gate-de-ambiente-bloqueante)) — nunca de exemplo, nunca de outro projeto.
- Nunca usar `Private` para passar config entre runner e fixture; nunca commitar valores de emp/fil hardcoded sem que o usuario tenha confirmado.
- (O espelho local `localXmlDir` foi removido — a entrega do XML e por telinha copiavel + download no probat-viewer; ver "Entrega pos-run".)

## Gotchas (cada um quebra o run)

- ⚠️ **`RpcSetEnv` com empresa inexistente mata o run ANTES do primeiro teste.** O check de dicionario aborta e a thread cai sem emitir nenhum `<testcase>` — o sintoma parece harness quebrado ("o runner nao faz nada"), nao erro de configuracao. Origem tipica: harness **portado** de outro projeto, com o `Default cEmp` do ambiente de origem (observado em 14/08/2026: runner nascido com `"99"` num ambiente que usa `01`). Diagnostico: comparar `env.emp`/`env.fil` do `probat-harness.json` com as empresas realmente cadastradas no ambiente (SM0) e confirmar com o usuario — nunca deduzir do fonte. Prevencao: [Gate de ambiente](#gate-de-ambiente-bloqueante).
- Asserts sao bare functions, **actual primeiro**: `assertEquals(actual, expected[, desc])`; nunca `::assertEquals`.
- Todo `@Test` **`Return .T.`** (bare `Return` -> "Invalid method return").
- **Sem `==` na string de descricao** de `@Test`/assert (usar "igual"/"vs").
- **Qualificar namespaces** de `test.*` (ex. `portalaprovacao.u_pcX(...)`, `Classe():new()`).
- `oRest`/response paths e `Static Function` privada nao unit-testaveis -> `assertOK("SKIP: ...")` + testar simbolo publico.
- Negative credential: **usuario inexistente** (nao senha errada — `avKey()` trunca).
- Campos **Memo (M)**: `SELECT R_E_C_N_O_`, ler por recno; ao gravar nao `PadR`.
- ExecAuto/rotina automatica: registros **sacrificiais**; modulo em `@OneTimeSetUp` (`RpcSetEnv(...,"<mod>")`), fecha em `@OneTimeTearDown` (`RpcClearEnv()`).
- Export do ProBat tem **nome fixo** (appserver.ini) -> runs sobrescrevem -> `stampResults` renomeia com timestamp.
- Export do engine **trunca a ~64KB** (0x10000, corte mid-atributo; totais do raiz saem certos) em runs multi-suite grandes -> o pipeline exporta **por suite** (chave `-S<n>`, parciais `_part<NN>.xml`) e o stamp **agrega em streaming** (`mergeToFile` + `FWFileWriter`). Nunca voltar ao export unico do run inteiro.
- ⚠️ **O teto de ~64KB e do tipo `character` do AdvPL (65.535 bytes), nao so do engine.** Vale para `MemoRead`, `MemoWrite`, `FullRead` e qualquer `cVar += ...`. Em run grande: ler XML com **`u_scanProbatXmlFile`** (streaming) e gravar com **`FWFileWriter`** (`Create()` -> N x `Write()` -> `Close()`). Concatenar o documento inteiro numa string corta a cauda **em silencio** e deixa os totais do raiz certos — o arquivo parece integro e nao esta (cabecalho 445, corpo 127). Sintoma no veredito: lista de Testes que para no meio com o Resumo correto.
- ⚠️ **O teto vale para o PARCIAL tambem — streaming nas duas pontas** (13/08/2026). Um parcial e UMA suite e o export emite um `<testcase>` por **ASSERT** (~500 bytes), entao acima de ~120 asserts ele passa dos 65.535 bytes. Ler o parcial com `MemoRead` no merge reproduz o bug identico (cotacao: raiz `1131`, corpo `552`). `mergeToFile` le o raiz com `readRootTag` e repassa o corpo com `copyBody`, ambos `FWFileReader`. **Nunca dimensionar o parcial por "suite", e sim por asserts.**
- ⚠️ **`FWMsgRun` crasha no PROPRIO `END` e derruba a thread DEPOIS do run — a janela de progresso nasce desligada (`lProgWin := .F.`).** Pilha: `ODLGSVG:END` -> `"argument error in function Len()"` em `TiraPilha`. O pipeline roda inteiro e carimba o XML, mas a thread cai **antes** do veredito: os testes passam, o XML sai, e o usuario ve o runner morrer sem resultado. Observado em dois ambientes distintos — WebApp (`GetRemoteType() == 5`) sob a lib 20251003, e cliente **nao-5** na build 7.00.240223P-20260211 — ou seja **nao e especifico de tipo de cliente nem de lib**, por isso o bypass vale SEMPRE e o run e **silencioso** entre o input e o veredito (custo aceito). O caminho interativo continua no fonte: vire `lProgWin := .T.` numa linha quando o framework corrigir. O defeito e do `FWMsgRun`, **nao** do `MsDialog` — a tela de veredito pinta normal. `GetRemoteType()` SEMPRE argless: a variante por referencia (`@cRef`) derruba a thread do runner.
- **Depois de editar qualquer fonte do harness, recompile TODOS os que voce mexeu.** O `advpls cli` compila apenas o que esta no `program=` do perfil; um helper esquecido deixa o RPO rodando a versao ANTIGA e o sintoma nao parece de compilacao (ex.: stamp legado ignorando os `_part*.xml` -> caminho vazio -> runner termina sem tela de veredito). Diagnostico rapido: o numero de linha na mensagem de erro nao bate com o fonte atual.

## runParameters (o jeito atual)

O mecanismo atual (entregue em commit `c625422`, spec `2026-06-24-probat-runparams-xml-design.md`) injeta os parametros do run diretamente no XML exportado:

- `u_buildRunParamsXml(jParams)` — constroi o bloco `<runParameters>` (um filho por chave do JSON, valor XML-escapado, nome sanitizado).
- `u_injectRunParams(cXmlPath, cBlock)` — insere o bloco antes do ultimo `</testsuites>` no arquivo.
- `u_mergeProbatXml(aXml, cKey)` — agrega os XML parciais por suite num documento unico (totais do raiz somados, corpos concatenados, chaves custom `-S<n>` normalizadas p/ a chave do run); pura e testavel.
- `u_stampResults(cKey, , jCfg)` — carimba com timestamp **e** injeta `<runParameters>` quando `jCfg` e informado; com parciais `_part*.xml` presentes, agrega antes (caminho padrao do pipeline) e apaga os parciais; sem parciais, renomeia o export unico (legado).

O probat-viewer parseia `<runParameters>` (desde a v2.1) e exibe como chips de contexto, secao expandida e campo de busca. Isso permite rastrear exatamente quais parametros (emp, fil, branch, supplier, etc.) produziram cada resultado sem abrir o fonte.

## Entrega pos-run (telinha copiavel + download no viewer)

Ao fim do run, o dev recebe o XML carimbado sem precisar localizar o arquivo na
pasta do servidor (`protheus_data`/`system`):

- **Tela de veredito** — `u_showResults(cNew, lTela)` abre uma `MsDialog` com:
  topo fixo (chave do run + status **APROVADO/REPROVADO** colorido; data/hora,
  duracao e nº de suites), **abas `TFolder`** — *Resumo* (indicadores em paridade
  com o probat-viewer, incl. taxa de aprovacao), *Testes* (todos os casos com
  `[OK]`/`[FALHA]` + detalhe, **com as falhas repetidas num bloco no topo**) e
  *XML* — e rodape fixo com checkbox **"Manter XML no servidor"**, botao
  **"Copiar XML"** (`CopyToClipBoard` -> clipboard do browser) e "Fechar". Cola
  no probat-viewer ("Colar XML" / Ctrl+V) e la baixa como arquivo ("Baixar XML").
- ⚠️ **A aba *XML* (e o "Copiar XML") e uma PREVIA de ~60KB, nao o documento.**
  Limite inerente ao teto de 65.535 bytes do tipo `character` — nenhum controle
  contorna. A aba *Testes* sai completa em qualquer tamanho (`u_scanProbatXmlFile`
  le em streaming), mas **em run grande o XML integral so existe no arquivo do
  servidor**. Quando a previa e cortada a tela rotula isso e **marca "Manter XML
  no servidor" sozinha**, para o "Fechar" nao apagar a unica copia integra.
  Automacao/CI: pegue o arquivo, nao a aba.
- **Aviso de XML incompleto:** se o corpo tem menos `<testcase>` do que o raiz
  declara, o cabecalho pinta em vermelho e o Resumo mostra "Casos no XML" ao lado
  de "Testes". Duas causas possiveis, o aviso nao distingue: (a) truncagem real;
  (b) **suite abortada no nivel de classe** — o engine conta os testes declarados
  no raiz e emite 1 `<testcase>` de erro. Antes de suspeitar de truncagem, some os
  `tests=` de cada `<testsuite>`: se batem com o corpo, e uma fixture morta.
- **Exclusao ao fechar (default):** com o checkbox **desmarcado** (default), o
  "Fechar" apaga o XML carimbado (+ irmao `_warning`) do servidor — evita acumulo.
  Marcar o checkbox mantem o arquivo. **Headless nunca apaga** (o XML e o unico
  artefato do browser-run/CI). Automacao: capture o XML ANTES de fechar a dialog.
- **Contrato de env (runner input-less) — env ANTES do run, nao em volta da tela:**
  o `ProtheusTheme` e um **singleton** criado por quem primeiro instancia um
  `MsApp` / abre uma `MsDialog` na thread, e o construtor le `__cUserId`. Essa
  variavel existe no INICIO da thread do WebApp e **some ao longo do run do
  ProBat**. Runner com dialogo de parametros ja resolveu de graca (o `u_paramDlg`
  abre uma `MsDialog` antes do run e deixa o tema em cache); runner
  **input-less** deve chamar `RpcSetEnv` **antes** do `u_runProbatSuites` e
  `RpcClearEnv` depois do veredito, gateado por `lTela` (template
  `assets/common/runTestArea.tlpp`).
  ⚠️ **Envolver so o `u_showResults` NAO resolve** — as duas ordens foram
  verificadas: com `RpcSetEnv` DEPOIS do run ele estoura dentro do proprio
  `RpcSetEnv` (em `MsApp:New` -> `FWEnabNewAlert`); sem `RpcSetEnv` nenhum,
  estoura no `Activate` do veredito. Nos dois casos `ERRORDIALOG` esta ausente e
  o `ERR0032` **mata a sessao**. So use o env-depois-do-run em runner que abre
  dialogo de parametros. (Se as fixtures da area abrirem env propria, feche o
  env do runner antes do run.)
- **Gate `lTela`, NAO `IsBlind()`:** o `RpcSetEnv` (e o ProBat) poem a
  thread do "Programa inicial" em blind permanente; gatear por `IsBlind()` pularia
  a tela. O runner captura `Local lTela := !IsBlind()` **antes** do `RpcSetEnv` e
  passa. Widget `MsDialog` (TDialog, pinta em blind) — **nao `ShowLog`** (so pinta
  caret em blind nesse WebApp).
- **Headless real** (`lTela` falso): nenhuma dialog; o caminho do XML sai no log.
- **Sem download no dialog:** `CpyS2T` da fatal em thread blind ("doesn't available
  in JOB"); o download e no viewer (browser). O espelho local `u_mirrorResults` foi
  **removido**.

Nenhuma falha dessa etapa derruba o run — os testes ja rodaram.

## Visualizar (probat-viewer)

O **probat-viewer v2.3.0** e um arquivo HTML zero-dependencia que roda off-line via `file://` — sem servidor, sem NPM, sem instalacao. Abra `assets/tools/probat-viewer.html` no browser, carregue o XML carimbado por uma das tres vias — botao de carga, drag & drop, ou colagem do conteudo (botao "Colar XML" ou Ctrl+V direto na pagina) — e navegue pela arvore Run -> Suite -> Classe -> Metodo -> Assercao; o botao "Baixar XML" salva o run selecionado como arquivo .xml. Suporta tema claro/escuro, chips de `runParameters`, normalizacao de BOM/whitespace na entrada, self-test embutido (`?selftest` na URL ou `window.__probatSelfTest()` no console).

Para o contrato XML completo e o modo de uso avancado, ver [`references/viewer-reference.md`](references/viewer-reference.md) e o asset [`assets/tools/probat-viewer.html`](assets/tools/probat-viewer.html).

## Assets

Templates parametrizaveis e ferramentas incluidos nesta skill:

- **`assets/common/probatStampResults.tlpp`** — helper `u_stampResults` (agrega parciais por suite quando existem; renomeia export unico no legado) + `u_buildRunParamsXml` + `u_injectRunParams` + `u_mergeProbatXml`; a agregacao do pipeline e a `mergeToFile` (**streaming** via `FWFileWriter` — a versao em string `u_mergeProbatXml` fica para o caminho legado e para os testes puros, e **nao serve para run grande**: o teto de 65.535 do tipo `character` cortaria a cauda em silencio); porta diretamente para qualquer projeto (substituir `<author>`).
- **`assets/common/probatParseXml.tlpp`** — helpers `u_parseProbatXml(cXml) -> json` (parse do XML JUnit em resumo: contagens, chave custom, suites, duracao, cases[] e fails[]) e **`u_scanProbatXmlFile(cPath) -> json`** (mesmo resumo lendo do disco **linha a linha** via `FWFileReader`, sem estourar o teto de `character`); dependencia da tela de veredito (substituir `<author>`).
- **`assets/common/probatShowResults.tlpp`** — helper `u_showResults`: tela de veredito pos-run (`MsDialog` com topo chave+status colorido, abas `TFolder` Resumo/Testes/XML, rodape com checkbox "Manter XML no servidor" + "Copiar XML"); le o XML com `u_scanProbatXmlFile` (streaming), lista as **falhas num bloco no topo** da aba Testes, avisa em vermelho quando o corpo tem menos casos do que o raiz declara, e trata a aba XML como **previa de ~60KB** (auto-marcando "Manter XML no servidor" quando corta); apaga o XML do servidor ao fechar quando o checkbox fica desmarcado (default); gate por `lTela` (nao `IsBlind()`), pinta em blind; headless real so loga e nunca apaga. Requer `u_parseProbatXml`/`u_scanProbatXmlFile` (mesma pasta no projeto de origem) e env preparado na 1a dialog da thread (substituir `<author>`).
- **`assets/common/test_pure.tlpp`** — fixture de funcao pura (sem env/RpcSetEnv); exemplo minimo para testar helpers e utilitarios headless (substituir `<author>`, `<area>`, `<target>`, `<target-ns>`).
- **`assets/common/probatRunSuites.tlpp`** — helper `u_runProbatSuites`: pipeline compartilhado do runner (por suite: run + export com chave propria + espera adaptativa + rename do parcial; stamp com agregacao no fim — contorna o limite ~64KB do export unico do engine); sem `discovery()` manual; **janela de progresso desligada por padrao** (`lProgWin := .F.`) — o `FWMsgRun` crasha no proprio `END` e mata a thread antes do veredito, em qualquer tipo de cliente e lib (ver o gotcha), entao o pipeline roda sempre headless-style e vai direto ao veredito; `GetRemoteType()` sempre argless (a variante `@ref` derruba a thread) (substituir `<author>`).
- **`assets/common/probatParamDlg.tlpp`** — helper `u_paramDlg`: dialogo de parametros generico, drop-in do `ParamBox` (mesmo array de definicao, tipos 1 e 2) **sem dependencia de env** — o input abre imediato, sem os ~5s do `RpcSetEnv` na frente do usuario; max. 14 campos (substituir `<author>`).
- **`assets/common/runTestArea.tlpp`** — runner minimo/input-less: pipeline via `u_runProbatSuites` em modo headless (sem `FWMsgRun` — nenhuma dialog instanciou o tema da thread ainda); os testes nao precisam de env, mas a tela de veredito precisa: o template chama `RpcSetEnv` **antes** do `u_runProbatSuites` e `RpcClearEnv` depois do veredito, gateado por `lTela` (contrato `__cUserId` — envolver so o `u_showResults` NAO resolve neste template) (substituir `<area>`, `<emp>`, `<fil>`, `<author>`).
- **`assets/area/runTestArea.tlpp`** — runner completo com dialogo de parametros (`u_paramDlg`, guardado por `IsBlind()`), gravacao de jCfg e pipeline via `u_runProbatSuites`; aqui o `RpcSetEnv`/`RpcClearEnv` fica em volta do `u_showResults` (depois do run) e isso basta, porque o `u_paramDlg` ja abriu uma `MsDialog` antes do run e deixou o `ProtheusTheme` em cache — **nao copie essa ordem para um runner sem dialogo de parametros**; usar quando a area usa ExecAuto ou rotinas com modulo (substituir `<area>`, `<emp>`, `<fil>`, `<author>`).
- **`assets/area/areaTestConfig.tlpp`** — helper de config cross-thread: `u_<area>TestCfgSet`/`u_<area>TestCfg` via `MemoWrite`/`MemoRead`; defaults em `cfgDefault` (substituir `<area>`, `<emp>`, `<fil>`, `<author>`).
- **`assets/area/test_target.tlpp`** — fixture classe-estilo com env (`@OneTimeSetUp`/`@OneTimeTearDown` com `RpcSetEnv`/`RpcClearEnv`); modelo para testes de integracao. Os `#define _EMP_`/`_FIL_` do topo do arquivo sao o fallback SILENCIOSO usado quando o JSON de config esta ausente ou vazio — o ponto mais perigoso de propagacao de `<emp>`/`<fil>` (ver [Gate de ambiente](#gate-de-ambiente-bloqueante)) (substituir `<area>`, `<target>`, `<target-ns>`, `<mod>`, `<author>`, `<emp>`, `<fil>`).
- **`assets/common/probat-harness.json.template`** — marcador de setup do projeto: `contract`, `testRoot`, `env.emp`/`env.fil`, `author`, `confirmedAt`. Copiar para `<test-root>/probat-harness.json` e preencher com os valores confirmados pelo usuario ([Gate de ambiente](#gate-de-ambiente-bloqueante)); **commitado** no projeto-alvo. Lido pelo agente (e pelas skills irmas `webapp-probat-browser-run` e `webapp-probat-testing`), nunca pelo AdvPL em runtime.
- **`assets/tools/probat-viewer.html`** — probat-viewer v2.3.0 completo; copiar para `<test-root>/tools/` e abrir via `file://`.
- **`assets/tools/sample-run.xml`** — XML de exemplo com `<runParameters>` preenchido; usar para validar o viewer antes de ter um run real.

**Legenda de placeholders (aparecem dentro do conteudo dos arquivos, nunca como nomes de arquivo):**

| Placeholder | Significado |
|---|---|
| `<area>` | Nome da area de teste e namespace (ex.: `compras`) |
| `<mod>` | Modulo Protheus para `RpcSetEnv` (ex.: `COM`) |
| `<emp>` | Codigo da empresa — vem de `env.emp` do `probat-harness.json`, nunca de exemplo (ex.: `01`) |
| `<fil>` | Codigo da filial — vem de `env.fil` do `probat-harness.json`, nunca de exemplo (ex.: `0101`) |
| `<author>` | Nome para o header `@author` do ProtheusDOC |
| `<target>` | Nome curto do simbolo sob teste (ex.: `pcNecessidades`) |
| `<target-ns>` | Namespace qualificado do simbolo sob teste (ex.: `portalaprovacao.u_pcNecessidades`) |
| `<test-root>` | Caminho da pasta de teste no projeto-alvo (decisao do bootstrap, nao token de codigo) |

## Fontes oficiais

- Repositorio de exemplos: https://github.com/totvs/tlpp-probat-samples
- TDN PROBAT: https://tdn.totvs.com/display/tec/PROBAT
- TDN Asserts: https://tdn.totvs.com/display/tec/d+-+Asserts
