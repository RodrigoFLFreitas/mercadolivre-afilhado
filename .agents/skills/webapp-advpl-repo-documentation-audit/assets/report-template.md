# Template: Relatório de Auditoria de Documentação ADVPL/TLPP

Este template deve ser usado para estruturar a entrega final da auditoria.

---

````markdown
# Relatório de Auditoria: Documentação ADVPL/TLPP

**Projeto**: [Nome do workspace/repositório]  
**Data da Auditoria**: [Data]  
**Escopo**: [Pasta inteira / Arquivo específico]  
**Raiz da documentação auditada**: [docs, documentacao ou caminho informado]  
**Modo da geradora detectado**: [default / deep / misto]  
**Evidências da detecção de modo**: [Listar 2-3 sinais que sustentaram a decisão, ex.: "presença de `## Contrato` em N arquivos", "README com diagrama de pipeline", "REFERENCIAS-TOTVS.md agrupado por categoria"]  

---

## Resumo Executivo

- **Fontes ADVPL/TLPP encontrados no repositório**: X
- **Arquivos documentados esperados**: Y
- **Arquivos de documentação auditados**: Z
- **Cobertura do espelhamento**: XX%
- **Modo da geradora**: default / deep / misto
- **Issues Encontradas**: N
- **Críticas** 🔴: A
- **Médias** 🟡: B
- **Infos** ℹ️: C
- **Status**: ✅ APROVADO / ⚠️ REQUER AÇÕES / 🔴 CRÍTICO
- **Score Final**: XX/100

### Síntese

[Parágrafo curto resumindo o estado geral da documentação, o principal risco e a principal recomendação.]

---

## Cobertura do Espelhamento

| Item | Total |
|------|-------|
| Fontes `.prw` | X |
| Fontes `.tlpp` | Y |
| Fontes documentados | Z |
| Fontes ignorados por convenção | W |
| Documentos órfãos | V |

### Reconciliação

```text
total de fontes = documentados + ignorados
X = Y + Z
```

### Achados de Cobertura

- [ ] Todo fonte documentável possui `.md` espelhado.
- [ ] Não há `.md` órfão sem fonte correspondente.
- [ ] O `README.md` representa corretamente as contagens.

---

## Issues Críticas

| # | Arquivo de documentação | Fonte original | Linha | Categoria | Descrição | Sugestão |
|---|--------------------------|----------------|-------|-----------|-----------|----------|
| 1 | docs/custom/fat/HOAFAT26.prw.md | custom/fat/HOAFAT26.prw | 12 | Fidelidade | O `Objetivo` diz que o fonte apenas consulta dados, mas o código usa `RecLock` e efetua gravação. | Reescrever o `Objetivo` e registrar no relatório a divergência do cabeçalho legado. |

**Total Críticas**: X

---

## Issues Médias

| # | Arquivo de documentação | Fonte original | Linha | Categoria | Descrição | Sugestão |
|---|--------------------------|----------------|-------|-----------|-----------|----------|
| 1 | docs/README.md | N/A | 9 | Cobertura | A seção `Arquivos ignorados` lista arquivo fora das pastas de exclusão previstas. | Validar se o arquivo deveria ser documentado e ajustar a geração ou a documentação. |

**Total Médias**: X

---

## Issues Info

| # | Arquivo de documentação | Fonte original | Linha | Categoria | Descrição | Sugestão |
|---|--------------------------|----------------|-------|-----------|-----------|----------|
| 1 | docs/REFERENCIAS-TOTVS.md | N/A | N/A | Referências | O consolidado está correto, mas pode citar explicitamente o uso de `FWFormModel` em repositórios com forte presença de MVC. | Enriquecer o consolidado em próxima geração. |

**Total Infos**: X

---

## Validação do `README.md`

- **Status**: [OK / Com problemas]
- **Título principal**: [OK / Problema]
- **Arquitetura detectada**: [OK / Problema]
- **Contagens reconciliadas**: [OK / Problema]
- **Raízes detectadas**: [OK / Problema]
- **Arquivos ignorados**: [OK / Problema / Não se aplica]

### Itens adicionais para modo `deep` (preencher apenas se modo = deep)

- **Diagrama de pipeline ASCII**: [OK / Ausente / Problema]
- **Inventário com Tipo + Linhas**: [OK / Ausente / Problema]
- **Tabelas customizadas (`Z*`) consolidadas**: [OK / Ausente / Não se aplica]
- **Parâmetros consolidados (`MV_*`/`ZZ_*`)**: [OK / Ausente / Não se aplica]
- **Resumo de cabeçalho vs. código**: [OK / Ausente / Problema]
- **Ausência de tabela de bugs e de próximos passos no README**: [OK / Conteúdo prescritivo encontrado]
- **Reconciliação consolidados ↔ documentos por fonte**: [OK / Inconsistências detectadas]

### Observações

- [Detalhar achados do README.]

---

## Validação do `REFERENCIAS-TOTVS.md`

- **Status**: [OK / Com problemas]
- **Existe e está legível**: [OK / Problema]
- **Links oficiais coerentes**: [OK / Problema]
- **Cobertura das tecnologias detectadas**: [OK / Problema]

### Itens adicionais para modo `deep` (preencher apenas se modo = deep)

- **Agrupado por categoria funcional**: [OK / Lista plana / Parcial]
- **Categorias relevantes ao repo cobertas**: [OK / Faltando: lista]
- **Bibliotecas customizadas marcadas como não oficiais**: [OK / Não se aplica / Problema]
- **URLs TDN sem fabricação detectada**: [OK / Suspeitas: lista]

### Observações

- [Detalhar achados sobre referências.]

---

## Detalhes por Arquivo ou Amostra Técnica

### [docs/custom/fat/HOAFAT26.prw.md]

- **Fonte original validada**: [OK / Problema]
- **Seções obrigatórias presentes (modo detectado)**: [OK / Problema]
- **Estrutura exposta condiz com o código (default)**: [OK / Problema / Não se aplica]
- **Dados e integrações condizem com o código (default)**: [OK / Problema / Não se aplica]
- **Contrato / Fluxo / Static Functions condizem com o código (deep)**: [OK / Problema / Não se aplica]
- **Dados consumidos detalhados (deep)**: [OK / Problema / Não se aplica]
- **Cabeçalho vs. código registrado como fato, sem severidade (deep)**: [OK / Problema / Não se aplica]
- **Chamadores conhecidos pesquisados (deep)**: [OK / Problema / Não se aplica]
- **Referências TOTVS estão coerentes**: [OK / Problema]
- **Texto permanece descritivo (sem recomendação, próximos passos ou severidade)**: [OK / Trechos prescritivos: lista com linha]
- **Qualidade de inferência**: [Alta / Média / Baixa confiança]

**Issues encontradas**:

- [Listar issues desse arquivo.]

**Recomendação**:

- [Próxima ação mais útil para esse arquivo.]

---

## Análise por Categoria

### A) Escrita PT-BR

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]

### B) Markdown e Legibilidade

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]

### C) Cobertura e README

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]

### D) Contrato dos Arquivos por Fonte

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]

### E) Dados, Integrações e Referências TOTVS

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]

### F) Fidelidade ao Código e Estilo Descritivo

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]
- **Trechos fora do registro descritivo (F5)**: [Nenhum / Listar `arquivo:linha` + trecho]

### G) Modo `deep` (preencher apenas se modo = deep)

- **Score**: XX/100
- **Status**: ✅ / ⚠️ / 🔴
- **Resumo**: [Síntese curta]
- **Subitens auditados**:
  - Contrato real (G1): [OK / Problema]
  - Fluxo de execução (G2): [OK / Problema / Não aplicável]
  - Static Functions individuais (G3): [OK / Problema / Não há Static Functions]
  - Dados consumidos detalhados (G4): [OK / Problema]
  - Cabeçalho vs. código como fato (G5): [OK / Problema]
  - Chamadores conhecidos (G6): [OK / Problema]
  - Referências TDN não fabricadas (G7): [OK / Problema]
  - Limites Context7 respeitados (G8): [OK / Problema / Não documentado]
  - Acentuação PT-BR no texto autoral deep (G9): [OK / Problema]
  - Reconciliação consolidados README ↔ docs por fonte (G10): [OK / Inconsistências]

---

## Divergências Sistêmicas da Geradora

Use esta seção quando o problema se repetir em vários arquivos por causa da implementação da `webapp-advpl-repo-documentation-generator`, e não apenas por edição manual posterior.

Exemplos:

- o contrato textual promete uma informação, mas a implementação gera outra;
- a mesma heurística classificou incorretamente vários arquivos;
- o `README.md` foi gerado com contagem sistematicamente incorreta.

| # | Tipo | Evidência | Impacto | Recomendação |
|---|------|-----------|---------|--------------|
| 1 | Metadado temporal | O valor exibido em `Última modificação da documentação` não é coerente com a janela de geração ou com a atualização do próprio `.md`. | Pode induzir leitura errada sobre a atualidade da documentação publicada. | Regenerar a documentação e validar se o campo foi atualizado junto com o arquivo Markdown. |

---

## Checklist Pré-Produção

- [ ] Modo da geradora detectado e registrado.
- [ ] A cobertura fecha com o repositório.
- [ ] `README.md` e `REFERENCIAS-TOTVS.md` estão consistentes com o modo detectado.
- [ ] Nenhum documento por fonte aponta para arquivo inexistente.
- [ ] Não há funcionalidade inventada.
- [ ] As referências TOTVS são úteis e oficiais; em modo deep, nenhuma URL TDN suspeita de fabricação.
- [ ] Não há `.advpl-doc-manifest.json` residual.
- [ ] Nenhum artefato da documentação contém recomendação, próximos passos, severidade ou julgamento de qualidade.
- [ ] Em modo deep: consolidados do README batem com o detalhe dos documentos por fonte (cabeçalho vs. código, parâmetros, tabelas).

---

## Próximos Passos Priorizados

1. [Ação crítica mais importante]
2. [Segunda ação mais importante]
3. [Ação de melhoria adicional]

---

## Riscos Residuais

- [Descrever o que ainda depende de validação manual, amostra parcial ou contexto de negócio ausente.]

---

**Auditado por**: [Nome do auditor/agent]  
**Versão do relatório**: 1.0
````

---

## Instruções de Uso

- Sempre preencher a seção de cobertura, mesmo em auditoria focal.
- Em auditorias focais, marcar claramente o que ficou fora do escopo.
- Se o repositório for grande e a validação contra o código usar amostragem, registrar a estratégia usada.
- Problemas sistêmicos da geradora devem ficar em seção própria para não se perderem entre issues pontuais.
