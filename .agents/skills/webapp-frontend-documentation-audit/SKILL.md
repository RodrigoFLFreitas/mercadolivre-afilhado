---
name: webapp-frontend-documentation-audit
description: "Audita e valida documentações técnicas frontend. Revisa conformidade com regras críticas da `webapp-frontend-documentation-generator`: fidelidade ao código (sem invenções/suposições), português com acentuação correta, estrutura completa, consistência de links e referências. Use para: validar documentação recém-gerada, revisar antes de entregar, detectar gaps/inconsistências, garantir qualidade ortográfica, verificar se tudo foi realmente implementado no código."
argument-hint: "Deixe vazio para analisar /docs e README.md, ou especifique arquivos/pastas para auditoria focal"
user-invocable: true
disable-model-invocation: true
metadata:
  version: '1.0.0'
---

# Auditoria de Documentação Técnica Frontend

## Quando Usar

- ✅ Validar documentação recém-gerada pela `webapp-frontend-documentation-generator`
- ✅ Revisar documentação antes de fazer commit ou entregar
- ✅ Detectar gaps, inconsistências ou problemas estruturais
- ✅ Garantir conformidade com regras críticas (fidelidade, português, estrutura)
- ✅ Identificar referências quebradas, links mortos, seções vazias
- ✅ Revisar se há invenções ou suposições não baseadas no código real

## Princípios Fundamentais

### 🎯 O que Esta Skill Valida

**Fidelidade ao Código:**
- Nenhuma funcionalidade fictícia documentada
- Nenhuma suposição arquitetural sem evidência no código
- Apenas padrões explícitos (não "comuns de mercado" se não estão implementados)
- Conteúdo coerente com arquivos analisados (package.json, tsconfig, componentes, etc.)

**Qualidade Linguística:**
- Acentuação correta em português (ação, configuração, execução, integração, cedilha)
- Sem simplificações ASCII (não: "config" ou "validacao", sim: "configuração" e "validação")
- Ortografia técnica precisa
- Terminologia consistente ao longo dos documentos

**Estrutura e Completude:**
- Nenhuma seção padrão vazia (se não há conteúdo real, arquivo não deveria existir)
- Arquivos que deveriam existir foram criados (baseado na análise técnica)
- Divisão lógica de tópicos
- Tabelas de conteúdo quando relevante

**Consistência e Links:**
- Referências cruzadas funcionam (exemplo: `/docs/architecture/` mencionado em README existe)
- Links para arquivos código (se existem) formalmente corretos
- Nomenclatura de seções constante
- Exemplos de código funcionam e correspondem a implementações reais

**Conformidade com Regras Críticas:**
- Nunca invente funcionalidades
- Sem suposições arquiteturais
- Sem seções padrão vazias
- Sem invenção de boas práticas
- Acentuação obrigatória

## Fluxo de Execução

### 1. Exploração Estrutural (Read-Only)

O agente auditor analisa:
- ✅ Se `/docs` existe e tem estrutura esperada
- ✅ Se `README.md` técnico foi criado/atualizado
- ✅ Que tipos de arquivo foram gerados (`.md` em `/docs`)
- ✅ Estrutura de pastas em `/docs` (architecture/, setup/, etc.)

### 2. Análise de Fidelidade

Para cada arquivo, verifica:
- **Congruência com código**: O que é documentado realmente existe?
  - Tecnologias mencionadas estão em `package.json`?
  - Scripts documentados existem em `package.json`?
  - Componentes/estrutura refletem o que existe no projeto?
  - Variáveis de ambiente correspondem a `.env.example`?
- **Ausência de invenções**: Há funcionalidades fictícias descritas?
  - Service workers documentados existem no código?
  - Autenticação mencionada é a que realmente está implementada?
  - Estado global documentado utiliza a biblioteca/padrão certo?
- **Clareza de gaps**: Há seções marcadas como "não identificado" quando correto?

### 3. Análise de Qualidade Linguística

Para cada arquivo, revisa:
- **Acentuação Portuguese**: Todas as palavras acentuadas corretamente
  - configuração (não "configuracao")
  - integração (não "integracao")
  - ação (não "acao")
  - validação (não "validacao")
  - exceção (não "excecao")
- **Ortografia Técnica**: Termos utilizados corretamente
  - TypeScript, React, Vue (capitalizações corretas)
  - Nomes de APIs e serviços (TOTVS, etc.)
  - Nomes de metaprogramação/biblioteca
- **Consistência Terminológica**: Mesmos conceitos usam mesmos termos ao longo
  - Não misturar "rota" e "route"
  - Não alternar entre "build" e "compilação" sem justificativa
- **Clareza**: Linguagem sem ambiguidades, explicações diretas

### 4. Análise Estrutural

Para cada arquivo, valida:
- **Completude**: Arquivo aborda tópico completo ou ficou incompleto?
- **Seções Vazias**: Há seções com placeholder ("TBD", "...", "será preenchido")
- **Lógica de Divisão**: Tópicos estão no arquivo correto?
  - "Compilação" em "running/build-and-bundle.md" ou "performance/optimization.md"?
- **Ordenação**: Seções seguem ordem lógica (conceitual para prático)

### 5. Análise de Referências

Valida:
- **Links Internos**: Referências para outros `.md` em `/docs` existem?
  - `/docs/architecture/state-management.md` é mencionado e existe?
- **Links Externos**: URLs citadas estão corretas?
  - Repositórios, documentações oficiais
- **Exemplos de Código**: Blocos `code` correspondem a implementações reais?
- **Referências a Seções**: Headings (`## Seção`) mencionados em tabelas de conteúdo existem?

### 6. Geração de Relatório

Resultado estruturado em núcleos:

```
## 📋 Auditoria de Documentação Frontend

### ✅ Conformidade Geral
- **Status**: [Passou / Avisos / Falhas]
- **Score**: X/10
- **Recomendação**: [Liberar / Revisar / Rejeitar]

### 🔍 Fidelidade ao Código
#### Problemas Críticos
- [ ] Funcionalidades fictícias documentadas
- [ ] Suposições não evidenciadas
- [ ] Tecnologias não realmente usadas

#### Avisos
- [ ] Descrição vaga de implementação
- [ ] Seções deixadas incompletas

#### ✅ Pontos Positivos
- [ ] Congruência perfeita com código

---

### 📝 Qualidade Linguística
#### Erros Críticos
- [ ] Acentuação incorreta (configuracao, acao, etc.)

#### Avisos
- [ ] Inconsistência terminológica
- [ ] Exemplos com typo ortográfico

#### ✅ Pontos Positivos
- [ ] Português técnico correto
- [ ] Acentuação uniforme

---

### 📁 Estrutura e Completude
#### Problemas
- [ ] Arquivo incompleto
- [ ] Seção sem conteúdo relevante
- [ ] Divisão lógica inadequada

#### ✅ Pontos Positivos
- [ ] Estrutura segue padrões esperados

---

### 🔗 Consistência e Links
#### Links Quebrados
- [ ] arquivo.md não existe em `/docs/...`
- [ ] URL externa retorna erro

#### Inconsistências
- [ ] Conceito X chamado de nome diferente em outras seções

---

### 💡 Recomendações
- Itens específicos para melhoria
- Prioridade por impacto (crítico, alto, médio, baixo)
- Próximos passos

### 📊 Resumo Executivo
- Contagem de: críticos, avisos, pontos positivos
- Próximas ações recomendadas
```

## Regras de Validação (Checklist)

### Fidelidade (❌ = Rejeitar)
- [ ] Sem funcionalidades fictícias
- [ ] Sem suposições arquiteturais
- [ ] Sem "boas práticas" não implementadas
- [ ] Stack documentado = stack real
- [ ] Componentes/estrutura = o que existe

### Português (❌ = Avisar)
- [ ] Acentuação completa
- [ ] Sem simplificações ASCII
- [ ] Ortografia correta
- [ ] Terminologia consistente

### Estrutura (❌ = Revisar)
- [ ] Nenhuma seção vazia
- [ ] Divisão lógica correta
- [ ] Completude de tópicos

### Links (❌ = Avisar)
- [ ] Referências internas existem
- [ ] URLs externas válidas
- [ ] Exemplos de código correspondem

### Conformidade (✅ = Liberar)
- [ ] Todas as verificações passaram
- [ ] Score >= 8/10

## Exemplo de Invocação

**Auditoria completa** (padrão):
```
/webapp-frontend-documentation-audit
```

**Auditoria focal** (apenas fidelidade):
```
/webapp-frontend-documentation-audit Revisar apenas fidelidade e stack em /docs/
```

**Auditoria de arquivo específico**:
```
/webapp-frontend-documentation-audit Auditar /docs/architecture/overview.md
```

## Saída Garantida

1. **RELATÓRIO ESTRUTURADO**
   - Cores vermelho (críático) / amarelo (aviso) / verde (OK)
   - Problemas listados com localização (arquivo + linha)
   - Exemplos concretos

2. **CHECKLIST DE CONFORMIDADE**
   - Cada regra crítica validada
   - Status passa/falha

3. **RECOMENDAÇÕES PRIORIZADAS**
   - Críticos (bloqueadores para entrega)
   - Altos (devem corrigir antes de merge)
   - Médios/baixos (nice-to-have)

4. **SCORE DE QUALIDADE**
   - 0-10 baseado em fidelidade, português, estrutura, links

## Fluxo Típico

1. Agente carrega skill via `/webapp-frontend-documentation-audit`
2. Explora documentação em mode read-only
3. Apresenta **RELATÓRIO DE AUDITORIA** com achados
4. Lista problemas por severidade
5. Você revisa e ajusta documentação conforme necessário
6. Re-auditoria (opcional) para validar correções

## Relacionadas

- **webapp-frontend-documentation-generator**: Cria documentação
- **code-explanation**: Explica código em português técnico
- **documentation-patterns**: Padrões de documentação ADVPL/TLPP



