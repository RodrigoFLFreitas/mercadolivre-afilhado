# Guia de Validação: Contrato da Documentação ADVPL/TLPP Espelhada

## Objetivo

Validar a aderência da documentação gerada ao contrato específico da `webapp-advpl-repo-documentation-generator`, com foco em:

1. cobertura do espelhamento;
2. contrato do `README.md`;
3. contrato dos documentos por fonte;
4. dados, integrações e referências TOTVS;
5. fidelidade ao código, qualidade das inferências e estilo descritivo;
6. requisitos adicionais quando a saída foi produzida em modo `deep`.

Premissa comum a todas as categorias: a geradora é **somente geradora de documentação**. Os documentos descrevem o que o fonte faz; quem recomenda, prioriza e classifica severidade é o relatório de auditoria, nunca a documentação auditada.

Criticidade: 🟡 MÉDIA a 🔴 CRÍTICA, conforme a categoria.

---

## Modos suportados

A geradora opera em dois modos. As categorias C, D e E aplicam o contrato específico de cada modo. A categoria G só é avaliada quando o modo detectado é `deep`.

### Modo `default`

Saída direta do script. Cada documento por fonte tem 7 seções; `README.md` lista arquitetura detectada e contagens; `REFERENCIAS-TOTVS.md` é uma lista plana.

### Modo `deep`

Saída em que o agente reescreveu cada Markdown após o script. Aplicam-se requisitos adicionais a todos os artefatos:

- Documentos por fonte com 11 seções fixas, incluindo Contrato, Fluxo de execução, Static Functions detalhadas, Cabeçalho vs. código, Chamadores conhecidos.
- `README.md` com diagrama de pipeline, inventário Tipo+Linhas, tabelas customizadas, parâmetros consolidados e resumo consolidado de cabeçalho vs. código.
- `REFERENCIAS-TOTVS.md` agrupado por categoria funcional.

### Detecção do modo

Antes de iniciar a Categoria C, ler:

1. ao menos 3 documentos por fonte representativos (1 pequeno, 1 grande, 1 de tipo técnico distinto quando existir);
2. o `README.md` integral;
3. o `REFERENCIAS-TOTVS.md` integral.

Decisão:

- **deep** quando a maioria dos documentos por fonte apresentar pelo menos 4 das seções deep (`Contrato`, `Fluxo de execução`, `Static Functions`, `Cabeçalho vs. código`, `Chamadores conhecidos`), ou quando o README contiver diagrama de pipeline ou resumo consolidado de cabeçalho vs. código.
- Saída deep gerada por versões anteriores da skill traz `Pontos de atenção e divergências` com severidade e uma tabela de bugs no README. Isso continua caracterizando modo deep; o conteúdo prescritivo é reportado como issue de estilo descritivo (F5), não como modo diferente.
- **default** quando a maioria dos documentos por fonte apresentar as seções `Base da análise`, `O que este fonte faz`, `Estrutura exposta`, `Dados e integrações`, e o README seguir o formato arquitetura-detectada-com-contagens.
- **misto/inconsistente** quando os sinais conflitarem entre arquivos. Registrar como issue crítica e validar cada arquivo segundo o contrato que ele aparenta seguir.

---

## Categoria C: Cobertura e README

Criticidade: 🔴 CRÍTICA

### C1: A raiz da documentação precisa ser identificável

A pasta auditada deve conter a assinatura básica da saída da geradora:

- `README.md`;
- `REFERENCIAS-TOTVS.md`;
- pelo menos um arquivo `*.prw.md` ou `*.tlpp.md`.

Issue:

- a pasta contém Markdown genérico, mas não há evidência de que seja saída da geradora.

Sugestão:

- confirmar se o escopo informado pelo usuário é realmente a pasta gerada ou pedir o caminho correto.

### C2: O `README.md` precisa respeitar o contrato estrutural

#### README — modo `default`

Seções esperadas:

- `# Documentação dos Fontes ADVPL/TLPP`;
- `## Arquitetura detectada`;
- `## Arquivos ignorados` quando existirem fontes ignorados;
- `## Raiz <nome>` para cada grupo de fontes detectado.

Também validar a presença de:

- data de última atualização;
- contagem de fontes documentados;
- contagem por extensão (`.prw` e `.tlpp`);
- link para `REFERENCIAS-TOTVS.md`.

Issue:

- `README.md` não informa contagem por extensão.

Sugestão:

- regenerar a documentação ou corrigir o resumo arquitetural para incluir os totais exigidos.

#### README — modo `deep`

Em adição aos requisitos do default, o `README.md` em modo deep precisa conter:

- **Diagrama de pipeline** em ASCII/texto mostrando como os fontes se relacionam (encadeamento, dispatch, jobs, integrações);
- **Inventário** com colunas mínimas `Arquivo`, `Tipo`, `Linhas` e link para a doc espelhada;
- **Tabelas customizadas (`Z*`)** consolidadas com seu papel funcional;
- **Parâmetros consolidados** em tabela única abrangendo `MV_*` e `ZZ_*` (ou equivalentes do repositório);
- **Resumo de cabeçalho vs. código** consolidando as divergências registradas nos documentos por fonte, com referência `arquivo:linha` e **sem** severidade.

O README em modo deep **não** deve conter tabela de bugs por severidade nem seção de próximos passos sugeridos. Se contiver, registrar issue de estilo descritivo (F5).

Issue crítica em deep:

- README sem diagrama de pipeline ou sem o resumo de cabeçalho vs. código;
- inventário sem coluna `Tipo` ou `Linhas`;
- parâmetros e tabelas customizadas listadas apenas dentro dos arquivos por fonte, sem consolidado no README.

Sugestão:

- pedir nova execução em deep com reescrita completa do README ou completar manualmente as seções faltantes.

### C3: As contagens precisam reconciliar com o repositório real

Validar:

- total de `.prw` e `.tlpp` encontrados no repositório;
- total de arquivos documentados no `README.md`;
- total de arquivos ignorados, quando houver.

Regra de reconciliação esperada:

```text
total de fontes no repositório = documentados + ignorados
```

Observação importante:

- `Arquivos ignorados` só devem cobrir fontes dentro de pastas excluídas por convenção, como `.git`, `.vscode`, `bin`, `obj`, `node_modules`, `dist`, `build`, `coverage`, `.agents`, `.claude`, ou arquivos que ficaram dentro da própria pasta de documentação.

Issue crítica:

- o total não fecha;
- um arquivo ignorado aparece fora das pastas de exclusão permitidas.

### C4: O espelhamento precisa cobrir todo o conjunto documentável

Para cada `.prw` e `.tlpp` documentável:

- deve existir o correspondente `<docs-root>/<relative-source-path>.md`.

Para cada documento espelhado:

- a fonte correspondente precisa existir.

Issue crítica:

- fonte real sem documentação correspondente;
- documento órfão apontando para fonte inexistente.

### C5: Higiene de saída

Validar:

- ausência de `.advpl-doc-manifest.json` na pasta de documentação;
- ausência de arquivos `.md` órfãos deixados por gerações anteriores;
- ausência de subpastas vazias residuais, quando o cleanup deveria tê-las removido.

Issue:

- `docs/.advpl-doc-manifest.json` ainda existe;
- há documento espelhado de um fonte que não foi regenerado e não existe mais no repositório.

Checklist da Categoria C:

- [ ] Raiz da documentação identificada corretamente.
- [ ] `README.md` segue o contrato.
- [ ] Contagens reconciliam com o repositório.
- [ ] Todo fonte documentável foi espelhado.
- [ ] Não há manifesto residual nem órfãos evidentes.

---

## Categoria D: Contrato dos Arquivos por Fonte

Criticidade: 🔴 CRÍTICA

### D1: O caminho espelhado deve ser exato

Exemplos esperados:

- `custom/fat/HOAFAT26.prw` -> `<docs-root>/custom/fat/HOAFAT26.prw.md`;
- `src/protheus/tmk/HOATMK22.tlpp` -> `<docs-root>/src/protheus/tmk/HOATMK22.tlpp.md`.

Issue crítica:

- o documento foi colocado em pasta diferente da origem relativa;
- a extensão espelhada não preserva `.prw.md` ou `.tlpp.md`.

### D2: As seções obrigatórias precisam existir

#### Documento por fonte — modo `default`

Todo documento por fonte deve conter, no mínimo:

1. `Fonte original`
2. `Objetivo`
3. `Base da análise`
4. `O que este fonte faz`
5. `Estrutura exposta`
6. `Dados e integrações`
7. `Referências TOTVS`

Além disso, o contrato atual da geradora cria as subseções:

- em `Estrutura exposta`:
  - `Classes`
  - `User Functions`
  - `Static Functions`
  - `Methods`
  - `WSMETHODs`
- em `Dados e integrações`:
  - `Includes relevantes`
  - `Tabelas/aliases detectados`
  - `Parâmetros e configurações detectados`
  - `Pontos de entrada e integrações externas`

Issue crítica:

- seção obrigatória ausente;
- subseções essenciais apagadas ou fundidas sem preservar informação.

#### Documento por fonte — modo `deep`

Em modo deep, o conjunto de 7 seções do default é substituído pelo seguinte conjunto mínimo de 11 seções (cada uma deve existir, mesmo que vazia quando realmente não houver conteúdo):

1. `Fonte original` — caminho, tipo, linhas, última modificação da documentação;
2. `Objetivo` — texto autoral baseado no código (não somente no header), com registro explícito de divergência quando existir;
3. `Contrato` — com subseções `Assinatura` (bloco de código com prototype), `Parâmetros` (tabela Nome | Tipo | Default | Descrição), `Retorno` (tipo e semântica), `Constantes` (tabela Constante | Valor | Significado);
4. `Fluxo de execução` — diagrama em árvore (texto/ASCII) das ramificações principais e dispatch tables;
5. `Static Functions` — para cada uma: contrato, lógica, queries embutidas, side effects;
6. `Dados consumidos` — com subseções `Tabelas / Aliases` (Alias | Uso | Campos relevantes), `Parâmetros do sistema` (Parâmetro | Default | Uso), `Variáveis externas e contexto` (lista quando aplicável);
7. `Cabeçalho vs. código` — registro factual do que o cabeçalho declara e do que o código faz, com referência `arquivo:linha`, **sem** severidade e **sem** proposta de correção; quando não houver divergência, a seção declara "sem divergências observadas";
8. `Funções públicas e estáticas` — lista de prototypes, indicando quais não têm chamador identificado no repositório;
9. `Includes` — lista dos `#include`/`#INCLUDE`;
10. `Chamadores conhecidos` — quem invoca a rotina (`u_*` callers, `@see`);
11. `Referências TOTVS oficiais` — links TDN validados, encerrando com link para `REFERENCIAS-TOTVS.md`.

Issue crítica em deep:

- alguma das 11 seções ausente do documento;
- subseções de `Contrato` ou `Dados consumidos` não preservadas;
- `Cabeçalho vs. código` ausente ou vazia sem a declaração explícita de que não há divergências;
- `Referências TOTVS oficiais` sem link para o consolidado.

Issue média em deep:

- `Fluxo de execução` apresentado apenas como texto corrido sem diagrama em árvore quando o código tiver ramificações relevantes;
- `Static Functions` listadas mas sem descrição individual em arquivo onde cada uma é não trivial.

### D3: A seção `Fonte original` precisa rastrear o fonte real

Validar coerência entre:

- caminho exibido;
- localização do próprio `.md` espelhado;
- link para a fonte original;
- pasta pai;
- raiz detectada;
- extensão;
- tipo identificado.

Issue:

- `Fonte original` aponta para caminho diferente do arquivo espelhado;
- o link da fonte original está quebrado;
- `Tipo identificado` não bate com o código em casos claros, como MVC, TLPP com classe, WSSERVICE/WSMETHOD ou ponto de entrada evidente.

### D4: `Base da análise` precisa ser coerente com o código

Validar:

- `Linhas analisadas` compatível com o total real de linhas do fonte;
- `Descrição-base` coerente com a origem declarada, como comentário inicial ou inferência;
- observação de inferência presente quando o texto foi deduzido da estrutura.

Observação importante:

- a documentação por fonte deve exibir a última modificação da própria documentação no campo `Última modificação da documentação`.
- quando o documento tiver sido gerado ou regenerado em lote, o valor exibido deve ser coerente com a janela de geração e com a atualização do próprio arquivo `.md`; pequenas diferenças de segundos no `LastWriteTime` do arquivo podem ser aceitáveis.

### D5: `Estrutura exposta` (default) ou `Funções públicas e estáticas` (deep) devem refletir o código real

Em modo `default`, validar a seção `Estrutura exposta`:

- classes encontradas no `.tlpp` ou no `.prw`;
- `User Functions`, `Static Functions`, `Methods` e `WSMETHODs` realmente existentes;
- descrições herdadas do cabeçalho só quando fizerem sentido;
- ausência de itens inventados.

Em modo `deep`, validar a seção `Funções públicas e estáticas` (e a seção dedicada `Static Functions`):

- a lista de prototypes corresponde 1:1 ao código real;
- as funções sem chamador identificado no repositório estão sinalizadas como tal, sem rótulo avaliativo;
- cada `Static Function` tem contrato, lógica resumida, queries embutidas e side effects descritos quando não triviais.

Issue crítica:

- o documento lista função inexistente;
- omite método essencial em um arquivo pequeno, sem justificativa;
- atribui descrição de cabeçalho a uma função errada;
- em deep: `Static Function` aparece sem descrição mínima ou não consta na seção dedicada quando existe no código.

Checklist da Categoria D:

- [ ] O caminho espelhado está correto.
- [ ] Modo detectado corresponde às seções presentes (default vs deep).
- [ ] Seções e subseções obrigatórias do modo detectado existem.
- [ ] `Fonte original` é rastreável.
- [ ] `Base da análise` (default) ou `Contrato` (deep) é coerente com o código.
- [ ] `Estrutura exposta` (default) ou `Funções públicas e estáticas` + `Static Functions` (deep) reflete o código real.

---

## Categoria E: Dados, Integrações e Referências TOTVS

Criticidade: 🟡 MÉDIA a 🔴 CRÍTICA

### E1: `Dados e integrações` precisa refletir evidências do código

Validar coerência das listas de:

- includes relevantes;
- tabelas/aliases detectados;
- parâmetros e configurações detectados;
- `ExecBlock(...)`;
- chamadas `U_...`.

Issue crítica:

- a documentação afirma acesso a tabela, parâmetro ou integração que não existe no fonte.

Issue média:

- a lista está incompleta em um arquivo grande, mas ainda representa parcialmente o comportamento real.

### E2: `REFERENCIAS-TOTVS.md` precisa existir e ser útil

#### REFERENCIAS-TOTVS — modo `default`

Validar:

- H1 `# Referências TOTVS`;
- data de última atualização;
- explicação do propósito do consolidado;
- conjunto coerente de referências oficiais TOTVS.

Referências oficiais típicas esperadas conforme o comportamento detectado:

- TLPP;
- pontos de entrada MVC;
- FWFormModel;
- FWFormView;
- DBSelectArea;
- RecLock;
- TCQUERY;
- WSSERVICE.

Issue:

- o consolidado existe, mas omite referências necessárias para a tipologia predominante do repositório;
- o arquivo referencia fontes não oficiais sem necessidade;
- links oficiais foram substituídos por links quebrados ou irrelevantes.

#### REFERENCIAS-TOTVS — modo `deep`

Em adição ao contrato default, em modo deep o arquivo deve **agrupar referências por categoria funcional**, não apresentar lista plana. Categorias esperadas (incluir apenas as relevantes ao repositório):

- Linguagem e fundamentos (Macro, TRY EXCEPTION, ReadVar, IsInCallStack);
- Acesso a dados (DBSelectArea, RecLock, TCQUERY, TCGetDB, ChangeQuery, RetSqlName/Tab/Fil/Del, MemoWrite);
- Parâmetros e dicionário (GetMv, GetNewPar, GetSXENum, ConfirmSX8, AvKey);
- Funções fiscais (MaTesInt, MaFisIni/Add/Ret/End/Save/Restore, MaFisAlt/Ref/Cfo/Found);
- UI e fluxo (ParamBox, Processa/ProcRegua/IncProc, GdField*);
- Job e Schedule (Schedule de Serviços, RPCSetType, RpcSetEnv/PrepareEnv, GetPvProfString);
- MVC (FWFormModel, FWFormView, MPFormModel, FWMBrowse) — quando o repo tiver MVC;
- WS / REST / Relatórios — quando aplicável;
- Bibliotecas customizadas internas — registrando **explicitamente** que não são TOTVS oficial.

Adicionalmente, em deep:

- nenhuma URL TDN pode ter sido inventada — todos os links precisam vir de hosts oficiais (`tdn.totvs.com/display/tec`, `tdn.totvs.com/display/framework`, `tdn.totvs.com/display/public/PROT`) ou ser explicitamente atribuídos ao Context7.

Issue crítica em deep:

- `REFERENCIAS-TOTVS.md` apresentado como lista plana sem agrupamento por categoria funcional;
- ausência de seção para uma categoria visivelmente presente no repositório (ex.: repo tem MVC mas não há seção MVC);
- bibliotecas customizadas internas listadas sem aviso de que não são oficiais;
- link TDN suspeito de fabricação (host fora dos oficiais ou rota inexistente).

### E3: Os documentos por fonte precisam apontar para o consolidado

Todo documento por fonte deve:

- listar referências específicas quando elas forem reconhecidas automaticamente;
- ou, na ausência delas, ao menos apontar para `REFERENCIAS-TOTVS.md`.

Issue:

- o documento por fonte não oferece nenhuma trilha de referência TOTVS;
- o link relativo para o consolidado está quebrado.

Checklist da Categoria E:

- [ ] `Dados e integrações` é coerente com o código.
- [ ] `REFERENCIAS-TOTVS.md` existe e é útil.
- [ ] Cada documento por fonte aponta corretamente para o consolidado.

---

## Categoria F: Fidelidade ao Código, Qualidade das Inferências e Estilo Descritivo

Criticidade: 🔴 CRÍTICA

### F1: O `Objetivo` precisa descrever o que o código realmente faz

Preferir o cabeçalho do fonte quando ele for compatível com o comportamento real. Quando o cabeçalho divergir do código:

- a documentação deve refletir o comportamento real;
- a divergência deve ser explicitada no relatório de auditoria.

Issue crítica:

- o documento reproduz um cabeçalho legado incorreto e ignora o fluxo real do fonte.

### F2: `O que este fonte faz` precisa ser plausível e verificável

Os bullets devem estar alinhados com o tipo técnico identificado e com as evidências do código.

Exemplos de verificação:

- arquivo MVC deve mencionar browse/model/view, validações ou callbacks, quando presentes;
- web service deve citar serviço, serialização, entrada/saída e contexto Protheus;
- ponto de entrada deve mencionar complemento de fluxo padrão;
- TLPP com classe deve refletir encapsulamento ou comportamento exposto pela classe.

Issue crítica:

- o documento afirma gravação quando o código só consulta;
- o documento classifica o fonte como MVC sem `MenuDef`, `ModelDef` e `ViewDef` ou outras evidências claras;
- o documento descreve web service sem `WSSERVICE`/`WSMETHOD` ou equivalente real.

### F3: Lacunas precisam ser tratadas com prudência

Quando a finalidade de negócio não for clara:

- a documentação pode usar inferência estrutural;
- a auditoria deve aceitar a inferência apenas se ela for prudente e não vender certeza indevida.

Boas formas:

- `A inferência automática indica...`;
- `Não foi possível confirmar no código...`;
- `O objetivo parece estar ligado a...`, desde que o relatório aponte a baixa confiança.

Más formas:

- afirmar regra de negócio específica sem evidência;
- inventar integração externa não observada;
- concluir impacto fiscal ou comercial sem base suficiente.

### F4: Divergências sistêmicas da geradora devem ser destacadas separadamente

Quando a auditoria encontrar um padrão repetido causado pela implementação da geradora, registrar em seção própria do relatório.

Exemplos:

- timestamp documentado diferente do timestamp prometido pelo contrato textual da skill;
- contagem do `README.md` divergindo sistematicamente do conjunto real de fontes;
- mesma heurística classificando incorretamente vários arquivos do mesmo tipo.

### F5: A documentação precisa permanecer descritiva

Aplica-se aos dois modos e a todos os artefatos (`README.md`, `REFERENCIAS-TOTVS.md` e documentos por fonte). A documentação registra o que o fonte faz; ela não recomenda, não prioriza e não julga.

Conteúdo esperado:

- descrição do comportamento, dos dados lidos e gravados e do contrato exposto;
- divergência entre cabeçalho e código registrada como fato, com referência `arquivo:linha`;
- incerteza sinalizada como estado do conhecimento ("comportamento inferido a partir da estrutura", "não determinável a partir do código", "sem chamador identificado no repositório").

Issue crítica:

- seção de próximos passos, plano de ação, backlog ou pendências em qualquer artefato;
- recomendação de correção, refatoração ou melhoria ("recomenda-se", "deve-se corrigir", "seria melhor usar", "sugere-se substituir");
- classificação de severidade, criticidade, risco ou prioridade aplicada a trechos do código;
- rótulos avaliativos aplicados ao fonte: "bug", "problema", "ponto de atenção", "má prática", "código frágil";
- encaminhamento a pessoas ou papéis ("confirmar com o analista funcional", "verificar com o responsável").

Não é issue:

- registrar que uma data está fixa em `arquivo.prw:412`, que uma variável é usada sem `Local` ou que uma query usa sintaxe específica de um banco — desde que o texto apenas descreva o que está no código, sem qualificar nem propor ação;
- citar literalmente um comentário legado do fonte que contenha um "TODO" ou uma recomendação do autor original, desde que a citação esteja marcada como verbatim.

Ao reportar, listar o trecho encontrado com arquivo e linha, para que a correção seja verificável.

Checklist da Categoria F:

- [ ] O `Objetivo` está fiel ao código.
- [ ] O resumo funcional é verificável.
- [ ] Lacunas são tratadas com prudência.
- [ ] Nenhum artefato contém recomendação, próximos passos, severidade, prioridade ou julgamento de qualidade.
- [ ] Divergências cabeçalho × código estão registradas como fato, sem qualificação.
- [ ] Problemas sistêmicos da geradora foram separados de problemas pontuais.

---

## Categoria G: Modo `deep` (apenas quando aplicável)

Criticidade: 🔴 CRÍTICA. Avaliar somente quando o modo detectado for `deep`. Em modo `default`, esta categoria é ignorada e não conta no score.

### G1: Contrato extraído deve ser real

Validar para cada documento por fonte em deep:

- a `Assinatura` corresponde à declaração real (`User Function`, `Class`, `Method`, `WSSERVICE`, `WSMETHOD`, `Function` Static);
- a tabela de `Parâmetros` lista todos os parâmetros formais e seus defaults reais (incluindo defaults atribuídos no corpo via `Default ...`);
- o `Retorno` está coerente com o tipo efetivamente devolvido pelo código;
- a tabela de `Constantes` reflete os `#DEFINE` realmente usados, não copiados de outro fonte.

Issue crítica:

- assinatura inventada, parâmetro inexistente, retorno divergente do `RETURN` real;
- `#DEFINE` listado mas não usado, ou ausência de `#DEFINE` realmente declarado.

### G2: Fluxo de execução deve refletir as ramificações reais

Validar:

- diagrama em árvore presente quando o código tiver pelo menos uma ramificação não trivial (`If/Do Case/While`);
- dispatch tables identificadas (ex.: `If nTipo == "1" → função A`);
- laços principais e o que é gravado em cada iteração.

Issue:

- código com `Do Case` ou múltiplos `If` aninhados e diagrama ausente ou raso;
- diagrama menciona ramos inexistentes.

### G3: Static Functions com cobertura individual

Cada Static Function declarada no fonte precisa aparecer na seção dedicada com:

- contrato (assinatura/parâmetros/retorno);
- lógica resumida;
- queries SQL embutidas (quando houver);
- side effects (gravações, chamadas externas, alterações em globais).

Issue crítica:

- Static Function presente no código, ausente na doc;
- doc descreve Static Function inexistente;
- doc lista Static Function mas omite query embutida ou side effect evidente.

### G4: Dados consumidos detalhados

Validar as três subseções:

- `Tabelas / Aliases` com colunas Alias | Uso | Campos relevantes — não basta listar o alias;
- `Parâmetros do sistema` com colunas Parâmetro | Default | Uso — incluindo `MV_*`, `ZZ_*` ou customizados;
- `Variáveis externas e contexto` quando o código depender de `aCols`, `aHeader`, `nModulo`, `oMainWnd`, `IsInCallStack`, etc.

Issue crítica:

- alias listado sem campos relevantes em fonte que claramente lê/grava colunas específicas;
- parâmetro citado sem default observado ou inferido;
- ausência de variáveis externas em arquivo MVC/UI que claramente depende delas.

### G5: Cabeçalho vs. código registrado como fato

Validar:

- toda divergência entre o `Protheus.doc` declarado e a implementação real está registrada;
- todo registro tem referência `arquivo:linha` ou ponto rastreável no fonte;
- o texto descreve os dois lados ("o cabeçalho declara X; o código faz Y") sem dizer qual está errado e sem propor correção;
- quando não há divergência, a seção declara isso explicitamente em vez de ficar vazia.

Issue crítica:

- divergência clara cabeçalho × código presente no fonte mas omitida;
- registro sem referência rastreável;
- seção vazia sem a declaração de ausência de divergências;
- severidade, rótulo de bug ou proposta de correção presentes na seção (também contabiliza em F5).

### G6: Chamadores conhecidos foram pesquisados

Validar:

- a seção `Chamadores conhecidos` lista `u_*` callers identificáveis dentro do repositório;
- traz `@see` do header quando existir;
- declara explicitamente "nenhum chamador identificado no repositório" quando a busca não encontrou referências, em vez de deixar vazio.

Issue:

- seção vazia em arquivo que claramente é chamado por outro fonte do repo;
- ausência de declaração explícita quando não há chamadores.

### G7: Referências TOTVS oficiais validadas

Validar:

- cada link TDN aponta para host oficial conhecido;
- cada documento por fonte encerra a seção com link para `REFERENCIAS-TOTVS.md`;
- não há fabricação de URLs (rota suspeita, slug incoerente, hash aleatório).

Issue crítica:

- URL TDN claramente fabricada;
- seção sem link para o consolidado.

### G8: Limites de uso do Context7 respeitados

Quando o relatório do agente registrar histórico de chamadas Context7, validar:

- no máximo 3 chamadas por execução (1 `resolve-library-id` + até 2 `query-docs`);
- biblioteca preferida foi `/gomesad/doc-advpl-tlpp` ou `/websites/tdn_totvs_display_framework` (ou `/websites/tdn_totvs_br_display_tec` para tópicos técnicos centrais).

Issue:

- abuso documentado de chamadas Context7 (mais de 3);
- biblioteca não oficial usada quando havia oficial disponível.

### G9: Acentuação obrigatória mesmo no conteúdo deep

A regra de PT-BR acentuado vale integralmente para o texto autoral deep (Categoria A), mas reforçada aqui porque deep gera muito mais texto novo (objetivo, fluxo, side effects, divergências). Citações literais de comentários legados continuam aceitas como verbatim.

### G10: Acuracidade dos consolidados no README deep

Validar reconciliação cruzada entre artefatos deep:

- toda linha do resumo de cabeçalho vs. código do README aparece em pelo menos um documento por fonte na seção `Cabeçalho vs. código`;
- todo parâmetro listado no consolidado de parâmetros aparece em pelo menos um documento por fonte na subseção `Parâmetros do sistema`;
- toda tabela `Z*` listada no consolidado de tabelas customizadas aparece em pelo menos um documento por fonte na subseção `Tabelas / Aliases`.

Issue crítica:

- consolidado do README contém item ausente nos documentos por fonte (ou vice-versa);
- inconsistência sistemática entre consolidados e detalhe.

Checklist da Categoria G:

- [ ] Contrato corresponde ao código real.
- [ ] Fluxo de execução em árvore presente quando aplicável.
- [ ] Static Functions com cobertura individual.
- [ ] Dados consumidos com as três subseções preenchidas com profundidade.
- [ ] `Cabeçalho vs. código` registrado como fato, com referência rastreável e sem severidade.
- [ ] Chamadores conhecidos pesquisados ou ausência declarada.
- [ ] Links TDN não fabricados.
- [ ] Context7 dentro do limite de 3 chamadas.
- [ ] Reconciliação dos consolidados do README com os documentos por fonte fecha.

---

## Severidade Recomendada

Use esta base de classificação:

- 🔴 Crítica: cobertura quebrada, fonte sem documentação, documentação inventada, link da fonte original quebrado, objetivo falso, contagem inconsistente, referência técnica enganosa.
- 🟡 Média: markdown ruim, texto pouco claro, referência TOTVS insuficiente, lista parcial de integrações, cleanup incompleto sem afetar rastreabilidade central.
- ℹ️ Info: melhoria de redação, granularidade de resumo, enriquecimento opcional de referência.

---

## Score Final Recomendado

Sugestão de pesos para modo `default`:

```text
Score Final =
  (A x 15%) +
  (B x 10%) +
  (C x 25%) +
  (D x 25%) +
  (E x 10%) +
  (F x 15%)
```

Sugestão de pesos para modo `deep` (a categoria G é incluída redistribuindo pesos):

```text
Score Final =
  (A x 12%) +
  (B x  8%) +
  (C x 18%) +
  (D x 18%) +
  (E x 10%) +
  (F x 14%) +
  (G x 20%)
```

Status sugerido (mesma régua para os dois modos):

- ✅ APROVADO: score >= 85 e nenhuma issue crítica.
- ⚠️ REQUER AÇÕES: score entre 70 e 84, ou ao menos 1 issue crítica.
- 🔴 CRÍTICO: score < 70, ou múltiplas issues críticas que comprometam a confiança da documentação.
