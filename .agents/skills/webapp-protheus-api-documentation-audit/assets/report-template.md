# Template: Relatório de Auditoria de Documentação de API Protheus

Este template organiza a entrega final da auditoria.

---

```markdown
# Relatório de Auditoria: Documentação de API Protheus

Projeto: [Nome do projeto/workspace]
Data da auditoria: [Data]
Escopo: [Arquivo específico ou pasta]

---

## Resumo Executivo

- Total de arquivos auditados: X
- Total de endpoints auditados: Y
- Issues encontradas: Z
- Críticas: A
- Médias: B
- Infos: C
- Status: ✅ APROVADO / ⚠️ REQUER AÇÕES / 🔴 CRÍTICO
- Score final: NN/100

---

## Issues Críticas

| # | Arquivo | Linha | Categoria | Descrição | Sugestão |
|---|---------|-------|-----------|-----------|----------|
| 1 | docs/api/api_documentation.md | 120 | Rastreabilidade | Endpoint sem evidência no código | Remover endpoint ou incluir referência comprovável |

Total críticas: N

---

## Issues Médias

| # | Arquivo | Linha | Categoria | Descrição | Sugestão |
|---|---------|-------|-----------|-----------|----------|
| 1 | docs/api/api_documentation.md | 35 | Markdown | Hierarquia de heading com salto | Ajustar para H1 -> H2 -> H3 |

Total médias: N

---

## Issues Info

| # | Arquivo | Linha | Categoria | Descrição | Sugestão |
|---|---------|-------|-----------|-----------|----------|
| 1 | docs/api/api_documentation.md | N/A | Estrutura | Melhorar seção de padrões gerais | Incluir convenções de paginação e erro |

Total infos: N

---

## Detalhes por Endpoint

### [Método] [Rota]

- Evidência no código: ✅ / ❌
- Arquivo/função-classe: [preencher]
- Contrato request: ✅ / ⚠️ / ❌
- Contrato response: ✅ / ⚠️ / ❌
- Erros documentados: ✅ / ⚠️ / ❌
- Observações: [preencher]

---

## Score por Categoria

- A) Escrita PT-BR: NN/100
- B) Markdown: NN/100
- C) Estrutura OpenAPI em Markdown: NN/100
- D) Rastreabilidade endpoint -> código: NN/100
- E) Contrato request/response/erros: NN/100
- F) Acuracidade técnica Protheus: NN/100

Fórmula:

Score Final = (A x 20% + B x 20% + C x 15% + D x 20% + E x 15% + F x 10%)

---

## Checklist Pré-Produção

- [ ] Apenas endpoints comprovados no código
- [ ] Todo endpoint com arquivo e função/classe
- [ ] Campos não comprovados marcados como "Não identificado no código"
- [ ] Request/response/erros coerentes
- [ ] Escrita PT-BR correta
- [ ] Estrutura markdown consistente

---

## Próximos Passos Prioritários

1. [Ação crítica 1]
2. [Ação crítica 2]
3. [Ação média 1]

---

Auditado por: [Nome]
Versão: 1.0
```

---

## Instruções de Uso

- Preencher tabelas com issues reais e acionáveis.
- Evitar recomendações genéricas.
- Citar linha quando possível e sempre manter tom consultivo.
