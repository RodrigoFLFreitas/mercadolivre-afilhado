# Template: Checklist de Auditoria de Documentação Backend

Use este checklist durante e após a auditoria para garantir que nenhuma validação foi pulada.

---

## 🔍 Checklist de Auditoria

### Pré-Auditoria

- [ ] Arquivo/pasta `/docs` existe e é acessível
- [ ] Há pelo menos 1 arquivo `.md` para auditar
- [ ] User confirmou escopo (arquivo específico OR projeto inteiro)
- [ ] Workspace é acessível (para validação de acuracidade)

### Execução: Categoria A — Escrita PT

**Para cada arquivo `.md`:**

- [ ] Nenhuma palavra com acentos removidos (-ação, -ões, -á, -é, -ê)
  - Verificar especialmente: dependencia**s**, autenticação, autorização, módulo, função, operações
- [ ] Pontuação adequada (frases com ponto, listas com vírgula)
- [ ] Gramática correta (concordância V-S, gênero, tempos verbais)
- [ ] Linguagem técnica clara (sem "etc.", "mais ou menos", "talvez")
- [ ] Nenhuma frase telegráfica (todas têm sujeito + verbo)
- [ ] Sem saudações informais ("Olá", "Obrigado", "Abs")

**Score A**: (Regras seguidas / 6) × 100

**Issues encontradas**: ___ (listar cada problema com linha)

---

### Execução: Categoria B — Markdown Lint

**Para cada arquivo `.md`:**

- [ ] Um único H1 (início do arquivo)
- [ ] Hierarquia consistente (H1 → H2 → H3, nunca pular)
- [ ] Linha em branco entre seções (heading + conteúdo + linha em branco + heading)
- [ ] Nenhum heading vazio (sem conteúdo logo abaixo)
- [ ] Blocos de código com linguagem especificada (```typescript, ```bash, ```json)
- [ ] Nenhum bloco de código > 50 linhas
- [ ] Listas consistentes (sempre `-` para não ordenado, sem misturar `*`)
- [ ] Sem linhas > 120 caracteres
- [ ] Links formatados corretamente: `[texto](url)` (sem espaço antes de `(`)
- [ ] Tabelas bem formatadas (separador válido, colunas alinhadas)

**Score B**: (Regras seguidas / 10) × 100

**Issues encontradas**: ___ (listar cada problema com linha)

---

### Execução: Categoria C — Estrutura

**Para projeto inteiro (se auditando /docs):**

- [ ] `/docs/README.md` existe com índice de seções
- [ ] Subpastas existem APENAS para funcionalidades reais no projeto
  - [ ] `/architecture/` — projeto tem múltiplos módulos? SIM/NÃO
  - [ ] `/setup/` — há configuração necessária? SIM/NÃO
  - [ ] `/running/` — há operação/CLI? SIM/NÃO
  - [ ] `/api/` — há endpoints/Controllers? SIM/NÃO
  - [ ] `/database/` — usa banco de dados? SIM/NÃO
  - [ ] `/security/` — tem autenticação/autorização? SIM/NÃO
  - [ ] `/infrastructure/` — usa Docker/CI-CD? SIM/NÃO
  - [ ] `/messaging/` — usa filas/eventos? SIM/NÃO
  - [ ] `/cache/` — usa cache? SIM/NÃO
  - [ ] `/testing/` — tem testes? SIM/NÃO
- [ ] Nenhuma pasta vazia
- [ ] Todo arquivo `.md` tem propósito claro e é mencionado em algum lugar

**Score C**: (Condições atendidas / 12) × 100

**Issues encontradas**: ___ (listar cada pasta/arquivo desnecessário ou vazio)

---

### Execução: Categoria D — Linking

**Para cada arquivo `.md`:**

- [ ] Links internos usam caminhos relativos (não absolutos /docs/...)
- [ ] Nenhum link quebrado (arquivo referenciado existe)
- [ ] Arquivo tem seção "Veja também" com 3-7 links relacionados
- [ ] Max 10 links por arquivo (caso contrário, fragmentado)
- [ ] Texto de link é descritivo (não "clique aqui", "veja")

**Como validar links**:
- [ ] Buscar por `[` para encontrar todos os links
- [ ] Verificar que path relativo aponta para arquivo existente
- [ ] Confirmar arquivo existe: `ls docs/...`

**Score D**: (Regras seguidas / 5) × 100

**Issues encontradas**: ___ (listar cada link quebrado ou faltando "Veja também")

---

### Execução: Categoria E — Redundância

**Para projeto inteiro (searchar em todos arquivos):**

- [ ] Nenhum conceito/explicação duplicado entre arquivos
- [ ] Explicação completa está em UM ÚNICO local
- [ ] Outros arquivos referenciam via link
- [ ] Sem cópias de texto entre arquivos (usar grep para verificar)

**Como validar redundância**:
- [ ] Pegar termos-chave (ex: "autenticação", "validação", "rate limiting")
- [ ] Buscar em todos `.md` para ver se aparecem múltiplas vezes
- [ ] Se aparecem 2+ vezes, validar que é referência e não cópia

**Score E**: (Regras seguidas / 3) × 100

**Issues encontradas**: ___ (listar cada redundância encontrada)

---

### Execução: Categoria F — Acuracidade

**Para amostra de arquivos (20% se > 5 arquivos):**

- [ ] Nomes de módulos NestJS correspondem ao código
  - Buscar: `src/modules/*` e confirmar nomes
- [ ] Paths de arquivos existem
  - Buscar: cada path documentado em `src/`
- [ ] Nomes de classes/funções correspondem
  - Buscar: cada classe/função mencionada
- [ ] Exemplos de código têm sintaxe válida
  - Verificar: TypeScript syntax, bash commands, JSON
- [ ] Configurações (env vars, MV params) correspondem ao código real
  - Buscar: `main.ts`, `*config*`, `.env.example`
- [ ] Nenhuma funcionalidade descrita que não existe no código

**Como validar acuracidade**:
- [ ] Abrir editor e usar Ctrl+F (Find in Workspace)
- [ ] Buscar por nomes mencionados em documentação
- [ ] Confirmar que existem e com nome correto

**Score F**: (Validações OK / 6) × 100

**Issues encontradas**: ___ (listar cada discrepância encontrada)

---

## 📊 Cálculo Final de Scores

### Scores por Categoria

| Categoria | Score | Status |
|-----------|-------|--------|
| A) Escrita PT | ___/100 | ✅🟡🔴 |
| B) Markdown | ___/100 | ✅🟡🔴 |
| C) Estrutura | ___/100 | ✅🟡🔴 |
| D) Linking | ___/100 | ✅🟡🔴 |
| E) Redundância | ___/100 | ✅🟡🔴 |
| F) Acuracidade | ___/100 | ✅🟡🔴 |

### Score Final

```
Score Final = (A×20% + B×20% + C×20% + D×20% + E×10% + F×10%)
            = ___/100
```

### Status Final

- [ ] ✅ APROVADO (≥ 80%, nenhuma crítica)
- [ ] ⚠️ REQUER AÇÕES (60-80% OR críticas presentes)
- [ ] 🔴 CRÍTICO (< 60% OR múltiplas críticas graves)

---

## 📋 Contagem de Issues

| Severidade | Quantidade | Exemplos |
|-----------|-----------|----------|
| 🔴 Crítica | ___ | Código não existe, acentuação grave, H1 falta |
| 🟡 Média | ___ | Linking falta, redundância, markdown |
| ℹ️ Info | ___ | Sugestões, melhorias opcionais |

**Total Issues**: ___

---

## ✅ Validação Final do Relatório

Antes de entregar relatório:

- [ ] Todas as issues foram compiladas em tabelas
- [ ] Cada issue tem: arquivo, linha, categoria, descrição, sugestão
- [ ] Sugestões são concretas e acionáveis
- [ ] Score final foi calculado e status definido
- [ ] Próximos passos estão listados por ordem de prioridade
- [ ] Relatório segue template de estrutura

---

## 📝 Notas Adicionais

**Contexto do projeto** (preencher):
- Linguagem: Node.js / NestJS
- Banco de dados: ___ (PostgreSQL / MongoDB / Prisma ORM / TypeORM)
- Autenticação: ___ (JWT / OAuth / Custom)
- Cache: Sim / Não
- Filas: Sim / Não
- Docker: Sim / Não
- Testes: Sim / Não

**Observações gerais**:
```
[Escrever observações importantes sobre qualidade geral da documentação]
```

---

**Auditado por**: ___  
**Data**: ___  
**Tempo gasto**: ___ min  

