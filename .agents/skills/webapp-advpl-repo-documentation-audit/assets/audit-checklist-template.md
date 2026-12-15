# Template: Checklist de Auditoria de Documentação ADVPL/TLPP

Use este checklist durante a auditoria para garantir cobertura mínima consistente.

---

## Pré-Auditoria

- [ ] O escopo foi definido pelo usuário ou detectado automaticamente.
- [ ] A raiz da documentação contém `README.md`.
- [ ] A raiz da documentação contém `REFERENCIAS-TOTVS.md`.
- [ ] Há pelo menos 1 arquivo `*.prw.md` ou `*.tlpp.md`.
- [ ] O repositório-fonte ADVPL/TLPP está acessível.

---

## Detecção de Modo

- [ ] Foram lidos pelo menos 3 documentos por fonte representativos.
- [ ] `README.md` lido integralmente.
- [ ] `REFERENCIAS-TOTVS.md` lido integralmente.
- [ ] Modo decidido: **default** / **deep** / **misto (issue crítica)**.
- [ ] Evidências da decisão registradas no relatório.

---

## Cobertura Estrutural

- [ ] Todos os `.prw` e `.tlpp` documentáveis foram mapeados.
- [ ] Existe `.md` espelhado para cada fonte documentável.
- [ ] Não há documento espelhado sem fonte correspondente.
- [ ] O caminho espelhado preserva a árvore relativa real do repositório.
- [ ] Não há `.advpl-doc-manifest.json` residual.

---

## Validação do `README.md`

Itens comuns aos dois modos:

- [ ] Título principal correto.
- [ ] Seção `Arquitetura detectada` presente.
- [ ] Contagem total de fontes documentados presente.
- [ ] Contagens por `.prw` e `.tlpp` presentes.
- [ ] Link para `REFERENCIAS-TOTVS.md` presente.
- [ ] Seção `Arquivos ignorados` aparece apenas quando necessária.
- [ ] Os ignorados pertencem apenas a pastas excluídas por convenção ou à própria pasta de documentação.
- [ ] A reconciliação `total = documentados + ignorados` fecha.
- [ ] As seções `Raiz <nome>` cobrem os agrupamentos reais do repositório.

Itens adicionais quando modo = `deep`:

- [ ] Diagrama de pipeline ASCII presente.
- [ ] Inventário com colunas `Tipo` e `Linhas`.
- [ ] Tabelas customizadas (`Z*`) consolidadas, quando o repo as utiliza.
- [ ] Parâmetros consolidados (`MV_*` + `ZZ_*`) em tabela única.
- [ ] Resumo de cabeçalho vs. código presente.
- [ ] README sem tabela de bugs por severidade e sem seção de próximos passos.
- [ ] Reconciliação dos consolidados com os documentos por fonte fecha (cabeçalho vs. código, parâmetros, tabelas).

---

## Validação do `REFERENCIAS-TOTVS.md`

Itens comuns aos dois modos:

- [ ] Título principal correto.
- [ ] Há data de atualização.
- [ ] O consolidado descreve seu propósito.
- [ ] As referências são oficiais e úteis.
- [ ] As referências cobrem as tecnologias detectadas no repositório.

Itens adicionais quando modo = `deep`:

- [ ] Conteúdo agrupado por categoria funcional, não lista plana.
- [ ] Categorias relevantes presentes: linguagem, acesso a dados, parâmetros, fiscal, UI, job/schedule, MVC, WS/relatórios — quando aplicáveis.
- [ ] Bibliotecas customizadas internas marcadas explicitamente como não oficiais.
- [ ] Nenhuma URL TDN suspeita de fabricação (host fora dos oficiais ou rota incoerente).

---

## Para Cada Documento por Fonte — modo `default`

- [ ] O H1 corresponde ao nome do arquivo-fonte.
- [ ] A seção `Fonte original` existe.
- [ ] A seção `Objetivo` existe.
- [ ] A seção `Base da análise` existe.
- [ ] A seção `O que este fonte faz` existe.
- [ ] A seção `Estrutura exposta` existe.
- [ ] A seção `Dados e integrações` existe.
- [ ] A seção `Referências TOTVS` existe.
- [ ] As subseções de estrutura foram preservadas.
- [ ] As subseções de dados e integrações foram preservadas.
- [ ] O link para a fonte original funciona.
- [ ] O link para `REFERENCIAS-TOTVS.md` funciona.

---

## Para Cada Documento por Fonte — modo `deep`

- [ ] O H1 corresponde ao nome do arquivo-fonte.
- [ ] `Fonte original` (caminho, tipo, linhas, última modificação da doc).
- [ ] `Objetivo` autoral baseado no código, com divergências sinalizadas.
- [ ] `Contrato` com `Assinatura`, `Parâmetros`, `Retorno`, `Constantes`.
- [ ] `Fluxo de execução` em árvore (texto/ASCII), quando o código tem ramificações.
- [ ] `Static Functions` com cobertura individual (contrato + lógica + queries + side effects).
- [ ] `Dados consumidos` com `Tabelas / Aliases`, `Parâmetros do sistema`, `Variáveis externas e contexto`.
- [ ] `Cabeçalho vs. código` com referência `arquivo:linha`, sem severidade e sem proposta de correção.
- [ ] `Funções públicas e estáticas` indicando quais não têm chamador identificado no repositório.
- [ ] `Includes` listados.
- [ ] `Chamadores conhecidos` pesquisados ou ausência declarada.
- [ ] `Referências TOTVS oficiais` com links TDN não fabricados e link para o consolidado.

---

## Fidelidade ao Código e Estilo Descritivo

- [ ] O `Objetivo` descreve o comportamento real.
- [ ] O documento não reproduz cabeçalho legado incorreto sem registrar o que o código faz.
- [ ] `Linhas analisadas` é compatível com o fonte.
- [ ] `Tipo identificado` é coerente com o código.
- [ ] Classes, funções, métodos e `WSMETHODs` listados existem.
- [ ] Tabelas/aliases listados têm evidência no código.
- [ ] Parâmetros e configurações listados têm evidência no código.
- [ ] `ExecBlock(...)` e chamadas `U_...` listados têm evidência no código.
- [ ] Não há regra de negócio inventada.
- [ ] Lacunas foram tratadas com prudência.
- [ ] Nenhum artefato contém recomendação, sugestão de correção ou refatoração (F5).
- [ ] Nenhum artefato contém próximos passos, plano de ação ou pendência atribuída a alguém (F5).
- [ ] Nenhum artefato aplica severidade, criticidade, risco ou prioridade a trechos do código (F5).
- [ ] Nenhum artefato usa rótulo avaliativo ("bug", "problema", "ponto de atenção", "má prática") fora de citação literal (F5).

---

## Categoria G — Modo `deep` (apenas quando aplicável)

- [ ] Contrato (assinatura/parâmetros/retorno/constantes) corresponde ao código real.
- [ ] Fluxo de execução em árvore presente quando há ramificações.
- [ ] Cada Static Function tem cobertura individual.
- [ ] Dados consumidos detalhados nas três subseções.
- [ ] Divergências entre cabeçalho e código registradas como fato, sem rótulo de bug e sem severidade.
- [ ] Referência `arquivo:linha` em cada divergência registrada.
- [ ] Chamadores `u_*` pesquisados no repo ou ausência declarada.
- [ ] Nenhuma URL TDN fabricada.
- [ ] Limite Context7 respeitado (≤ 3 chamadas, biblioteca oficial).
- [ ] Reconciliação consolidados README ↔ documentos por fonte fecha.

---

## Escrita e Markdown

- [ ] O texto autoral está em PT-BR com acentuação correta.
- [ ] ASCII legado aparece apenas como citação literal, quando aplicável.
- [ ] Nomes técnicos como AdvPL, TLPP, ExecBlock, DBSelectArea e RecLock estão corretos.
- [ ] Há um único H1 por arquivo.
- [ ] A hierarquia de headings é válida.
- [ ] Links internos não estão quebrados.
- [ ] Listas e tabelas estão legíveis.

---

## Consolidação Final

- [ ] Todas as issues têm arquivo, categoria, descrição e sugestão.
- [ ] O score por categoria foi calculado (incluindo G quando modo = deep).
- [ ] O score final foi calculado com a régua de pesos do modo correto.
- [ ] O status final foi definido.
- [ ] Divergências sistêmicas da geradora foram separadas de issues pontuais.
- [ ] Os próximos passos estão priorizados.

---

## Observações da Auditoria

```text
[Registrar aqui amostragem usada, limitações de contexto e observações relevantes.]
```
