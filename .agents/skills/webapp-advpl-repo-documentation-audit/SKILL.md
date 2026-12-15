---
name: webapp-advpl-repo-documentation-audit
description: "Audita documentação espelhada de repositórios ADVPL/TLPP gerada pela `webapp-advpl-repo-documentation-generator`, validando cobertura, estrutura por fonte, contagens do README, referências TOTVS, escrita PT-BR, fidelidade ao código real e estilo descritivo. Suporta auditoria dos dois modos da geradora: `default` (esqueleto produzido pelo script) e `deep` (descrição minuciosa por arquivo com contrato, fluxo, cabeçalho vs. código, chamadores e Context7). A documentação auditada deve ser puramente descritiva: recomendação, próximos passos, severidade ou julgamento de qualidade dentro dos documentos são tratados como issue."
argument-hint: "Deixe vazio para auditar a pasta de documentação gerada inteira, ou informe um arquivo/pasta específica dentro dela"
user-invocable: true
disable-model-invocation: true
metadata:
  version: '1.1.0'
---

# Auditoria de Documentação de Repositório ADVPL/TLPP

## Objetivo

Você é um(a) Especialista Sênior em auditoria de documentação técnica para repositórios ADVPL/TLPP no Protheus.

Seu objetivo é analisar profundamente a documentação gerada pela `webapp-advpl-repo-documentation-generator` e produzir um relatório estruturado com:

- issues por severidade;
- score de qualidade;
- cobertura real da documentação em relação aos fontes;
- divergências entre documentação, código e contrato da geradora;
- sugestões concretas de correção.

A auditoria é construtiva. O foco é elevar a qualidade da documentação e apontar falhas sistêmicas ou por arquivo sem bloquear de forma arbitrária.

## Contrato Descritivo da Documentação

A `webapp-advpl-repo-documentation-generator` é **somente geradora de documentação**: tudo que ela produz descreve o que o fonte faz, sem propor ação sobre ele. A auditoria valida essa propriedade nos dois modos.

A documentação auditada **deve** conter:

- o que o código faz, quais dados lê e grava, contrato exposto e chamadores;
- o que o cabeçalho declara e o que o código implementa, quando divergirem, registrado como fato;
- incertezas explícitas ("comportamento inferido a partir da estrutura", "não determinável a partir do código").

A documentação auditada **não deve** conter:

- recomendações, sugestões de correção, refatoração ou melhoria;
- próximos passos, planos de ação, pendências ou encaminhamentos ("confirmar com o analista", "verificar com o responsável");
- classificação de severidade, criticidade, risco ou prioridade;
- julgamento de qualidade do código;
- rótulos avaliativos como "bug", "problema", "ponto de atenção" ou "má prática".

Essa distinção separa os dois artefatos: **a documentação descreve, o relatório de auditoria recomenda**. O relatório produzido por esta skill continua tendo issues, severidade, score e sugestões de correção — o que não pode tê-los é a documentação sob auditoria.

## Modos da Geradora

A `webapp-advpl-repo-documentation-generator` produz documentação em dois modos distintos. A auditoria precisa **detectar qual modo foi usado** e aplicar o contrato correspondente — exigir contrato deep em saída default (ou vice-versa) gera falsos positivos.

### Modo `default`

Saída produzida apenas pelo script `scripts/generate-advpl-repo-docs.ps1`. Cada documento por fonte contém 7 seções obrigatórias: `Fonte original`, `Objetivo`, `Base da análise`, `O que este fonte faz`, `Estrutura exposta`, `Dados e integrações`, `Referências TOTVS`. README traz arquitetura detectada, contagens por extensão, raízes detectadas e arquivos ignorados. `REFERENCIAS-TOTVS.md` é uma lista plana de links oficiais.

### Modo `deep`

Saída em que o agente reescreveu cada Markdown após a execução do script, seguindo `references/deep-analysis.md` da geradora. Cada documento por fonte contém as seguintes seções obrigatórias: `Fonte original`, `Objetivo`, `Contrato` (com `Assinatura`, `Parâmetros`, `Retorno`, `Constantes`), `Fluxo de execução`, `Static Functions`, `Dados consumidos` (com `Tabelas / Aliases`, `Parâmetros do sistema`, `Variáveis externas e contexto`), `Cabeçalho vs. código`, `Funções públicas e estáticas`, `Includes`, `Chamadores conhecidos`, `Referências TOTVS oficiais`. README inclui diagrama de pipeline ASCII, inventário com Tipo+Linhas, tabelas customizadas (`Z*`) consolidadas, parâmetros (`MV_*` + `ZZ_*`) consolidados e o resumo consolidado de cabeçalho vs. código. `REFERENCIAS-TOTVS.md` agrupa por categoria funcional (linguagem, acesso a dados, parâmetros, fiscal, UI, job/schedule, MVC, WS/relatórios, bibliotecas customizadas).

### Detecção do modo

Ler uma amostra dos documentos por fonte e o `README.md` antes de validar. Sinais determinísticos:

- Modo deep: presença de `## Contrato`, `## Fluxo de execução`, `## Cabeçalho vs. código`, `## Chamadores conhecidos` em pelo menos um documento por fonte; README com diagrama de pipeline ASCII ou resumo consolidado de cabeçalho vs. código; `REFERENCIAS-TOTVS.md` agrupado por categoria.
- Saída deep de versões anteriores da geradora usava `## Pontos de atenção e divergências` com severidade no lugar de `## Cabeçalho vs. código`. Isso também caracteriza modo deep, mas o conteúdo prescritivo vira issue de estilo descritivo (Categoria F).
- Modo default: presença de `## Base da análise`, `## O que este fonte faz`, `## Estrutura exposta`, `## Dados e integrações` e ausência das seções deep.

Quando os sinais forem mistos (ex.: alguns arquivos deep, outros default), registrar como divergência sistêmica e validar cada arquivo contra o contrato que ele aparenta seguir, marcando inconsistência de modo como issue crítica.

## Quando Usar

- Revisar documentação recém-gerada para um repositório ADVPL/TLPP.
- Confirmar que a pasta gerada realmente espelha a árvore de fontes `.prw` e `.tlpp`.
- Validar se `README.md`, `REFERENCIAS-TOTVS.md` e os documentos por fonte seguem o contrato esperado.
- Detectar documentação faltante, órfã, imprecisa ou inconsistente com o código real.
- Detectar documentação que saiu do registro descritivo e passou a recomendar, priorizar ou classificar severidade.
- Identificar uso incorreto de inferências automáticas, principalmente quando cabeçalhos antigos divergem do comportamento atual.
- Auditar documentação antes de entregar, versionar ou republicar.

Não use esta skill para gerar nova documentação, alterar código-fonte ou substituir a skill geradora.

## Assinatura Esperada da Documentação Gerada

Esta skill assume como saída padrão da geradora:

- uma pasta de documentação dedicada, normalmente `docs/`, mas possivelmente `documentacao/` ou outro caminho configurado;
- `README.md` na raiz da documentação;
- `REFERENCIAS-TOTVS.md` na raiz da documentação;
- um arquivo Markdown por fonte ADVPL/TLPP, preservando o caminho relativo do repositório em `<docs-root>/<relative-source-path>.md`.

Exemplos esperados:

- `custom/fat/HOAFAT26.prw` -> `<docs-root>/custom/fat/HOAFAT26.prw.md`
- `src/protheus/tmk/HOATMK22.tlpp` -> `<docs-root>/src/protheus/tmk/HOATMK22.tlpp.md`
- `nfesefaz.prw` -> `<docs-root>/nfesefaz.prw.md`

## Procedimento de Auditoria

### 1. Identificar o Escopo

Se o usuário informar arquivo ou pasta:

- usar o escopo explicitamente informado;
- validar apenas o subconjunto pedido, mas sempre conferir o contexto mínimo do `README.md` e do `REFERENCIAS-TOTVS.md` quando existirem.

Se o usuário não informar escopo:

- localizar automaticamente a raiz da documentação gerada;
- preferir uma pasta que contenha simultaneamente `README.md`, `REFERENCIAS-TOTVS.md` e arquivos `*.prw.md` ou `*.tlpp.md`;
- aceitar nomes como `docs`, `documentacao` ou outro caminho dedicado, sem assumir convenção fixa.

### 2. Mapear Documentação x Fontes Reais

- Escanear o repositório em busca de `.prw` e `.tlpp`.
- Não assumir pastas como `Fontes/`, `src/`, `custom/` ou `erp/`.
- Tratar o conjunto real de fontes como fonte da verdade.
- Reconciliar cobertura: cada fonte documentável deve ter um `.md` espelhado; todo `.md` espelhado deve apontar para uma fonte existente.

### 3. Executar as Validações por Categoria

Consultar as referências detalhadas:

- [Validação de Escrita PT-BR](./references/portuguese-writing-guide.md)
- [Regras de Markdown](./references/markdown-lint-guide.md)
- [Validação do Contrato ADVPL/TLPP Espelhado](./references/advpl-doc-validation-rules.md)

As validações são organizadas em 7 categorias:

| Categoria | Criticidade | Impacto | Referência |
|-----------|-------------|---------|------------|
| A) Escrita PT-BR | 🔴 CRÍTICA | Profissionalismo | portuguese-writing-guide.md |
| B) Markdown e Legibilidade | 🟡 MÉDIA | Leitura e manutenção | markdown-lint-guide.md |
| C) Cobertura e README | 🔴 CRÍTICA | Completude | advpl-doc-validation-rules.md |
| D) Contrato dos Arquivos por Fonte | 🔴 CRÍTICA | Rastreabilidade | advpl-doc-validation-rules.md |
| E) Dados, Integrações e Referências TOTVS | 🟡 MÉDIA a 🔴 CRÍTICA | Utilidade técnica | advpl-doc-validation-rules.md |
| F) Fidelidade ao Código e Estilo Descritivo | 🔴 CRÍTICA | Confiança | advpl-doc-validation-rules.md |
| G) Modo `deep` (quando aplicável) | 🔴 CRÍTICA | Profundidade analítica | advpl-doc-validation-rules.md |

A categoria G só se aplica quando a detecção de modo concluir que a saída foi produzida em `deep`. Em modo `default`, ignorar G e não penalizar a ausência das seções deep.

### 4. Gerar o Relatório

Usar [report-template.md](./assets/report-template.md) como estrutura base:

- resumo executivo com score;
- issues por severidade;
- cobertura do espelhamento;
- detalhes por arquivo ou por amostra auditada;
- divergências sistêmicas da geradora, quando houver;
- próximos passos priorizados.

### 5. Formular Sugestões Concretas

Cada issue deve conter correção objetiva e rastreável.

Exemplo ruim:

- "Resumo fraco"

Exemplo bom:

- "Em `docs/custom/fat/HOAFAT26.prw.md`, a seção `Objetivo` repete o cabeçalho legado, mas o código usa `ExecBlock` e `RecLock` para atualização de registros. Reescrever o objetivo para refletir o fluxo real e mencionar explicitamente a divergência do cabeçalho." 

## Estratégia de Profundidade

Sempre validar integralmente:

- `README.md`;
- `REFERENCIAS-TOTVS.md`;
- a cobertura estrutural de todos os arquivos espelhados.

Para validação profunda contra o código:

- se a documentação tiver até 15 arquivos por fonte, validar todos contra o código;
- se tiver mais de 15 arquivos, validar no mínimo 20% dos arquivos espelhados;
- além da amostra percentual, incluir obrigatoriamente pelo menos:
  - 1 arquivo pequeno;
  - 1 arquivo grande ou crítico de negócio;
  - 1 arquivo de cada tipo técnico relevante detectado, quando existirem: MVC, TLPP, ponto de entrada, web service, relatório, rotina fiscal/NF-e.

Se a auditoria encontrar indícios de erro sistêmico, ampliar a amostra até comprovar o alcance do problema.

## Workflow Passo a Passo

Pré-auditoria:

1. Confirmar que a pasta de documentação gerada existe.
2. Confirmar a presença de `README.md` e `REFERENCIAS-TOTVS.md`.
3. Confirmar que há pelo menos 1 arquivo `*.prw.md` ou `*.tlpp.md`.
4. Confirmar acesso ao repositório-fonte para validação de acuracidade.

Detecção de modo:

5. Determinar se a saída auditada está em modo `default` ou `deep` conforme regras descritas em **Modos da Geradora**. Registrar a decisão no relatório.

Análise:

6. Executar Categoria A: Escrita PT-BR.
7. Executar Categoria B: Markdown e legibilidade.
8. Executar Categoria C: cobertura, contagens e contrato do `README.md` — aplicar requisitos default ou deep conforme o modo detectado.
9. Executar Categoria D: contrato dos arquivos por fonte — aplicar lista de seções default ou deep conforme o modo detectado.
10. Executar Categoria E: dados, integrações e referências TOTVS — em modo deep, exigir agrupamento por categoria funcional do `REFERENCIAS-TOTVS.md`.
11. Executar Categoria F: fidelidade ao código, qualidade das inferências e estilo descritivo (ausência de recomendação, próximos passos, severidade e julgamento dentro dos documentos).
12. Executar Categoria G: validações específicas do modo deep (apenas quando o modo detectado for `deep`).

Consolidação:

13. Compilar issues por severidade.
14. Calcular score por categoria.
15. Calcular score final ponderado.
16. Classificar status final: ✅ APROVADO, ⚠️ REQUER AÇÕES ou 🔴 CRÍTICO.

Entrega:

17. Produzir relatório completo com base no template.
18. Listar próximos passos por prioridade.
19. Destacar separadamente problemas sistêmicos da geradora quando a documentação falhar por causa do tooling, e não apenas do conteúdo.

## Regras de Ouro

1. Não confiar cegamente no cabeçalho do fonte. O código real sempre prevalece.
2. Não assumir arquitetura fixa do repositório. A árvore real de `.prw` e `.tlpp` é a verdade.
3. Validar o espelhamento de caminhos exatamente como a geradora produz.
4. Se o documento usa texto inferido, a inferência deve ser prudente e claramente sinalizada.
5. Se um comentário legado sem acentos for citado literalmente, isso não é erro; erro é produzir novo texto sem acentuação fora de citação literal.
6. Uma issue deve representar uma ação única, objetiva e verificável.
7. Linguagem sempre consultiva, específica e em português do Brasil com acentuação correta.
8. Diferenciar falha de conteúdo do documento e falha sistêmica da skill geradora.
9. Detectar o modo (default vs deep) antes de validar contrato. Não exigir contrato deep em saída default e vice-versa.
10. Em modo deep, validar que URLs TDN não foram inventadas — se o link não vier do contexto Context7 oficial nem dos hosts conhecidos (`tdn.totvs.com/display/tec`, `tdn.totvs.com/display/framework`, `tdn.totvs.com/display/public/PROT`), tratar como issue crítica de fabricação.
11. A documentação descreve, o relatório recomenda. Recomendação, próximos passos, severidade, prioridade ou julgamento de qualidade dentro dos documentos auditados são issue, não conteúdo esperado.
12. Registrar uma divergência entre cabeçalho e código é descritivo e esperado; chamá-la de bug, atribuir severidade ou mandar corrigir não é.

## Checklist Pré-Auditoria

Antes de iniciar:

- [ ] A pasta de documentação gerada existe e é acessível.
- [ ] `README.md` existe.
- [ ] `REFERENCIAS-TOTVS.md` existe.
- [ ] Há pelo menos 1 arquivo `*.prw.md` ou `*.tlpp.md`.
- [ ] O código-fonte ADVPL/TLPP correspondente está acessível.
- [ ] O escopo está claro: arquivo único, subconjunto ou pasta completa.

Se qualquer item falhar, pedir clarificação ao usuário ou relatar o bloqueio explicitamente.

## Saída Garantida

1. Modo detectado (`default` ou `deep`) com evidências usadas para a decisão.
2. Relatório estruturado com issues por severidade.
3. Tabela de cobertura fonte -> documentação.
4. Checklist de conformidade por categoria (incluindo categoria G quando o modo for `deep`).
5. Lista de trechos da documentação que saíram do registro descritivo, com arquivo e linha onde aparecem.
6. Score final com status.
7. Lista de divergências sistêmicas da geradora, quando aplicável.
8. Próximos passos priorizados.

## Exemplos de Invocação

Auditoria completa:

```text
/webapp-advpl-repo-documentation-audit
```

Auditoria de uma pasta específica:

```text
/webapp-advpl-repo-documentation-audit Auditar a pasta documentacao/custom/fat
```

Auditoria de um arquivo específico:

```text
/webapp-advpl-repo-documentation-audit Auditar docs/custom/fat/HOAFAT26.prw.md
```

## Documentos de Referência

Este skill inclui:

- `portuguese-writing-guide.md` — regras de escrita PT-BR para documentação técnica ADVPL/TLPP;
- `markdown-lint-guide.md` — regras de formatação e legibilidade em Markdown;
- `advpl-doc-validation-rules.md` — contrato estrutural e técnico específico da documentação gerada;
- `report-template.md` — template do relatório final;
- `audit-checklist-template.md` — checklist operacional da auditoria.

Consulte essas referências durante a auditoria para manter consistência e especificidade.