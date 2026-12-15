# Harness ProBat — anatomia dos templates

Este documento e a referencia tecnica aprofundada dos templates que a skill
[`webapp-probat-suite-setup`](../SKILL.md) instala. O SKILL.md cobre o checklist de
bootstrap e o fluxo do runner em alto nivel; aqui esta a anatomia arquivo a
arquivo: o que cada funcao faz, por que a ordem de chamada importa, e como os
templates se conectam entre si.

**Escopo.** Este documento descreve o *harness* — a infra de descoberta, run,
export e stamp. Para a API de asserts (`assertEquals`, `assertTrue`, `assertOK`,
etc.) e o ciclo de lifecycle (`@TestFixture`, `@Setup`, `@OneTimeSetUp`), use
[webapp-probat-testing](../../webapp-probat-testing/SKILL.md).

---

## Placeholders

Os templates usam tokens delimitados por `<` e `>` dentro do *conteudo* dos
arquivos — nunca como nome de arquivo. Ao copiar um template para o projeto
alvo, renomeie o arquivo conforme a convencao de destino e substitua todos os
tokens pelo valor real.

| Placeholder | O que representa | Exemplo |
|---|---|---|
| `<area>` | Nome curto da area de teste; vira namespace (`test.<area>`) e nome de pasta (`<test-root>/<area>/`) | `compras` |
| `<mod>` | Modulo Protheus passado ao `RpcSetEnv` (terceiro par de aspas simples `,,,"<mod>"`) | `COM` |
| `<emp>` | Codigo de empresa para `cfgDefault`; vem de `env.emp` do `probat-harness.json` (gate de ambiente), nunca do exemplo abaixo | `01` |
| `<fil>` | Codigo de filial para `cfgDefault`; vem de `env.fil` do `probat-harness.json` (gate de ambiente), nunca do exemplo abaixo | `0101` |
| `<author>` | Nome do autor para o header `@author` do `{Protheus.doc}` | `Vinicius Barbosa` |
| `<target>` | Nome curto da funcao ou classe sob teste; aparece em nomes de classe e metodo da fixture | `pcNecessidades` |
| `<target-ns>` | Namespace qualificado do simbolo sob teste, usado para chamada cross-namespace na fixture | `portalaprovacao.u_pcNecessidades` |
| `<test-root>` | Caminho da pasta de teste no projeto alvo — decisao de bootstrap, nao token de codigo. Default: `test/` na raiz do projeto. Aceitavel qualquer caminho alternativo (ex.: `server/test/`) que o usuario informe no passo 0. | `server/test` |

> **Nota sobre nomes de arquivo:** os assets usam nomes literais como stand-ins
> (`area/runTestArea.tlpp`, `area/areaTestConfig.tlpp`, `area/test_target.tlpp`).
> Ao copiar para `<test-root>`, renomeie de acordo — ex.:
> `area/runTestArea.tlpp` -> `compras/runTestCompras.tlpp`. Os tokens `<...>` no
> conteudo do arquivo sao substituidos separadamente (ver passo 6 do SKILL.md).

---

## probat-harness.json

**Localizacao no asset:** `assets/common/probat-harness.json.template`
**Destino tipico:** `<test-root>/probat-harness.json` (commitado no projeto)

Marcador de setup do projeto: registra que empresa/filial **foram confirmadas
por um humano para este projeto**. Sem ele, o gate da SKILL.md nao abre e nenhum
runner e gerado, editado ou disparado.

| Campo | Obrigatorio | Significado |
|---|---|---|
| `contract` | sim | Versao do contrato; hoje `probat-harness/1`. Valor diferente -> parar e pedir orientacao |
| `testRoot` | sim | Caminho da pasta de teste, relativo a raiz do repo (ex.: `server/test`). **Consumidor:** o passo 0(a) do bootstrap — com marcador presente o agente nao pergunta onde fica a pasta de teste, e area nova nasce em `<testRoot>/<area>/`. E **registro, nao localizador**: o marcador se acha por glob, entao quando o campo diverge do lugar onde o proprio arquivo esta, o disco vence e o campo e corrigido |
| `env.emp` | sim | Codigo de empresa confirmado; alimenta `<emp>` |
| `env.fil` | sim | Codigo de filial confirmado; alimenta `<fil>` |
| `author` | nao | Nome para o header `@author` do ProtheusDOC. **Consumidor:** o passo 0(c) — preenchido, pula a pergunta de autor; vazio, pergunta so isso e grava |
| `confirmedAt` | nao | Data da confirmacao (rastreabilidade) |

**Nao e lido em runtime.** Nenhum fonte TLPP abre este arquivo: o `cfgDefault` do
config helper continua sendo a fonte unica em AdvPL. O marcador existe para o
**agente** — ele decide o que pode ser escrito nos templates, e evita que um
harness portado carregue o emp/fil do projeto de origem para dentro do RPO.

**Propagacao (os tres pontos de `<emp>`/`<fil>`):**

| Arquivo | Simbolo |
|---|---|
| `assets/common/runTestArea.tlpp` | `Default cEmp` / `Default cFil` do `U_runTest<Area>` |
| `assets/area/areaTestConfig.tlpp` | `cfgDefault("emp")` / `cfgDefault("fil")` |
| `assets/area/test_target.tlpp` | `#define _EMP_` / `#define _FIL_`, usados em `prepara()` como `u_<area>TestCfg("emp", _EMP_)` |

O `test_target.tlpp` e o **mais perigoso** dos tres: e o fallback SILENCIOSO da
fixture. Quando o JSON de config esta ausente ou vazio, `u_<area>TestCfg`
recai no valor chumbado no `#define` sem avisar — nenhum erro, nenhum log, o
teste roda contra a empresa errada.

`assets/area/runTestArea.tlpp` **nao** e ponto de propagacao: nao tem
placeholder `<emp>`/`<fil>` no fonte (`Default cEmp := ""`, sem valor
chumbado) — ele **consome** emp/fil do dialogo de parametros (`u_paramDlg`) ou,
quando vazios, do config helper (`u_<area>TestCfg('emp')`/`('fil')`), nunca os
chumba.

Divergencia entre os tres pontos acima e o marcador e **bug**: o marcador vence
e os tres sao corrigidos juntos.

**Consumidores irmaos:** `webapp-probat-browser-run` le o marcador para preencher
`params.emp`/`params.fil` do `run.profile.json`; `webapp-probat-testing` documenta
que fixture nunca chumba emp/fil, lendo sempre pelo config helper.

---

## probatStampResults.tlpp

**Localizacao no asset:** `assets/common/probatStampResults.tlpp`
**Namespace:** `test.common`
**Destino tipico:** `<test-root>/common/probatStampResults.tlpp` (quase sem alteracoes — substituir apenas `<author>`)

### Por que existe

O ProBat exporta o XML com um nome fixo determinado pela chave `PROBAT_XML_PATH`
do `appserver.ini`. Execucoes sucessivas sobrescrevem o mesmo arquivo. Alem
disso, o export do engine **trunca o corpo a ~64KB** (0x10000, corte
mid-atributo) em runs multi-suite grandes — os totais do elemento raiz saem
corretos, mas o corpo e cortado. O helper de stamp resolve os dois problemas:
agrega os XML **parciais por suite** que o pipeline exporta (cada um abaixo do
limite) num documento unico e carimba com timestamp, preservando o historico.

### Funcoes publicas

> **Convencao de nome (TLPP):** estas funcoes sao declaradas **sem** o prefixo `u_`
> (`User Function stampResults(...)`, `buildRunParamsXml`, `injectRunParams`). O
> `User Function foo()` publica o simbolo `U_FOO`, **chamado** como `u_foo()` /
> `<namespace>.u_foo()`. Por isso este doc usa a forma de chamada `u_stampResults(...)`,
> mas no fonte a declaracao e `stampResults(...)`.

#### `u_stampResults(cKey, cDir, jParams)`

Ponto de entrada principal, chamado ao fim do run (pelo pipeline
`u_runProbatSuites` ou por runner legado logo apos `tlpp.probat.export`).

**Caminho novo — parciais por suite (padrao do pipeline):**

- **Detecta** os parciais `<cKey>_part*.xml` (excluindo `_warning`), ordenados
  por nome (`NN` zero-padded pelo pipeline: ordem lexica = ordem das suites).
- **Agrega** via `u_mergeProbatXml` (ver abaixo), **injeta** `<runParameters>`
  (quando `jParams` informado) e **grava** `<cKey>_<YYYYMMDD>-<HHMMSS>.xml`.
- Consolida os `_warning` parciais num unico `<cKey>_<TS>_warning.xml`
  (concatenacao com separador comentado) e **apaga** todos os parciais.

**Caminho legado — export unico direto (sem parciais):**

- **Busca** todos os `*.xml` no diretorio `cDir` (default: rootpath do AppServer).
- **Ordena** do mais recente para o mais antigo por data+hora de modificacao.
- **Confirma** o arquivo correto pela tag `custom="<cKey>"` dentro do conteudo XML — nao so pelo timestamp (evita colisao quando dois runners rodam em sequencia rapida).
- **Renomeia** para `<cKey>_<YYYYMMDD>-<HHMMSS>.xml`.
- Se o arquivo `_warning.xml` irmao existir, recebe o mesmo timestamp (sem injecao de params).
- Se `jParams` for informado: chama `u_buildRunParamsXml` + `u_injectRunParams`, grava o XML enriquecido com o novo nome e apaga o original; se a gravacao falhar, recai no rename simples.

Nos dois caminhos: falhas de rename/gravacao sao registradas como `WARN` em
`FWLogMsg` — nunca derrubam o run — e o **retorno** e o novo nome do arquivo,
ou `""` se nada foi carimbado.

O limite `STAMP_MAX_SCAN` (20) restringe quantos XMLs sao lidos na varredura
legada — o export recem-gravado e sempre o mais recente, entao varrer os 20
primeiros e suficiente e evita ler todo o rootpath em ambientes com muitos
arquivos.

#### `u_mergeProbatXml(aXml, cKey)`

Agrega N conteudos de XML JUnit (um por suite) num documento unico. **Pura
(sem IO), testavel.**

- Raiz do primeiro parcial preservada (declaracao `<?xml?>`, `name`, `date`,
  `time`), com os totais `tests`/`ok`/`failures`/`skipped` **somados** sobre
  todos os parciais.
- Corpos (blocos `<exec>` + `<testsuite>`) concatenados na ordem do array;
  `</testsuites>` unico no fim.
- Chaves custom parciais (`custom="<cKey>-S<n>"`) **normalizadas** para
  `custom="<cKey>"` — veredito e viewer veem uma chave unica de run.
- Parciais vazios/sem `<testsuites>` sao ignorados; nenhum valido -> `""`.

**Por que existe:** o export do engine trunca a ~64KB; exportar por suite deixa
cada parcial abaixo do limite **do engine** e a agregacao acontece fora dele.
Isso **nao** garante que um parcial caiba numa string do AdvPL — veja o aviso
abaixo.

> ⚠️ **`MemoRead`/`MemoWrite` TEM o mesmo limite.** Uma versao anterior deste
> documento afirmava o contrario, e a afirmacao errada gerou um bug real: o
> **tipo `character` do AdvPL para em 65.535 bytes**, entao montar o agregado
> numa string (`cBody += ...`) cortava a cauda em silencio assim que o run
> passava de ~64KB. O resultado era perverso: os totais do raiz sobreviviam
> (ficam nos primeiros bytes e sao reescritos por `attrSetN`), entao o arquivo
> parecia integro — cabecalho dizendo 445 testes, corpo com 127 casos. Um run
> de 445 testes ficou assim, e as falhas do fim do run nunca chegaram ao XML,
> nem para o veredito, nem para o probat-viewer, nem para CI.
>
> Por isso `stampParts` agrega em **streaming** (`mergeToFile`), escrevendo
> direto no arquivo final com `FWFileWriter` (`Create()` -> varios `Write()` ->
> `Close()`). `u_mergeProbatXml` (versao em string) segue existindo para o
> caminho legado e para os testes puros — **nao usar em run grande**.
>
> ⚠️ **O teto vale para a LEITURA do parcial tambem** (corrigido em 13/08/2026).
> A primeira versao do `mergeToFile` so aplicou o streaming na escrita e lia cada
> parcial com `MemoRead`, assumindo que "cada parcial cabe folgado numa string,
> por construcao do pipeline". **A premissa e falsa:** um parcial e UMA suite e o
> export emite um `<testcase>` por **ASSERT** (~500 bytes cada), entao uma suite
> com mais de ~120 asserts ja passa dos 65.535 bytes. O bug reapareceu identico
> ao original — raiz certo, corpo pela metade: `1131` declarados / `552` no corpo
> (cotacao), `283`/`263` (buyers), `183`/`116` (pedidos); areas pequenas
> (`83`, `37`) batiam exato, o que mascarava o problema. Hoje o passe 1 le so a
> tag do raiz (`readRootTag`) e o passe 2 repassa o corpo linha a linha
> (`copyBody`), ambos via `FWFileReader`. `stampPartWarns` idem.
>
> Regra geral do harness: **nada de `MemoRead`/`FullRead`/concatenacao para um
> XML de run inteiro _nem para um parcial de suite_.** Leitura -> `FWFileReader`
> (`u_scanProbatXmlFile` para parse); escrita -> `FWFileWriter`. O unico
> `MemoRead` que sobra no stamp e o do **caminho legado** (export unico), onde o
> proprio engine ja limita o arquivo a ~64KB.

#### `u_buildRunParamsXml(jParams)`

Constroi o bloco XML `<runParameters>` a partir de um `JsonObject`:

- Um elemento filho por chave do JSON.
- Nomes de elemento sanitizados: mantidos apenas `[A-Za-z0-9_]`, digitos iniciais removidos (`1bad` -> `bad`).
- Valores XML-escapados (`&` -> `&amp;`, `<` -> `&lt;`, `>` -> `&gt;`).
- JSON vazio ou `nil` retorna `""` (sem bloco).

#### `u_injectRunParams(cXml, cBlock)`

Insere `cBlock` imediatamente antes do ultimo `</testsuites>` no conteudo XML
passado como string. Se `cBlock` for vazio, retorna `cXml` sem alteracao. Se
`</testsuites>` nao for encontrado, anexa ao fim (fallback defensivo).

### Funcoes privadas (Static Function)

`sanitizeName` e `xmlEscape` sao `Static Function` — escopo de arquivo, nao
acessiveis de fora. Por essa razao usam comentarios inline em vez de headers
`{Protheus.doc}` (convencao do repositorio: ProtheusDOC apenas em funcoes
publicas).

---

## probatParseXml.tlpp

**Localizacao no asset:** `assets/common/probatParseXml.tlpp`
**Namespace:** `test.common`
**Destino tipico:** `<test-root>/common/probatParseXml.tlpp` (quase sem alteracoes — substituir apenas `<author>`)

`u_parseProbatXml(cXml) -> json` transforma o XML JUnit do ProBat num resumo:
`tests`/`ok`/`failures`/`skipped` (contagens do raiz), `date`/`time`, `custom`
(chave do run), `suites`, `duration` (soma dos `time=` das `<testsuite>`),
`parsed` (`.F.` p/ XML vazio/ilegivel), `cases[]` (todos os testcases:
`classname`/`method`/`ok`/`detail`) e `fails[]` (so as falhas, com `message` e
detalhe legivel "esperado [X], obtido [Y] - Descricao" extraido do
`<system-out>`). Parse por busca de tag (formato estavel do tlppCore), com a
busca de atributo ancorada em `' attr="'` — o espaco evita colisao de substring
(ex.: `name` dentro de `classname`). E dependencia da tela de veredito
(`probatShowResults.tlpp`); e puro/testavel (suite `common_parse` no projeto de
origem).

---

## probatShowResults.tlpp

**Localizacao no asset:** `assets/common/probatShowResults.tlpp`
**Namespace:** `test.common`
**Destino tipico:** `<test-root>/common/probatShowResults.tlpp` (quase sem alteracoes — substituir apenas `<author>`)

### Por que existe

O XML carimbado fica no rootpath do servidor. Sem esta tela, o dev precisa
localizar o arquivo manualmente em `protheus_data`/`system` a cada run — e nem
assim tem veredito legivel. A dialog mostra o resultado parseado (aprovado/
reprovado, indicadores, casos) e entrega o XML pronto para copiar (botao
"Copiar XML" ou aba XML + Ctrl+C) e colar no probat-viewer (botao "Colar XML"
ou Ctrl+V), que tambem baixa como arquivo (botao "Baixar XML").

### `u_showResults(cXmlPath, lTela)` — tela de veredito (v2)

- **Layout:** topo fixo `CONTROL_ALIGN_TOP` com a chave do run + status
  **APROVADO/REPROVADO/RESULTADO INDISPONIVEL** (TSay colorido: verde/vermelho/
  cinza) e linha de contexto (data/hora, duracao = soma dos `time=` das
  `<testsuite>`, nº de suites); centro com **abas `TFolder`** — *Resumo*
  (indicadores em paridade com o probat-viewer: chave, status, data/hora,
  duracao, suites, testes, passou, falhou, pulados, taxa de aprovacao %,
  arquivo), *Testes* (todos os casos `[OK]`/`[FALHA]` + detalhe da falha) e
  *XML* (conteudo cru, monoespacado); rodape fixo `CONTROL_ALIGN_BOTTOM` com
  checkbox **"Manter XML no servidor"**, "Copiar XML" (`CopyToClipBoard`) e
  "Fechar" — acoes sempre visiveis, fora das abas. Depende de
  `test.common.u_parseProbatXml` (asset proprio).
- **Exclusao ao fechar (default):** checkbox desmarcado (default) + modo
  interativo -> "Fechar" apaga o XML carimbado e o irmao `_warning` do servidor
  (log INFO so quando um `FErase` de fato rodou). Marcado -> mantem. **Headless
  nunca apaga.** Automacao que dependa do arquivo em disco deve capturar antes
  de fechar ou marcar o checkbox.
- **Checkbox por `bSetGet` com variavel ligada** (`lKeepXml`) — `oChk:lChecked`
  NAO existe na classe `TCheckBox`; o estado vive na Local closured pelos
  codeblocks.
- **Gate por `lTela`, NAO por `IsBlind()`:** o `RpcSetEnv` e o ProBat
  poem a thread do "Programa inicial" em `IsBlind()=.T.` **permanente** (nem
  `RpcClearEnv`/`SetBlind` revertem). Gatear por `IsBlind()` pularia a tela mesmo
  havendo interface. O runner captura a interatividade REAL na **entrada** da
  funcao (`Local lTela := !IsBlind()`) e passa aqui. Sem `lTela` (uso fora de
  runner) cai no `!IsBlind()` (retrocompat). `lTela` falso (headless real): so
  loga o caminho e retorna `.F.`.
- **Contrato de env (`__cUserId`) — o env vem ANTES do run em runner input-less:**
  o tema do framework (`ProtheusTheme`, via `getThemeInstance` ->
  `isDarkEnabledByUser`) e um **singleton**, criado por quem primeiro instancia um
  `MsApp` / abre uma `MsDialog` na thread; o construtor le `__cUserId`. Essa
  variavel existe no INICIO da thread do WebApp e **some ao longo do run do
  ProBat** — nao e "o ProBat cega a thread e por isso falta env", e a variavel
  sumindo. Runner com dialogo de parametros ja satisfaz de graca (o `u_paramDlg`
  abre uma `MsDialog` ANTES do run, com `__cUserId` ainda vivo, e o singleton
  sobrevive ao resto da thread); runner **input-less** abre `RpcSetEnv` antes do
  `u_runProbatSuites` e fecha com `RpcClearEnv` depois do veredito, gateado por
  `lTela`.

  > ⚠️ **Envolver apenas o `u_showResults` nao resolve no runner input-less.** As
  > duas ordens foram verificadas em 31/07/2026: com `RpcSetEnv` **depois** do run,
  > o estouro acontece dentro do proprio `RpcSetEnv` (`MsApp:New` ->
  > `FWEnabNewAlert`); **sem** `RpcSetEnv` nenhum, no `Activate` do veredito
  > (`ShortCutOk`). Nos dois casos o `ERRORDIALOG` esta ausente e o `ERR0032`
  > derruba a sessao do WebApp. Uma versao anterior deste documento recomendava o
  > wrap — a recomendacao estava errada para esse formato de runner.
- **Widget: `MsDialog`, NAO `ShowLog`.** Em thread blind nesse WebApp o `ShowLog`
  so pinta um caret; `MsDialog` (TDialog) pinta normal.
- Sem conteudo (arquivo ausente/ilegivel): cabecalho "RESULTADO INDISPONIVEL" +
  diagnostico com o path recebido em vez de sumir - o dev ve o que falhou sem ir
  ao servidor.
- **Leitura em streaming, nao `MemoRead`.** O veredito monta a lista de casos com
  `u_scanProbatXmlFile` (linha a linha via `FWFileReader`), entao a aba **Testes**
  sai completa em qualquer tamanho de run. So a aba **XML** (e o **Copiar XML**,
  que serializa a mesma string) fica limitada a uma previa de ~60KB — inerente ao
  teto de 65.535 do tipo `character`, nao ha controle que contorne. Quando a
  previa e cortada, a tela avisa e **marca "Manter XML no servidor" por padrao**,
  para nao apagar a unica copia integra ao fechar.
- **Aviso de XML incompleto.** Se o corpo tem menos `<testcase>` do que o raiz
  declara, o cabecalho pinta em vermelho "XML incompleto - N de M casos" e o
  Resumo mostra "Casos no XML" ao lado de "Testes". Sao numeros de origens
  diferentes (corpo x raiz) e a divergencia e o unico sinal de truncagem.
  ⚠️ **O aviso nao distingue truncagem de suite abortada** — o texto sugere corte,
  mas ha uma segunda causa, mais comum depois do fix de streaming: uma suite que
  **morre no nivel de classe** (fixture estourando em `@OneTimeSetUp`, por
  exemplo) faz o engine contar os N testes declarados no raiz e emitir **um unico**
  `<testcase>` de erro. Como separar, sem abrir o arquivo: some os `tests=` de
  cada `<testsuite>`; se a soma bate com o numero de casos do corpo, nao houve
  corte — procure a suite cujo `tests=` nao tem casos correspondentes. Caso real
  (31/07/2026): raiz declarando 445, corpo com 429, e os 16 faltantes eram uma
  unica suite com a fixture morta, nao truncagem.
- **Falhas primeiro.** A aba Testes lista as falhas num bloco no topo antes da
  lista completa, para que elas nunca sejam a parte que cai num eventual corte.
- **Download:** nao ha como baixar arquivo do dialog em thread blind (`CpyS2T` da
  fatal em JOB). O download e no probat-viewer: Copiar XML -> Colar XML ->
  Baixar XML (tudo no browser).

---

## Runners

Existem dois templates de runner, escolhidos conforme a area precisa de ambiente
Protheus (empresa/filial/modulo) ou nao.

### Runner minimo — `assets/common/runTestArea.tlpp`

**Use quando:** a area testa funcoes puras, helpers, utilitarios — sem SQL, sem
ExecAuto, sem inputs em runtime.

**Fluxo:**

```
tlpp.module('PROBAT', @jModule)        // verifica instalacao
If lTela ; RpcSetEnv(cEmp, cFil) ; EndIf         // ANTES do run: cria o ProtheusTheme
                                                 // enquanto __cUserId ainda existe
cNew := test.common.u_runProbatSuites("<AREA>", aRun, nil, .F.)
  // pipeline compartilhado em modo HEADLESS (sem FWMsgRun: nenhuma dialog
  // instanciou o tema da thread ainda — e, desde 12/08/2026, o FWMsgRun esta
  // desligado no pipeline para TODOS os runners): por suite run + export com
  // chave propria + espera + rename parcial; stamp agrega (sem jParams)
test.common.u_showResults(cNew, lTela)           // tela de veredito; lTela = !IsBlind() da entrada
If lTela ; RpcClearEnv() ; EndIf
```

**Sem `discovery()` manual:** ambientes com descoberta automatica rejeitam a
chamada (banner `ERROR < this function cannot be called in this discovery
mode >`) — as suites ja estao descobertas quando o runner roda.

Nao ha dialogo de input nem config cross-thread — o runner e intencionalmente
minimo. **Mas o env tem de abrir ANTES do `u_runProbatSuites`**: input-less,
nenhuma dialog instanciou o tema do framework antes; a 1a `MsDialog` da thread le
`__cUserId` ao criar o `ProtheusTheme`, e `__cUserId` some ao longo do run do
ProBat. Abrindo o env no topo, o tema nasce enquanto a variavel ainda existe e o
veredito sobe limpo. Envolver so o `u_showResults` (o que este template fazia ate
a v1.5.0) **nao funciona**: o `RpcSetEnv` pos-run estoura dentro de si mesmo, em
`MsApp:New` — ver o box do contrato `__cUserId` acima. Se as fixtures desta area
abrirem env propria, feche este antes do run.
O `cKey` unico por run e gerado dentro do pipeline
(`"<AREA>-" + StrTran(Time(),":","-")`). `Local lTela := !IsBlind()`
captura a interatividade na entrada (antes do ProBat cegar a thread).

**Ao copiar:** colocar em `<test-root>/common/`, renomear o arquivo
(`runTestArea.tlpp` -> `runTest<Area>.tlpp`), substituir `<area>`, `<emp>`,
`<fil>` e `<author>`, e atualizar `groupSuites()` com as suites da area.

### Runner completo — `assets/area/runTestArea.tlpp`

**Use quando:** a area usa ExecAuto, rotinas automaticas, SQL com branch, ou
qualquer operacao que exija `RpcSetEnv`.

**Fluxo:**

```
[IsBlind() = .F.]
  test.common.u_paramDlg(aDefs, cTitle, @aRet)   // coleta inputs SEM env — abre imediato
test.<area>.u_<area>TestCfgSet(jCfg)             // grava config no arquivo JSON
cNew := test.common.u_runProbatSuites("<AREA>", aRun, jCfg, lTela)
  // module check -> por suite: run (SILENCIOSO: janela de progresso desligada,
  // lProgWin := .F. — ver o gotcha do FWMsgRun na SKILL.md) + export com chave
  // propria (<cKey>-S<n>) + espera + rename parcial -> stamp com agregacao
  // (export por suite contorna o limite ~64KB do export unico do engine)
If lTela ; RpcSetEnv(cEmp, cFil) ; EndIf         // OK depois do run AQUI: o u_paramDlg
                                                 // ja criou o ProtheusTheme antes do run
test.common.u_showResults(cNew, lTela)           // tela de veredito (abas + Copiar XML); lTela capturado na entrada
If lTela ; RpcClearEnv() ; EndIf
```

> O env **depois** do run so e seguro neste template, porque o `u_paramDlg` abriu
> uma `MsDialog` antes do run e o `ProtheusTheme` (singleton) ja esta em cache.
> No template input-less a mesma ordem derruba a sessao — ver o box do contrato
> `__cUserId`.

#### Guard `IsBlind()`

`IsBlind()` retorna `.T.` quando o AppServer roda sem SmartClient (modo headless,
ex.: linha de comando, automacao). Nesse caso, o dialogo de parametros e pulado
inteiramente — o runner usa os defaults de `cfgDefault` ou os parametros
passados diretamente na chamada.

#### Por que u_paramDlg e nao ParamBox

`ParamBox` chama `xFilial()` internamente. `xFilial()` precisa que a variavel de
sistema `cFilAnt` esteja definida na memoria — ela so e criada por `RpcSetEnv`.
Com ParamBox o runner era obrigado a rodar `RpcSetEnv` ANTES do input (~5s de
carga de dicionarios na frente do usuario; sem env falhava com `variable does
not exist CFILANT`). O `u_paramDlg` aceita o mesmo array de definicao (tipos 1
e 2) e nao depende de env: o input abre imediato. Se o runner precisar de DB
para validar o input (ex.: checar a cotacao), chame `RpcSetType(3)` +
`RpcSetEnv` **depois** da confirmacao e `RpcClearEnv` antes do ProBat (os
fixtures gerenciam o proprio env via `@OneTimeSetUp`/`@OneTimeTearDown`).

#### Config cross-thread via JSON

ProBat executa cada fixture em outra thread. Um `Private` definido no runner nao
e visivel ao teste. Por isso, apos coletar os parametros, o runner chama
`u_<area>TestCfgSet(jCfg)` que grava um arquivo JSON (`MemoWrite`). A fixture le
esse arquivo com `u_<area>TestCfg(cKey)` (`MemoRead`). O mesmo `jCfg` e passado a
`u_stampResults` para injecao em `<runParameters>` no XML.

(O espelho local `localXmlDir` foi removido: a entrega do XML e por telinha
copiavel + download no probat-viewer, nao mais por copia de arquivo no servidor.)

**Ao copiar:** colocar em `<test-root>/<area>/`, renomear o arquivo
(`runTestArea.tlpp` -> `runTest<Area>.tlpp`), substituir `<area>`/`<author>`,
ajustar os campos do dialogo (`aDefs` do `u_paramDlg`) aos inputs do dominio e
atualizar `groupSuites()`.

---

## Config helper

**Asset:** `assets/area/areaTestConfig.tlpp`
**Namespace:** `test.<area>`
**Destino tipico:** `<test-root>/<area>/<area>TestConfig.tlpp`

Expoe dois simbolos publicos e duas funcoes privadas:

| Simbolo | Tipo | Responsabilidade |
|---|---|---|
| `u_<area>TestCfgSet(jCfg)` | `User Function` | Serializa `jCfg` para JSON e grava em `probat_<area>_cfg.json` via `MemoWrite` |
| `u_<area>TestCfg(cKey, cDef)` | `User Function` | Le o JSON (`MemoRead`), extrai `cKey`; fallback: `cDef` > `cfgDefault(cKey)` |
| `cfgDefault(cKey)` | `Static Function` | Retorna os defaults centrais de `emp`, `fil` |
| `<area>TestCfgFile()` | `Static Function` | Retorna o nome do arquivo de config (`"probat_<area>_cfg.json"`) |

**`cfgDefault`** e a fonte unica de `<emp>` e `<fil>` **em AdvPL** — os valores
hardcoded ali sao copia de `env.emp`/`env.fil` do `probat-harness.json`, que por
sua vez so existe apos o usuario confirmar (ver o contrato do marcador acima).
Nao assumir `99`/`01`, nao herdar do projeto de origem ao portar o harness.

**Arquivo JSON cross-thread:** gravado no rootpath do AppServer (sem caminho
absoluto), acessivel tanto pelo runner (thread principal) quanto pelos fixtures
(thread async do ProBat). O nome inclui o `<area>` para evitar colisao entre
diferentes areas rodando em paralelo.

---

## Fixtures

### Fixture com env — `assets/area/test_target.tlpp`

**Use quando:** a funcao sob teste precisa de ambiente Protheus ativo (SQL,
ExecAuto, `RpcSetEnv`).

- **Namespace:** `test.<area>`
- **Suite:** `<area>_<suite>` (deve bater com a lista em `groupSuites()` do runner)
- **Lifecycle:** `@OneTimeSetUp` / `@OneTimeTearDown` (uma vez por fixture, nao por metodo)
  - `prepara()`: le `emp`/`fil` do config helper, chama `RpcSetEnv(::cEmp, ::cFil, , , "<mod>")`
  - `encerra()`: chama `RpcClearEnv()`
- **Chamada do simbolo sob teste:** `<target-ns>.u_<target>(jParams)` — namespace
  qualificado obrigatorio (ex.: `portalaprovacao.u_pcNecessidades(jParams)`); bare
  `u_pcNecessidades(jParams)` de dentro de `test.<area>` resulta em "invalid symbol".
- Os parametros de runtime (`branch`, `product`, `supplier`, `request`) sao lidos
  via `u_<area>TestCfg("branch", "")` para permitir skip gracioso quando o valor
  nao foi informado no runner.

### Fixture pura — `assets/common/test_pure.tlpp`

**Use quando:** a funcao sob teste nao tem dependencias de ambiente — funcoes
utilitarias, helpers, logica de negocio sem SQL.

- **Namespace:** `test.common`
- **Sem** `@OneTimeSetUp`/`@OneTimeTearDown` — nenhum `RpcSetEnv`.
- O template entregue testa os helpers `u_buildRunParamsXml`, `u_injectRunParams`
  e `u_mergeProbatXml` de `probatStampResults.tlpp` (fixture de verificacao do
  proprio harness). Para testar outro simbolo puro, adaptar a classe
  substituindo `<target>` e `<target-ns>`.
- Chamadas: `test.common.u_buildRunParamsXml(jP)`, `test.common.u_injectRunParams(cXml, cBlock)`, `test.common.u_mergeProbatXml(aXml, cKey)`.

---

## Testavel vs SKIP

| Tipo de simbolo | Estrategia |
|---|---|
| `User Function` / `u_*` core sem `oRest` | Testavel diretamente: instanciar via namespace qualificado e passar `JsonObject` |
| `Static Function` privada (escopo de arquivo) | Nao acessivel de fixture externa — testar via o simbolo publico que a chama |
| Logica que depende de `oRest` (request/response HTTP) | Nao unit-testavel: nao ha request HTTP real no ProBat. Usar `assertOK("SKIP: oRest path nao testavel headless")` com nota explicativa |
| ExecAuto / rotina automatica | Testavel com registros sacrificiais em homologacao; usar `@OneTimeSetUp` / `@OneTimeTearDown` |
| Caminhos de erro HTTP (401, 403, token invalido) | Pertencem a camada HTTP — cobrir por teste de integracao manual ou TIR |

Exemplo de SKIP documentado:

```tlpp
method test_rotaInterna() class test_minhaArea
  assertOK("SKIP: Static Function privada; testada via u_meuCore()")
return .T.
```

---

## ProtheusDOC

Todas as `User Function` publicas dos templates carregam o header
`/*/{Protheus.doc}` em pt-BR (ASCII-only, compativel com CP-1252):

```
/*/{Protheus.doc} nomeFunc
Descricao breve da funcao.
@type function
@author <author>
@since DD/MM/AAAA
@param cParam, character, descricao
@return character, descricao do retorno
/*/
```

**`Static Function` em `common/`** (ex.: `sanitizeName`, `xmlEscape`,
`cfgDefault`, `<area>TestCfgFile`) usam comentarios inline (`// ...`) — e a
convencao do repositorio. Nao forcar ProtheusDOC em funcoes privadas de arquivo.

O `<author>` deve ser o nome real do responsavel pela sessao — perguntar uma vez
por sessao e reusar (nunca hardcodar, nunca copiar de codigo pre-existente). Ver
a skill `documentation-writer` para o template completo de headers.

---

## Nao reinventar

Este documento cobre apenas o *harness* (infra, runners, config, stamp). Para a
API de asserts, o ciclo de lifecycle e os padroes de escrita de fixtures, use:

**[webapp-probat-testing](../../webapp-probat-testing/SKILL.md)**

Nao duplicate a tabela de asserts (`assertEquals`, `assertTrue`, `assertFail`,
`assertOK`, etc.) nem as regras de `@Setup`/`@TearDown` aqui.
