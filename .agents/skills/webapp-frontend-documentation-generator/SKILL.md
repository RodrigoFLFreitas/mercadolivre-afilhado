---
name: webapp-frontend-documentation-generator
description: 'Gera documentação técnica completa e precisa para projetos frontend. Cria arquivos estruturados em /docs, atualiza README técnico, segue rigorosamente fidelidade ao código real, ortografia em português com acentuação correta. Use para: documentar arquitetura frontend, integração com APIs, setup local, testes, PWA, segurança, performance, CI/CD. Ideal para projects Next.js, React, Vue, ou qualquer stack frontend.'
argument-hint: 'Descreva o projeto ou deixe vazio para análise automática'
user-invocable: true
disable-model-invocation: true
metadata:
  version: '1.0.0'
---

# Gerador de Documentação Técnica Frontend

## Quando Usar

- Documentar novo projeto frontend completo
- Atualizar documentação existente após mudanças arquiteturais
- Criar guias de setup, configuração e deployment
- Documentar integração com APIs externas (TOTVS, terceiros)
- Estruturar passo a passo para desenvolvimento local
- Registrar segurança, autenticação e proteção de dados
- Documentar performance, PWA, service workers
- Criar diretivas de contribuição e troubleshooting

## Princípios Fundamentais

### ✅ O que Esta Skill Garante

- **Fidelidade 100%**: Documenta apenas o que está realmente implementado no código
- **Português Técnico**: Acentuação correta (ação, configuração, execução, integração)
- **Análise Profunda**: Stack real, dependencies, scripts, variáveis de ambiente
- **Estrutura Pragmática**: Documentação organizada, sem genéricas, sem fictícias
- **Qualidade Editorial**: Sem marketing, sem suposições, sem invenções

### 🚨 Regras Críticas

1. **Nunca invente funcionalidades** — se não está no código, não documente
2. **Sem suposições arquiteturais** — documente apenas padrões explícitos
3. **Sem seções "padrão" vazias** — crie arquivos só se houver conteúdo real
4. **Sem invenção de boas práticas** — apenas o que está realmente implementado
5. **Acentuação obrigatória** — proibido caracteres ASCII simplificados

## Fluxo de Execução

### 1. Análise Estrutural (Read-Only)
O agente explora:
- Estrutura de pastas e convenções
- `package.json` — stack, dependências, scripts, versões
- `tsconfig.json`, `next.config.mjs`, etc. — configurações
- Presença de service workers, manifests PWA
- Estrutura de componentes React/Vue
- Testes (Jest, Vitest, Cypress, Playwright, etc.)
- Autenticação e middleware
- Integração com APIs (TOTVS, REST, GraphQL)
- Estado global (Redux, Zustand, Context, etc.)
- CI/CD, Docker, Dockerfile
- Lint/Format (ESLint, Prettier, etc.)
- Build tooling e otimizações
- SSR/SSG (se Next.js/Nuxt)
- i18n (internacionalização)
- Analytics e tracking
- Feature flags
- Segurança (CORS, CSP, autenticação)

### 2. Inventário de Documentação
Com base na análise, o agente determina:
- ✅ Quais arquivos devem ser criados em `/docs`
- ✅ Justificativa técnica para cada arquivo
- ✅ Conteúdo específico do projeto

### 3. Geração de Arquivos
Cria arquivo por arquivo em `/docs`:
- **architecture/overview.md** — Visão geral técnica
- **architecture/frontend-architecture.md** — Padrões implementados
- **architecture/state-management.md** — Como o estado é gerenciado
- **architecture/routing.md** — Sistema de rotas real
- **setup/environment.md** — Variáveis de ambiente existentes
- **setup/dependencies.md** — Dependências críticas e propósito
- **running/commands.md** — Scripts em package.json explicados
- **running/build-and-bundle.md** — Build, bundle, otimizações
- **testing/tests.md** — Framework de testes, configuração
- **testing/e2e.md** — Testes end-to-end (se existem)
- **api/api-integration.md** — Integração com APIs (TOTVS, terceiros)
- **api/contracts.md** — Tipos, DTOs, contracts
- **security/authentication.md** — Como funciona a autenticação
- **security/middleware.md** — Middleware implementado
- **security/data-protection.md** — Proteção de dados
- **pwa/pwa-setup.md** — Service worker, manifest, offline
- **pwa/service-worker.md** — Funcionamento do SW
- **performance/optimization.md** — Estratégias de performance reais
- **performance/lazy-loading.md** — Code splitting, lazy loading
- **styling/styling-architecture.md** — Tailwind, CSS Modules, etc.
- **devops/docker.md** — Docker, containerização
- **devops/ci-cd.md** — GitHub Actions, CI/CD real
- **troubleshooting/common-issues.md** — Problemas identificados no código

### 4. Atualização do README.md
Cria ou atualiza `README.md` técnico na raiz com:
- Visão geral objetiva (technical, não marketing)
- Stack identificada (React, Next.js, TypeScript, etc.)
- Versões e requisitos reais
- Setup local passo a passo
- Variáveis de ambiente necessárias
- Scripts disponíveis (explicados um a um)
- Como rodar em desenvolvimento
- Como gerar build
- Como rodar em produção (se aplicável)
- Testes (se existem)
- Estrutura de pastas resumida
- Troubleshooting baseado em pontos reais
- Contribuição (se documentada no projeto)

## Exemplo de Invocação

```
/webapp-frontend-documentation-generator
```

Ou com contexto adicional:

```
/webapp-frontend-documentation-generator Documentar arquitetura completa depois da refatoração de state management
```

## Referências de Sistema

- [System Prompt Detalhado](./references/system-prompt.md) — Instruções completas para o agente
- [Checklist de Análise](./references/analysis-checklist.md) — O que procurar em cada projeto

## Saída Garantida

A skill sempre entrega:

1. **PLANO DE DOCUMENTAÇÃO PROPOSTO**
   - Lista objetiva de arquivos será criados
   - Justificativa técnica breve (baseada no código)

2. **CONTEÚDO COMPLETO**
   - Cada arquivo `.md` em `/docs` completo
   - README.md atualizado completamente
   - Nenhuma seção omitida, nenhum resumo

3. **QUALIDADE**
   - Português com acentuação correta
   - 100% alinhado com o código real
   - Sem genéricos, sem fictícios, sem invenções

## Fluxo Típico

1. Agente carrega a skill via `/webapp-frontend-documentation-generator`
2. Explora repo em modo read-only (5-10 min análise)
3. Apresenta "PLANO DE DOCUMENTAÇÃO PROPOSTO"
4. Você valida ou ajusta o plano
5. Agente gera todos os arquivos
6. Salva em `/docs` + atualiza `/README.md`
7. Git commit automático (opcional)

## Limitações Conhecidas

- **Comentários no código vagos**: Se não há documentação interna clara, a saída reflete essa ambiguidade
- **Projetos muito antigos**: Pode haver padrões implícitos difíceis de detectar automaticamente
- **Markup complexo**: Se há invenção de patterns, skill marca como "não identificado"

---

**Última atualização**: 2026-04-06
**Versão**: 1.0
**Escopo**: Project



