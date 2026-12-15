# Checklist de Análise — O que Procurar em Cada Projeto

Use este checklist antes de gerar qualquer documentação.

## 1️⃣ Estrutura de Projeto

- [ ] Pasta raiz contém `package.json`?
- [ ] Existe pasta `src/`? Qual é a estrutura interna?
- [ ] Existe pasta `public/`? Conteúdo (assets, favicon)?
- [ ] Existem pastas de testes? (`test/`, `__tests__/`, `.test.ts`)
- [ ] Existe pasta de componentes? (`components/`, `src/components/`)
- [ ] Existe pasta de hooks? (`hooks/`, `src/hooks/`)
- [ ] Existe pasta de tipos? (`types/`, `src/types/`, `interfaces/`)
- [ ] Existe pasta de utilitários? (`utils/`, `lib/`, `helpers/`)
- [ ] Existe pasta de contextos? (`contexts/`, `store/`, `state/`)
- [ ] Existe pasta de páginas/rotas? (`pages/`, `app/`, `routes/`)

**Padrão Identificado**: ________________________

---

## 2️⃣ Stack de Tecnologia

### Framework Frontend
- [ ] React (versão: ___)
- [ ] Next.js (versão: ___, modo: SSR/SSG?)
- [ ] Vue (versão: ___)
- [ ] Angular (versão: ___)
- [ ] Svelte (versão: ___)
- [ ] Outro: _______________

### Linguagem
- [ ] TypeScript (tsconfig.json presente?)
- [ ] JavaScript puro
- [ ] JSX/TSX

### Package Manager
- [ ] npm
- [ ] yarn
- [ ] pnpm

**Stack Identificada**: ________________________

---

## 3️⃣ Dependências Críticas (package.json)

Procure por:

### HTTP/API
- [ ] `axios`, `fetch`, `node-fetch`, `got`?
- [ ] `SWR`, `react-query`, `@tanstack/react-query`?
- [ ] `graphql`, `apollo-client`, `urql`?

### Estado Global
- [ ] `redux`, `redux-toolkit`?
- [ ] `zustand`?
- [ ] `recoil`?
- [ ] `pinia` (Vue)?
- [ ] `mobx`?
- [ ] Apenas Context API?

### Roteamento
- [ ] `react-router-dom`?
- [ ] Next.js App Router ou Pages Router?
- [ ] `vue-router`?
- [ ] Sem roteamento?

### UI/Styling
- [ ] `tailwindcss`?
- [ ] `styled-components`?
- [ ] `emotion`?
- [ ] CSS Modules?
- [ ] SASS/SCSS?
- [ ] Bootstrap ou Material-UI?

### Autenticação
- [ ] `next-auth`?
- [ ] `auth0-react`?
- [ ] JWT custom?
- [ ] OAuth2?
- [ ] Servidor LDAP/SSO?

### Testes
- [ ] `jest`?
- [ ] `vitest`?
- [ ] `mocha`?
- [ ] `cypress`?
- [ ] `playwright`?
- [ ] `testing-library`?

### Linting/Formatting
- [ ] `eslint`?
- [ ] `prettier`?
- [ ] `husky`?
- [ ] `lint-staged`?

### Build/Bundling
- [ ] Webpack (config manual)?
- [ ] Vite?
- [ ] Turbopack?
- [ ] esbuild?
- [ ] Next.js (built-in)?

### PWA
- [ ] `workbox`?
- [ ] Service worker manual?
- [ ] `next-pwa`?

### Internacionalização
- [ ] `i18next`?
- [ ] `next-i18next`?
- [ ] `vue-i18n`?
- [ ] Custom i18n?

### Logging/Analytics
- [ ] `console` puro?
- [ ] Sentry?
- [ ] Google Analytics?
- [ ] Mixpanel, Amplitude?
- [ ] LogRocket?
- [ ] Custom analytics?

**Dependências Principais**: ________________________

---

## 4️⃣ Configurações

### TypeScript
- [ ] `tsconfig.json` existe?
  - [ ] `strict: true`?
  - [ ] `module`: commonjs/esnext?
  - [ ] `target`: es2020/es2022?

### Next.js (se aplicável)
- [ ] `next.config.js` ou `.mjs` existe?
  - [ ] Rewrites?
  - [ ] Redirects?
  - [ ] Env variables?
  - [ ] Custom webpack?

### Vite (se aplicável)
- [ ] `vite.config.ts` existe?
  - [ ] Plugins?
  - [ ] SSR config?
  - [ ] Build otimizações?

### ESLint
- [ ] `.eslintrc.json` ou `.eslintrc.js` existe?
- [ ] Qual config extends? (`next`, `react`, `airbnb`, custom?)

### Prettier
- [ ] `.prettierrc` ou `prettier.config.js` existe?
- [ ] Configuração padrão ou custom?

### Environment Variables
- [ ] `.env.example` ou `.env.local` com valores?
- [ ] Variáveis públicas (`NEXT_PUBLIC_*`, `VITE_*`)?
- [ ] API URLs configuráveis?
- [ ] Secrets (API keys, tokens)?

**Configurações Identificadas**: ________________________

---

## 5️⃣ Autenticação e Segurança

### Autenticação
- [ ] NextAuth.js? (middleware, providers, callbacks)
- [ ] JWT? (storage em localStorage/sessionStorage/cookies?)
- [ ] OAuth? (Google, GitHub, Azure AD?)
- [ ] Básica? (username/password)
- [ ] Integração com backend TOTVS? (Protheus, RM)

### Middleware
- [ ] Existe middleware customizado?
- [ ] Valida tokens?
- [ ] Redireciona não-autenticados?
- [ ] Controle de acesso por role?

### Proteção de Dados
- [ ] HTTPS? (assumido em produção?)
- [ ] CSP (Content Security Policy)?
- [ ] CORS configurado?
- [ ] Sanitização de inputs?
- [ ] Proteção contra XSS?
- [ ] CSRF tokens?
- [ ] Criptografia de dados sensíveis?

**Segurança Identificada**: ________________________

---

## 6️⃣ Testes

### Testes Unitários
- [ ] Jest? Vitest? Mocha?
- [ ] `*.test.ts` ou `*.spec.ts` encontrados?
- [ ] Teste de componentes React?
- [ ] Teste de funções utilitárias?
- [ ] Coverage configurado?

### Testes de Integração
- [ ] Testing Library? Enzyme?
- [ ] Mock de APIs?

### Testes E2E
- [ ] Cypress?
- [ ] Playwright?
- [ ] Puppeteer?
- [ ] Existem arquivos de teste E2E?

### Configuração de Testes
- [ ] `jest.config.js` com setup?
- [ ] `vitest.config.ts`?
- [ ] `cypress.config.ts`?
- [ ] GitHub Actions rodando testes?

**Testes Identificados**: ________________________

---

## 7️⃣ PWA e Service Worker

- [ ] `public/manifest.json` existe?
- [ ] `public/sw.js` ou service worker presente?
- [ ] `next-pwa` configurado?
- [ ] Support offline?
- [ ] Workbox configurado?
- [ ] Push notifications?
- [ ] Install prompts?

**PWA Identificado**: ________________________

---

## 8️⃣ Integração com APIs

### APIs Conhecidas
- [ ] API TOTVS Protheus? (REST, SOAP?)
- [ ] Outras APIs internas?
- [ ] APIs terceiros? (Stripe, SendGrid, etc.)
- [ ] GraphQL backend?
- [ ] REST backend?

### Integração Real
- [ ] Onde estão os clientes de API? (`api/`, `lib/api/`)
- [ ] Autenticação de API? (Bearer token, API key?)
- [ ] Error handling específico?
- [ ] Retry logic?
- [ ] Rate limiting?
- [ ] Cache de respostas?

**APIs Identificadas**: ________________________

---

## 9️⃣ CI/CD e Deployment

### CI/CD
- [ ] GitHub Actions workflow? (`.github/workflows/`)
- [ ] GitLab CI? (`.gitlab-ci.yml`)
- [ ] Jenkins?
- [ ] GitHub Actions rodando: testes, lint, build?

### Deployment
- [ ] Vercel (Next.js)?
- [ ] AWS (AppRunner, S3 + CloudFront, EC2)?
- [ ] Azure?
- [ ] Docker? (Dockerfile presente?)
- [ ] Docker-compose?
- [ ] Ambiente de staging?
- [ ] Ambiente de produção?

**CI/CD Identificado**: ________________________

---

## 🔟 Performance e Otimizações

### Otimizações Reais
- [ ] Code splitting identificado?
- [ ] Lazy loading de componentes?
- [ ] Otimização de imagens?
- [ ] Minificação automática?
- [ ] Tree shaking?
- [ ] Caching de assets?
- [ ] Preload/prefetch de recursos?

### Métricas
- [ ] Google Analytics?
- [ ] Sentry para performance?
- [ ] Web Vitals monitorados?

**Performance**: ________________________

---

## 1️⃣1️⃣ Observações Finais

### Padrões Implícitos Identificados
- Convenção de pastas: ________________________
- Padrão de componentes: ________________________
- Padrão de testes: ________________________
- Padrão de imports: ________________________

### Ambiguidades ou Lacunas
- [ ] Algo não claro? Listar: ________________________

### Pronto para Gerar Documentação?
- [ ] Análise completa
- [ ] Stack claramente identificado
- [ ] Arquivo `package.json` analisado
- [ ] Pronto para gerar plano

---

**Checklist concluído em**: __________________
**Agente responsável**: ________________________
