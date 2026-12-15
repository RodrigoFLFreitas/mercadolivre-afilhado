# Checklist de Análise Técnica Backend

## Antes de Gerar Documentação

Use este checklist para mapear completamente o projeto e decidir quais documentos criar.

---

## 1. Estrutura da Aplicação

### Framework e Arquitetura

- [ ] Framework identificado (NestJS, Express, Fastify, etc.)
- [ ] Versão do framework (extrair de `package.json`)
- [ ] Padrão arquitetural (Modular Monolith, Microservices, etc.)
- [ ] Estrutura de pastas compreendida

### Módulos NestJS

- [ ] Listar todos os módulos principais
- [ ] Identificar dependências entre módulos
- [ ] Mapear módulos de negócio vs. técnicos

### Controllers

- [ ] Listar controllers principais
- [ ] Rotas identificadas
- [ ] HTTP verbs utilizados (GET, POST, PUT, DELETE, etc.)
- [ ] Parâmetros de rota documentados

### Services

- [ ] Listar serviços principais
- [ ] Lógica de negócio identificada
- [ ] Dependências de serviço (injeção de dependência)

### DTOs e Validação

- [ ] Identificar DTOs/Schemas
- [ ] Validação implementada (class-validator, Zod, etc.)
- [ ] Pipes de validação customizados

### Entities/Models

- [ ] Mapear entities/models principais
- [ ] Relacionamentos entre entities
- [ ] Decoradores de banco de dados

### Middleware, Guards, Interceptors, Filters

- [ ] Middleware customizado identificado
- [ ] Guards de autenticação/autorização
- [ ] Interceptors (logging, transformação, etc.)
- [ ] Exception Filters customizados

---

## 2. Configuração da Aplicação

### main.ts / Entry Point

- [ ] Bootstrap procedure compreendido
- [ ] Swagger/OpenAPI configurado?
- [ ] Middleware global aplicado?
- [ ] Listeners globais registrados?

### AppModule

- [ ] Módulos importados listados
- [ ] Providers globais identificados
- [ ] Controladores globais
- [ ] Configuração de ambiente

### Configuração e Ambiente

- [ ] `package.json` analisado (scripts, dependências)
- [ ] `tsconfig.json` analisado
- [ ] `.env` e `.env.example` identificados
- [ ] Variáveis de ambiente críticas documentadas

---

## 3. Infraestrutura de Dados

### ORM/Acesso a Dados

- [ ] ORM utilizado identificado (Prisma, TypeORM, Sequelize, Mongoose, etc.)
- [ ] Versão do ORM
- [ ] Configuração identificada

### Banco de Dados

- [ ] Tipo de banco (PostgreSQL, MySQL, MongoDB, etc.)
- [ ] Versão do banco
- [ ] Conexão configurada
- [ ] Connection pooling configurado?

### Migrations

- [ ] Pasta de migrations localizada
- [ ] Padrão de naming das migrations
- [ ] Como executar migrations
- [ ] Como reverter migrations

### Seeds

- [ ] Seeds existem?
- [ ] Dados iniciais utilizados
- [ ] Como executar seeds

---

## 4. Segurança

### Autenticação

- [ ] Tipo de autenticação (JWT, OAuth, Session, etc.)
- [ ] JWT: configuração da chave, expiração, refresh tokens?
- [ ] OAuth: provedores configurados?
- [ ] Session: armazenamento de sessão?
- [ ] Login endpoint documentado
- [ ] Logout endpoint documentado

### Autorização

- [ ] RBAC (Role-Based Access Control) implementado?
- [ ] Roles identificadas
- [ ] Permissões por role
- [ ] Guards de autorização

### CORS / CSRF

- [ ] CORS configurado?
- [ ] Origens permitidas
- [ ] CSRF proteção implementada?

### Validação de Input

- [ ] DTOs com validação
- [ ] Pipes de validação
- [ ] Sanitização de input

### Senhas e Dados Sensíveis

- [ ] Hashing de senhas (bcrypt, argon2, etc.)
- [ ] Dados sensíveis em `.env`
- [ ] Secret key configurada

---

## 5. APIs e Documentação

### Swagger/OpenAPI

- [ ] Swagger configurado?
- [ ] Rota do Swagger documentada (`/api/docs`, `/api-docs`, etc.)
- [ ] Controllers com `@ApiOperation`, `@ApiResponse`?
- [ ] DTOs estruturados para documentação automática?

### Versionamento de API

- [ ] APIs versionadas (`/v1`, `/v2`, etc.)?
- [ ] Estratégia de versionamento documentada

### Error Handling

- [ ] Exception Filter customizado?
- [ ] Códigos de erro padronizados?
- [ ] Error responses estruturadas?

---

## 6. Infraestrutura Adicional

### Cache

- [ ] Cache implementado (Redis, em-memory)?
- [ ] Estratégia de cache documentada?
- [ ] TTL configurado?
- [ ] Invalidação de cache?

### Filas/Message Queues

- [ ] Filas utilizadas (Bull, RabbitMQ, AWS SQS)?
- [ ] Jobs identificados
- [ ] Retry logic?
- [ ] Dead letter queue?

### Eventos

- [ ] Event emitters/listeners?
- [ ] Event system (NestJS Event Emitter, etc.)?
- [ ] Eventos principais identificados

### WebSockets

- [ ] WebSockets implementados?
- [ ] Socket.io ou ws?
- [ ] Eventos socket documentados?

### Microservices/IPC

- [ ] Microservices pattern utilizado?
- [ ] Comunicação entre serviços (gRPC, REST, etc.)?
- [ ] Service discovery?

---

## 7. Observabilidade

### Logging

- [ ] Logger implementado (bunyan, pino, winston, etc.)?
- [ ] Níveis de log (debug, info, warn, error)?
- [ ] Formato de log estruturado?
- [ ] Rotação de logs?

### Monitoring

- [ ] Monitoring implementado?
- [ ] Métricas coletadas?
- [ ] Dashboard disponível?

### APM/Tracing

- [ ] APM configurado (DataDog, New Relic, etc.)?
- [ ] Distributed tracing?

---

## 8. DevOps

### Docker

- [ ] `Dockerfile` existe?
- [ ] `docker-compose.yml` para desenvolvimento/produção?
- [ ] Multi-stage build?
- [ ] Ambiente mapeado corretamente?

### CI/CD

- [ ] GitHub Actions / GitLab CI configurado?
- [ ] Pipeline automatizado?
- [ ] Testes rodando no CI?
- [ ] Deploy automatizado?

### Environment

- [ ] Desenvolvimento vs. Produção diferenciado?
- [ ] Feature flags?

---

## 9. Testes

### Unit Tests

- [ ] Testes unitários existem?
- [ ] Coverage adequado?
- [ ] Framework utilizado (Jest, Mocha, etc.)?
- [ ] Localization (@testing-library, sinon, etc.)?

### Integration Tests

- [ ] Testes de integração existem?
- [ ] Banco de dados de teste configurado?
- [ ] Fixtures/seeders para testes?

### E2E Tests

- [ ] Testes end-to-end existem?
- [ ] Framework utilizado (Cypress, Playwright, SuperTest)?
- [ ] Cobertura de fluxos principais?

### Performance Tests

- [ ] Testes de performance?
- [ ] Load testing?

---

## 10. Estrutura de Monorepo (se aplicável)

- [ ] Monorepo identificado?
- [ ] Tool utilizada (npm workspaces, Yarn, Pnpm, Nx, Lerna)?
- [ ] Packages/apps separados?
- [ ] Dependências entre packages?
- [ ] Build process para monorepo?

---

## 11. Dependências Externas

- [ ] APIs externas integradas?
- [ ] Rate limiting?
- [ ] Retry logic para integrações?
- [ ] Webhooks implementados?

---

## Decisão: O que Documentar?

Após completar este checklist:

1. **Para cada item marcado**: criar um documento
2. **Para cada item não marcado**: pular
3. **Para itens incertos**: marcar como "Não identificado no código"

Exemplo:

- ✅ ORM utilizado: Prisma → **Criar** `/docs/database/models-and-entities.md`
- ❌ WebSockets não implementados → **Pular** documentação de WebSockets
- ❓ Cache não identificado claramente → **Marcar** como não identificado

---

## Status de Investigação

Use este formato para rastrear:

```
[ ] Analisado
[?] Incerto - verificar em (arquivo/pasta)
[✗] Não aplicável ao projeto
[✓] Documentar
```

---

## Próximo Passo

Após completar o checklist, gerar o **PLANO DE DOCUMENTAÇÃO PROPOSTO** antes de criar os arquivos.
