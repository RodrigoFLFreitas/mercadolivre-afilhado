# Guia Prático de Validação — Frontend Documentation Audit

## Checklist de Conformidade por Tipo de Problema

### 🔴 Fidelidade — Problemas Críticos

**❌ Funcionalidade Fictícia**
```markdown
# PROBLEMA
"A aplicação utiliza Redux para gerenciamento global de estado..."
# Estado Real
— redux não está em package.json
— o código usa Context API, não Redux

# ✅ CORRETO
"A aplicação utiliza Context API para gerenciamento global de estado..."
```

**❌ Suposição Arquitetural**
```markdown
# PROBLEMA
"Seguimos padrão MVC com controllers, models e views separados..."
# Estado Real
— a aplicação é React (components, hooks, não MVC)
— não há estrutura MVC implementada

# ✅ CORRETO
"A aplicação utiliza componentes React funcionais com hooks,
organizados em estrutura de pastas por feature."
```

**❌ Boa Prática Não Implementada**
```markdown
# PROBLEMA
"Todos os componentes possuem unit tests com Jest..."
# Estado Real
— não há arquivo .test.js no projeto
— não há jest configurado

# ✅ CORRETO
"A aplicação não possui testes automatizados configurados."
OU (se não há nem então ignorar a seção)
```

**✅ Como Validar**
```bash
# Verificar package.json
cat package.json | grep -E '"redux"|"@reduxjs"|"zustand"|"recoil"'

# Verificar componentes
find src -name "*.jsx" -o -name "*.tsx" | head -5

# Verificar testes
find . -name "*.test.ts" -o -name "*.test.js" | wc -l

# Verificar variáveis de ambiente
cat .env.example 2>/dev/null || echo "não existe"
```

---

### 📝 Português — Acentuação Obrigatória

**❌ Erros de Acentuação**
```markdown
# PROBLEMA
"Configuracao da aplicacao"
"Integracao com API"
"Validacao de dados"
"Estado global da aplicacao"

# ✅ CORRETO
"Configuração da aplicação"
"Integração com API"
"Validação de dados"
"Estado global da aplicação"
```

**❌ Cedilha Faltando**
```markdown
# PROBLEMA
"Funcoes"
"Secoes"

# ✅ CORRETO
"Funções"
"Seções"
```

**❌ Simplificações ASCII**
```markdown
# PROBLEMA
"autenticacao", "execucao", "otimizacao", "acao", "excecao"

# ✅ CORRETO
"autenticação", "execução", "otimização", "ação", "exceção"
```

**Palavras Técnicas Comuns — Acentuação**
```
✅ configuração (não: config)
✅ integração (não: integracao)
✅ validação (não: validacao)
✅ ação (não: acao)
✅ exceção (não: excecao)
✅ função (não: funcao)
✅ seção (não: secao)
✅ execução (não: execucao)
✅ otimização (não: otimizacao)
✅ implementação (não: implementacao)
✅ solução (não: solucao)
✅ construção (não: construcao)
✅ captura (sim, já tem acento)
✅ proteção (não: protecao)
✅ autenticação (não: autenticacao)
```

**Inconsistência Terminológica**
```markdown
# PROBLEMA
Seção A: "rota" + Seção B: "route"
Seção A: "build" + Seção B: "compilação"
Seção A: "API REST" + Seção B: "API"

# VALIDAÇÃO
Usar mesma terminologia ao longo do documento
— escolha: português OU inglês
— mantenha coerente em toda documentação
```

---

### 📁 Estrutura — Seções Vazias e Completude

**❌ Seção Vazia ou Placeholder**
```markdown
# PROBLEMA
## Autenticação
[vazio] ou "TBD" ou "será preenchido" ou "..."

## Variáveis de Ambiente
- Nenhuma variável listada

# ✅ CORRETO
[seção removida se sem conteúdo]
OU
[preenchida com conteúdo real]
```

**❌ Divisão Lógica Inadequada**
```markdown
# PROBLEMA
"/docs/running/" contém build, otimização, performance
"/docs/performance/" está vazio

# ✅ CORRETO
"/docs/running/" = como executar
"/docs/performance/" = otimizações (se existe service worker, lazy loading, etc.)
OU
[removido se sem conteúdo real]
```

**✅ Validar Completude**
```
👉 Arquivo deve abordar:
   ✅ Problema que resolve
   ✅ Implementação atual no código
   ✅ Como usar ou configurar
   ✅ Exemplos práticos (se for código)

👉 Não deve conter:
   ❌ "será preenchido depois"
   ❌ "[TBD]"
   ❌ seções apenas com headings, sem conteúdo
   ❌ placeholders "..."
```

---

### 🔗 Links e Referências — Consistência

**❌ Link Quebrado Interno**
```markdown
# PROBLEMA
README.md refere "consulte /docs/architecture/state.md"
# Mas
— arquivo não existe em /docs/architecture/

# ✅ CORRETO
— arquivo de facto existe no caminho
OU
— referência atualizada para caminho correto
```

**❌ Referência Cruzada Inconsistente**
```markdown
# PROBLEMA
architecture/overview.md → "veja state-management.md"
architecture/state-management.md → "veja article.md" (não existe)

# ✅ CORRETO
— todos os arquivos mencionados existem
— caminhos usam "/" correto (/docs/...)
```

**❌ Exemplos de Código Inválidos**
```javascript
// PROBLEMA
// "execute this command:"
npm run build

// Mas package.json não tem "build" script

// ✅ CORRETO
// Verificar que script realmente existe em package.json
npm run build  // ✅ existe {"scripts": {"build": "..."}}
```

**✅ Validar Links**
```bash
# Verificar arquivos mencionados existem
grep -r "\.md" /docs /* | grep -v "^Binary"

# Verificar URLs externas (sampling)
curl -I https://exemplo.com  # responde 200?

# Verificar sintaxe de links markdown
grep -E '\[.*\]\(.*\)' /docs/**/*.md
```

---

### ✅ Conformidade — Score de Qualidade

**Como Calcular Score 0-10:**

```
Critérios:

Fidelidade (Peso: 40%):
  ✅ 10 pontos — Nenhuma invenção, tudo verificado
  ⚠️  7 pontos — 1-2 gaps identificados mas menores
  ⚠️  4 pontos — 3+ gaps, invenções leves
  ❌ 0 pontos — Múltiplas invenções críticas

Português (Peso: 30%):
  ✅ 10 pontos — Acentuação perfeita
  ⚠️  7 pontos — 1-2 acentuações faltando
  ⚠️  4 pontos — 3-5 erros
  ❌ 0 pontos — 5+ erros críticos

Estrutura (Peso: 20%):
  ✅ 10 pontos — Sem gaps, bem organizado
  ⚠️  7 pontos — 1 seção incompleta
  ❌ 4 pontos — 2+ seções vazias

Links (Peso: 10%):
  ✅ 10 pontos — Todos funcionam
  ⚠️  7 pontos — 1 link quebrado
  ❌ 0 pontos — 2+ links quebrados

SCORE FINAL = (Fidelidade × 0.4) + (Português × 0.3) + (Estrutura × 0.2) + (Links × 0.1)

Recomendação:
  ✅ Score >= 8.5 — Approved, liberar
  ⚠️  7 <= Score < 8.5 — Avisos, revisar antes de merge
  ❌ Score < 7 — Rejeitar, reescrever seções
```

---

## Exemplo de Relatório Real

```markdown
# 🔍 Auditoria de Documentação Frontend

## ❌ Resultado: REVISÃO NECESSÁRIA
**Score: 6.8/10** — Problemas críticos detectados

---

## 🔴 CRÍTICOS (Bloqueadores)

### 1. Fidelidade — Invenção Detectada
**Arquivo:** /docs/architecture/state-management.md
**Linha:** 15

❌ PROBLEMA:
> "A aplicação utiliza Redux Toolkit para gerenciamento global..."

✅ REALIDADE:
- package.json não contém "@reduxjs/toolkit"
- Código uses "zustand" (package.json: "zustand": "^4.1.0")

📋 AÇÃO: Reescrever seção para Zustand, não Redux

---

### 2. Português — Acentuação Crítica
**Arquivo:** /docs/setup/configuration.md
**Linhas:** 3, 8, 12

❌ PROBLEMAS:
- Linha 3: "Configuracao" → "Configuração"
- Linha 8: "Validacao de dados" → "Validação de dados"
- Linha 12: "integracao com API" → "integração com API"

📋 AÇÃO: Corrigir acentuação em 3 linhas

---

## ⚠️ AVISOS (Importante)

### 3. Links Quebrados
**Arquivo:** README.md
**Referência:** "consulte /docs/api/contracts.md"

⚠️ AVISO: Arquivo não existe em /docs/api/

📋 AÇÃO: Criar /docs/api/contracts.md ou remover referência

---

## ✅ PONTOS POSITIVOS

- Stack em package.json corresponde perfeitamente à documentação
- Estrutura de /docs bem organizada
- Exemplos de código validados e corretos
- Divisão lógica de tópicos adequada

---

## 📊 Resumo

| Métrica | Status | Detalhes |
|---------|--------|----------|
| Fidelidade | ❌ 1 crítico | Invenção Redis Toolkit |
| Português | ❌ 3 erros | Acentuação |
| Estrutura | ✅ OK | Bem organizado |
| Links | ⚠️ 1 quebrado | /docs/api/contracts.md |
| **SCORE** | **6.8/10** | Revisar antes de merge |

---

## 💡 Próximas Ações

**Críticas (fazer agora):**
1. Replace "Redux Toolkit" with "Zustand" em state-management.md
2. Fix acentuação em configuration.md

**Altas (fazer antes de merge):**
3. Create /docs/api/contracts.md or remove reference from README

**Nice-to-have:**
- Adicionar links para documentação oficial Zustand
- Expandir exemplos de uso

---

**Status Final:** ❌ Rejeitar até correções críticas
```

---

## Uso pela Skill

Quando invocada, a skill `webapp-frontend-documentation-audit` deve:

1. ✅ Explorar `/docs` estrutura
2. ✅ Analisar cada `.md` contra regras
3. ✅ Compilar achados por severidade
4. ✅ Gerar relatório estruturado tipo acima
5. ✅ Calcular score
6. ✅ Recomendar ação (Approved / Review / Reject)



