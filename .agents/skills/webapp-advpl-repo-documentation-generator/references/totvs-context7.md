# Context7 da TOTVS

Use bibliotecas oficiais da TOTVS no Context7 antes de recorrer a qualquer outra fonte.

## IDs de bibliotecas preferenciais

Em ordem de preferência por tipo de consulta:

- `/gomesad/doc-advpl-tlpp`
  - Reputação da fonte: média. Trechos de código: ~6500.
  - Use para API AdvPL/TLPP: funções de banco, comandos da linguagem, ISAM e classes nativas.
- `/websites/tdn_totvs_display_framework`
  - Reputação da fonte: alta. Trechos de código: ~5300.
  - Use para MVC, TLPP no Protheus, queries no Protheus, FW* (`FwExecCachedQuery`, `FWFormModel` etc.) e `MPSysExec*`.
- `/websites/tdn_totvs_br_display_tec`
  - Reputação da fonte: alta.
  - Use para tópicos técnicos centrais: TopConn, TCLink, acesso a banco, WSSERVICE e comandos de baixo nível.
- `/websites/protheusadvpl_br_category_protheus_programacao`
  - Reputação da fonte: alta.
  - Use como complemento educacional/comunitário, principalmente tutoriais.

## Temas recomendados para consulta

### Linguagem AdvPL/TLPP

- substituição por macro `&()`, `TRY EXCEPTION`, `ReadVar`, `IsInCallStack`
- `ExecBlock`, `ExistBlock`
- `ClassSQL`, `ParamType`

### Acesso a dados

- `DBSelectArea`, `RecLock`, `MsUnLock`, `MsSeek`, `dbSeek`
- `TCQUERY`, `TopConn`, `TCGetDB`, `TCSetField`
- `ChangeQuery`, `MPSysOpenQuery`, `MPSysExecScalar`
- `RetSqlName`, `RetSqlTab`, `RetSqlFil`, `RetSqlDel`
- `MemoWrite`

### Parâmetros e dicionário

- `GetMv`, `GetNewPar`, `xFilial`, `cFilAnt`
- `GetSXENum`, `ConfirmSX8`, `AvKey`

### Funções fiscais (MATXFIS)

- `MaTesInt`, `MaFisIni`, `MaFisAdd`, `MaFisRet`, `MaFisEnd`
- `MaFisSave`, `MaFisRestore`, `MaFisAlt`, `MaFisRef`, `MaFisCfo`, `MaFisFound`

### UI e fluxo

- `ParamBox`, `Processa`, `ProcRegua`, `IncProc`
- `GdFieldGet`, `GdFieldPut`, `GdFieldPos`
- `MsgYesNo`, `MsgAlert`, `Aviso`, `MsgStop`

### Job e Schedule

- Schedule de Serviços
- `RPCSetType`, `RpcSetEnv`, `PrepareEnv`
- `GetPvProfString`

### MVC e Framework

- `FWFormModel`, `FWFormView`, `FWMVCDEF`, `FWMBrowse`, `MPFormModel`
- Pontos de entrada MVC

### Web services e relatórios

- `WSSERVICE`, `WSMETHOD`, `WSRESTFUL`, `APWEBSRV`
- `TReport`, `TRSection`, `TRCell`

## Observações

- Prefira fontes oficiais da TOTVS em vez de fontes comunitárias.
- Limite **3 chamadas ao Context7 por execução** (resolução + consulta). Concentre tudo em uma consulta abrangente que combine múltiplos temas.
- Não invente URLs TDN. Quando o Context7 não retornar a referência exata, omita o link em vez de adivinhar.
- No modo padrão, consolide a lista final de referências em `docs/REFERENCIAS-TOTVS.md` como **lista plana**.
- No modo deep (`references/deep-analysis.md`), reescreva `docs/REFERENCIAS-TOTVS.md` agrupando as referências por **categoria funcional**.
