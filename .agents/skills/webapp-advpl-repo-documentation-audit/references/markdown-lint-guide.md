# Guia de Validação: Markdown para Documentação ADVPL/TLPP

## Objetivo

Validar legibilidade, consistência estrutural e navegabilidade dos arquivos Markdown gerados para o repositório ADVPL/TLPP.

Criticidade: 🟡 MÉDIA

---

## Regra 1: Um Único H1 por Arquivo

Cada documento deve ter exatamente um H1 no topo.

Exemplos esperados:

- `# Documentação dos Fontes ADVPL/TLPP` em `README.md`;
- `# Referências TOTVS` em `REFERENCIAS-TOTVS.md`;
- `# HOAFAT26.prw` em um documento por fonte.

Checklist:

- [ ] O arquivo começa com H1.
- [ ] Não há segundo H1 no mesmo arquivo.

---

## Regra 2: Hierarquia de Headings Sem Saltos Indevidos

Não pular de H1 para H3 sem um H2 intermediário.

Exemplo aceitável:

- H1 -> H2 -> H3 -> H2.

Exemplos de issue:

- `README.md` pula de `#` para `###`;
- documento por fonte cria `####` sem `###` anterior.

Checklist:

- [ ] A hierarquia é progressiva.
- [ ] Não há heading vazio.

---

## Regra 3: Separação Visual Coerente

Validar linhas em branco entre:

- heading e conteúdo;
- blocos de lista e a próxima seção;
- tabelas e o texto adjacente.

Checklist:

- [ ] Há linha em branco após headings.
- [ ] Seções não ficam coladas sem separação.

---

## Regra 4: Listas Devem Ser Consistentes

Preferir `-` para listas não ordenadas e `1.` para listas ordenadas.

Na documentação gerada por esta skill família, listas com `-` são o padrão predominante. Misturas arbitrárias de `-`, `*` e `+` devem ser tratadas como issue quando dificultarem leitura ou indicarem edição manual inconsistente.

Checklist:

- [ ] Listas não ordenadas usam um padrão consistente.
- [ ] Subitens, quando existirem, mantêm indentação coerente.

---

## Regra 5: Links Internos Precisam Funcionar

Validar:

- links relativos apontam para arquivos reais;
- `README.md` referencia documentos existentes;
- documentos por fonte apontam corretamente para a fonte original e para `REFERENCIAS-TOTVS.md`.

Exemplos de issue:

- `README.md` lista `./custom/fat/HOAFAT26.prw.md`, mas o arquivo não existe;
- o link da fonte original sobe pastas demais ou de menos;
- o caminho para `REFERENCIAS-TOTVS.md` está incorreto em arquivos aninhados.

Checklist:

- [ ] Não há links quebrados.
- [ ] O texto do link é descritivo.

---

## Regra 6: Tabelas Precisam Ser Legíveis

Quando existirem tabelas no relatório final ou em documentação enriquecida manualmente:

- a linha separadora deve estar correta;
- as colunas precisam representar informação útil;
- evitar tabela quando uma lista simples resolve melhor.

Checklist:

- [ ] Tabelas renderizam corretamente.
- [ ] Não há colunas vazias sem função.

---

## Regra 7: Blocos de Código, se Existirem, Precisam de Linguagem

A geradora tende a produzir mais links e código inline do que blocos longos. Ainda assim, se houver blocos cercados por crases triplas em documentação editada manualmente:

- definir linguagem (`text`, `advpl`, `tlpp`, `powershell`, `json`, `sql`, etc.);
- evitar blocos excessivamente longos sem justificativa.

Checklist:

- [ ] Blocos têm linguagem declarada.
- [ ] Blocos longos estão justificados ou fragmentados.

---

## Regra 8: O Contrato Estrutural Específico Tem Prioridade

Se um arquivo segue o contrato formal da geradora, isso vale mais do que preferências genéricas de estilo.

Exemplo:

- um documento por fonte deve ter as seções esperadas pela geradora, mesmo que seja mais enxuto do que uma documentação escrita manualmente;
- a auditoria não deve exigir seções genéricas como `Visão geral`, `Pré-requisitos` ou `Veja também` se isso não fizer parte do contrato da skill geradora.

Checklist:

- [ ] Não registrar falso positivo por ausência de seção que nunca fez parte do contrato.
- [ ] Priorizar aderência ao contrato específico antes de aplicar heurísticas genéricas.

---

## Score de Markdown

Sugestão de cálculo:

- 100: estrutura impecável;
- 90-99: pequenos ajustes de legibilidade;
- 80-89: problemas recorrentes, mas não bloqueadores;
- abaixo de 80: estrutura prejudica leitura ou navegação.
