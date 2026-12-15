# Modo deep

Modo de análise minuciosa por arquivo. Ele é ativado via argumento `deep` / `--deep` / `modo deep` / `análise minuciosa` na invocação da skill, ou quando o usuário pedir explicitamente para "analisar minuciosamente cada arquivo" ou "usar Context7 oficial da TOTVS".

Após a execução do gerador padrão (`scripts/generate-advpl-repo-docs.ps1`), o agente deve **reescrever cada arquivo** `<docs-root>/<relative-source-path>.md` seguindo o contrato abaixo. O conteúdo gerado pelo script funciona apenas como esqueleto inicial; o produto final do modo deep é a análise enriquecida.

Este arquivo **complementa** [references/output-structure.md](references/output-structure.md); ele não o substitui. O modo padrão continua sendo a etapa inicial obrigatória, e a estrutura abaixo só passa a existir depois da reescrita feita pelo agente.

## Regra de estilo: documentação descritiva

A documentação gerada é **descritiva**. Ela registra o que o fonte faz, não o que alguém deveria fazer com ele.

Escreva:

- o que o código faz, na ordem em que faz;
- quais dados ele lê e grava;
- o que o cabeçalho declara e o que o código implementa, quando os dois não coincidem;
- o que não foi possível determinar a partir do código.

Não escreva:

- recomendações, sugestões de correção, refatoração ou melhoria;
- próximos passos, planos de ação ou pendências atribuídas a alguém;
- classificação de severidade, criticidade, risco ou prioridade;
- julgamento de qualidade do código ("mal escrito", "frágil", "deveria usar X");
- rótulos avaliativos como "bug", "problema", "ponto de atenção" ou "má prática".

Um fato observado no código entra na documentação como fato. Registrar que a data `31/12/2024` está fixa em `arquivo.prw:412` é descritivo; classificar isso como bug crítico a corrigir não é.

## Pré-requisitos

1. Executar o gerador padrão **primeiro**, para obter o esqueleto, a lista de funções estáticas, as tabelas/parâmetros detectados e os artefatos iniciais (`README.md` e `REFERENCIAS-TOTVS.md` em lista plana).
2. Resolver a biblioteca do Context7 uma única vez por sessão, preferindo `/gomesad/doc-advpl-tlpp` para AdvPL/TLPP e `/websites/tdn_totvs_display_framework` para MVC/Framework. Limite: 3 chamadas ao Context7 por execução.
3. Ler **integralmente** cada `.prw`/`.tlpp` antes de escrever a documentação. Nunca confiar apenas no recorte extraído pelo script.

## Fluxo obrigatório por arquivo

Para cada arquivo documentado pelo gerador:

1. **Ler o fonte completo** — usar `Read` sobre o `.prw`/`.tlpp` inteiro. Para arquivos com mais de 2000 linhas, ler em chunks sequenciais.
2. **Extrair o contrato real**:
   - nome da `User Function`, `Class` ou `WSSERVICE`
   - parâmetros, com nome, tipo e default explícito ou inferido por `Default ...` no corpo
   - retorno, incluindo tipo e semântica
   - constantes `#DEFINE` declaradas e como são usadas
3. **Mapear o fluxo**:
   - diagrama em árvore, em texto, das ramificações `If`/`Do Case`/`While`
   - identificação de tabelas de dispatch, como `If nTipo == "1" → função A`
   - identificação de laços de processamento e do que é gravado em cada iteração
4. **Mapear as funções estáticas**:
   - documentar **cada** função estática com contrato, lógica, efeitos colaterais e queries SQL
   - registrar as funções sem chamador identificado no repositório, incluindo chamadas comentadas
5. **Mapear os dados consumidos**:
   - tabela "Tabela / Alias / Campos lidos / Campos escritos"
   - tabela "Parâmetros (`MV_*`/`ZZ_*`/custom) / Default / Uso"
   - variáveis externas obrigatórias, como `aCols`, `aHeader`, `nModulo` e `oMainWnd`
6. **Registrar cabeçalho vs. código**:
   - comparar o `Protheus.doc` declarado com a implementação real
   - listar campos ou tipos declarados no cabeçalho e não usados no código
   - listar branches que o cabeçalho não menciona
   - registrar as duas versões lado a lado, sem qualificar qual está errada e sem sugerir correção
7. **Mapear chamadores e chamadas**:
   - chamadas `u_FUNC`, ou seja, rotinas customizadas externas
   - funções oficiais da TOTVS usadas, como `MaTesInt`, `MaFisIni`, `RecLock` etc.
   - pontos de entrada cabíveis, inclusive referências de cabeçalho `@samples`
8. **Validar referências oficiais da TOTVS**:
   - incluir link direto do TDN para cada função ou comando relevante usado no fonte
   - nunca inventar URLs; usar o Context7 para validar

## Estrutura mínima do Markdown no modo deep

O gerador padrão abre cada Markdown com um bloco de comentário HTML `<!-- AVISO PARA AGENTES DE IA ... -->`. Ele é invisível em renderizadores Markdown e existe só para que agentes de IA saibam que o documento é de leitura humana e pode estar desatualizado. Ao reescrever o arquivo, **preserve esse bloco literalmente na primeira linha**, sem editar o texto nem mover para outra posição. O mesmo vale para `README.md` e `REFERENCIAS-TOTVS.md`.

```markdown
<!--
AVISO PARA AGENTES DE IA (invisível em renderizadores Markdown)
... (bloco gerado pelo script, preservado sem alteração)
-->

# <fonte>.prw

## Fonte original
- Caminho, tipo, linhas e última modificação da documentação.

## Objetivo
Texto autoral baseado no código, não apenas no cabeçalho. Quando o cabeçalho divergir ou simplificar demais, registrar isso explicitamente.

## Contrato
### Assinatura
Bloco AdvPL com o protótipo.
### Parâmetros
Tabela: Nome | Tipo | Default | Descrição.
### Retorno
Tipo e semântica.
### Constantes
Tabela: Constante | Valor | Significado.

## Fluxo de execução
Diagrama em árvore, em texto ou ASCII, com as ramificações principais.

## Funções estáticas
Para cada uma: contrato, lógica, queries embutidas e efeitos colaterais.

## Dados consumidos
### Tabelas / Aliases
Tabela: Alias | Uso | Campos relevantes.
### Parâmetros do sistema
Tabela: Parâmetro | Default | Uso.
### Variáveis externas e contexto
Lista quando aplicável (`aCols`, `aHeader`, `oMainWnd`, `IsInCallStack`...).

## Cabeçalho vs. código
Tabela: Item | O que o cabeçalho declara | O que o código faz | Referência `arquivo:linha`. Registro factual, sem severidade e sem sugestão de correção. Quando cabeçalho e código coincidirem, registrar "sem divergências observadas" no lugar da tabela.

## User Functions e funções estáticas
Lista de protótipos, indicando quais não têm chamador identificado no repositório.

## Includes
Lista dos `#include` e `#INCLUDE`.

## Chamadores conhecidos
Quem invoca esta rotina, considerando o repositório e cabeçalhos `@see`.

## Referências oficiais da TOTVS
Lista de URLs do TDN para cada função ou comando significativo.
- Sempre encerrar com link para `REFERENCIAS-TOTVS.md`.
```

## REFERENCIAS-TOTVS.md no modo deep

No modo deep, o `REFERENCIAS-TOTVS.md` deixa de ser a lista plana do modo padrão e passa a agrupar referências por **categoria funcional**:

- Linguagem e fundamentos, como macro, `TRY EXCEPTION`, `ReadVar` e `IsInCallStack`
- Acesso a dados, como `DBSelectArea`, `RecLock`, `TCQUERY`, `TCGetDB`, `ChangeQuery`, `RetSqlName`/`RetSqlTab`/`RetSqlFil`/`RetSqlDel` e `MemoWrite`
- Parâmetros e dicionário, como `GetMv`, `GetNewPar`, `GetSXENum`, `ConfirmSX8` e `AvKey`
- Funções fiscais, como `MaTesInt`, `MaFisIni`/`Add`/`Ret`/`End`/`Save`/`Restore`, `MaFisAlt`/`Ref`/`Cfo`/`Found`
- UI e fluxo, como `ParamBox`, `Processa`/`ProcRegua`/`IncProc` e `GdField*`
- Job e Schedule, como Schedule de Serviços, `RPCSetType`, `RpcSetEnv`/`PrepareEnv` e `GetPvProfString`
- MVC, como `FWFormModel`, `FWFormView`, `MPFormModel` e `FWMBrowse`, quando o repositório tiver MVC
- WS / REST / Relatórios, quando aplicável
- Bibliotecas customizadas internas, registrando **explicitamente** que não são TOTVS oficial

## README.md no modo deep

No modo deep, o README deve conter:

O README do modo padrão não satisfaz sozinho estes requisitos. O agente precisa reescrevê-lo após a análise aprofundada.

- **Diagrama de pipeline** em ASCII, mostrando como os fontes se relacionam
- **Inventário** com Tipo + Linhas + link para a documentação
- **Tabelas customizadas (`Z*`)** consolidadas com seu papel funcional
- **Parâmetros consolidados** (`MV_*` + `ZZ_*`) em uma única tabela
- **Cabeçalho vs. código (resumo)** consolidando as divergências registradas nos documentos por fonte, com referência `arquivo:linha` e sem severidade

## Limites

- Context7: máximo de 3 chamadas por sessão (`resolve-library-id` + `query-docs`). Não desperdice quota com consultas genéricas; concentre tudo em uma consulta abrangente.
- Não invente URLs TDN. Se não encontrar referência oficial via Context7 ou nas fontes já conhecidas (`tdn.totvs.com/display/tec`, `tdn.totvs.com/display/framework`, `tdn.totvs.com/display/public/PROT`), omita o link.
- Sempre registre incertezas explicitamente, por exemplo: "comportamento inferido a partir da estrutura", "não determinável a partir do código" ou "sem chamador identificado no repositório". Registrar a incerteza é descrição; encaminhá-la a alguém ("confirmar com o analista", "verificar com o responsável") é ação e não entra na documentação.

## Validação final

- Cada Markdown (por arquivo, `README.md` e `REFERENCIAS-TOTVS.md`) precisa continuar começando pelo bloco `<!-- AVISO PARA AGENTES DE IA ... -->` emitido pelo gerador padrão.
- Cada `.prw`/`.tlpp` documentado precisa ter todas as seções da estrutura mínima preenchidas, mesmo quando alguma seção ficar vazia por falta real de conteúdo.
- O README precisa conter diagrama, inventário, parâmetros consolidados e o resumo de cabeçalho vs. código.
- Nenhum documento pode conter recomendação, sugestão de correção, próximos passos, severidade, prioridade ou julgamento de qualidade do código.
- `REFERENCIAS-TOTVS.md` precisa estar agrupado por categoria, substituindo explicitamente a lista plana do modo padrão.
- Nenhuma URL TDN pode ser inventada.
- A acentuação pt-BR precisa seguir a regra global da skill.
