# Backend Documentation Audit Skill

## 📚 Estrutura da Skill

A skill `webapp-backend-documentation-audit` é um **workflow completo de auditoria** para documentação backend gerada pelo `webapp-backend-documentation-generator`.

```
webapp-backend-documentation-audit/
├── SKILL.md                          # Instruções principais
├── references/                       # Documentos de referência
│   ├── portuguese-writing-guide.md   # Guia de escrita em português
│   ├── markdown-lint-guide.md        # Guia de validação markdown
│   └── validation-rules.md           # Regras de estrutura/linking/redundância/acuracidade
└── assets/                           # Templates e checklists
    ├── report-template.md            # Template para relatório final
    └── audit-checklist-template.md   # Checklist de auditoria
```

---

## 🎯 Uso Rápido

1. **Invoque a skill** com `/webapp-backend-documentation-audit`
2. **Especifique o escopo**:
   - Arquivo: `docs/api/controllers.md`
   - Projeto inteiro: (deixe vazio)
3. **Receba relatório** estruturado com issues, severidade e sugestões

---

## 📖 Quando Usar

- ✅ Revisar documentação backend recém-gerada
- ✅ Validar conformidade com regras de escrita PT e markdown
- ✅ Identificar redundâncias e linking quebrado
- ✅ Auditar estrutura de documentação
- ✅ Preparar documentação para contribuição em equipe
- ❌ Gerar nova documentação (use `webapp-backend-documentation-generator`)

---

## 📊 O que é Auditado

### 6 Categorias de Validação

| # | Categoria | Criticidade | Arquivo |
|---|-----------|-------------|---------|
| A | Escrita em Português | 🔴 CRÍTICA | portuguese-writing-guide.md |
| B | Markdown Lint | 🟡 MÉDIA | markdown-lint-guide.md |
| C | Estrutura | 🟡 MÉDIA | validation-rules.md |
| D | Linking | 🟡 MÉDIA | validation-rules.md |
| E | Redundância | 🟡 MÉDIA | validation-rules.md |
| F | Acuracidade | 🔴 CRÍTICA | validation-rules.md |

---

## 📋 Saída do Relatório

O relatório inclui:

1. **Resumo Executivo** — Total de issues, score final, status
2. **Issues Críticas** — Tabela com problemas graves
3. **Issues Médias** — Tabela com problemas importantes
4. **Issues Info** — Sugestões opcionais
5. **Detalhes por Arquivo** — Análise de cada documento auditado
6. **Análise por Categoria** — Score em cada dimensão
7. **Checklist Pré-Produção** — Validações antes de publicar
8. **Próximos Passos** — Ações prioritárias

---

## 🚀 Exemplo de Uso

```
User: /webapp-backend-documentation-audit docs/api/controllers.md

Agent:
1. Carrega arquivo docs/api/controllers.md
2. Executa 6 categorias de validação
3. Encontra:
   - 1 crítica: acentuação faltando
   - 2 médias: linking + redundância
   - 1 info: sugestão de melhoria
4. Produz relatório estruturado
5. Lista próximos passos acionáveis
```

---

## 📚 Documentação de Referência

### portuguese-writing-guide.md

- Acentuação correta
- Pontuação adequada
- Gramática correta
- Linguagem técnica clara
- Frases completas (sem telegrafismo)

### markdown-lint-guide.md

- Um único H1
- Hierarquia consistente
- Linha em branco entre seções
- Sem headings vazios
- Blocos de código com linguagem
- Blocos não excedem 50 linhas
- Listas consistentes
- Sem linhas > 120 caracteres
- Links formatados corretamente
- Tabelas bem formatadas

### validation-rules.md

- **Estrutura**: pastas por tema, sem pastas vazias
- **Linking**: caminhos relativos, links existem, "Veja também", sem excessos
- **Redundância**: sem duplicação, explicação em um local, sem copy-paste
- **Acuracidade**: nomes/paths/classes/exemplos/configs corretos

---

## 📝 Archivos de Suporte

### report-template.md

Template pronto para usar ao gerar relatório final. Inclui:

- Seções estruturadas
- Tabelas de issues
- Cálculo de scores
- Próximos passos

### audit-checklist-template.md

Checklist para executar auditoria. Valida que nenhuma regra foi pulada:

- Pré-auditoria
- Cada categoria (A-F)
- Cálculo de scores
- Validação final

---

## 🎓 Processo de Auditoria Completo

1. **Pré-Auditoria** — Confirmar escopo, workspace acessível
2. **Análise Categoria A** — Validar escrita PT
3. **Análise Categoria B** — Validar markdown
4. **Análise Categoria C** — Validar estrutura
5. **Análise Categoria D** — Validar linking
6. **Análise Categoria E** — Validar redundância
7. **Análise Categoria F** — Validar acuracidade (contra código real)
8. **Compilação** — Agrupar issues por severidade
9. **Cálculo de Scores** — Score em cada categoria + final
10. **Relatório** — Estruturar seguindo template
11. **Próximos Passos** — Listar ações prioritárias

---

## 💡 Boas Práticas

- Seja **específico** em cada issue (arquivo + linha + sugestão concreta)
- Seja **construtivo** (tone é "oportunidades de melhoria", não crítica)
- **Valide contra código** (para acuracidade, buscar em src/)
- **Priorize por severidade** (crítica > média > info)
- **Uma issue = uma ação** (não agrupar múltiplos problemas)

---

## 📊 Cálculo de Scores

**Score por categoria**:

```
Category A-F = (regras seguidas / total de regras) × 100
```

**Score Final**:

```
Final = (A×20% + B×20% + C×20% + D×20% + E×10% + F×10%)
```

**Status**:

- ✅ APROVADO: ≥ 80%, nenhuma crítica
- ⚠️ REQUER AÇÕES: 60-80% OR críticas presentes
- 🔴 CRÍTICO: < 60% OR múltiplas críticas graves

---

## 🔗 Relação com Outras Skills

- **webapp-backend-documentation-generator** — Gera documentação (esta skill audita)
- **webapp-backend-documentation-generator** — Upstream (esta skill valida output)

---

## 📞 Suporte

Dúvidas sobre a skill?

- Consulte SKILL.md para workflow principal
- Consulte references/ para regras específicas
- Consulte assets/ para templates
- Releia validation-rules.md para validações complexas



