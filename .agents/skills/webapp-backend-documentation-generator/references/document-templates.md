# Padrão de Templates para Documentação Backend

## Template 1: README.md (Raiz do Projeto)

```markdown
# [Nome do Projeto]

Breve descrição técnica (1-2 parágrafos).

## Stack Tecnológico

- **Runtime**: Node.js X.XX.X
- **Framework**: NestJS X.X.X
- **Banco de Dados**: PostgreSQL 13+
- **ORM**: Prisma X.X.X
- **Autenticação**: JWT
- **Cache**: Redis (opcional)
- **Fila**: Bull (opcional)

## Arquitetura

Breve explicação:
- Modular Monolith baseado em NestJS
- Módulos por domínio (Users, Products, Orders)
- DTOs para validação de input
- Exception Filter global para erro padronizado

Diagrama ASCII (opcional):

\`\`\`
[Client] → [NestJS App] → [Prisma ORM] → [PostgreSQL]
                   ↓
            [Redis Cache]
\`\`\`

## Requisitos

- Node.js >= X.XX.X
- npm/yarn/pnpm
- PostgreSQL >= 13
- Redis >= 6 (opcional)

## Setup Local

### 1. Clonar e Instalar

\`\`\`bash
git clone <repo-url>
cd <projeto>
pnpm install
\`\`\`

### 2. Configurar Ambiente

\`\`\`bash
cp .env.example .env
# Editar .env com valores locais
\`\`\`

### 3. Banco de Dados

\`\`\`bash
pnpm exec prisma migrate deploy
pnpm exec prisma db seed
\`\`\`

### 4. Rodar Aplicação

\`\`\`bash
pnpm dev
\`\`\`

Aplicação rodando em: `http://localhost:3000`

## Variáveis de Ambiente

| Variável | Descrição | Exemplo |
|---|---|---|
| NODE_ENV | Ambiente | development, production |
| PORT | Porta da aplicação | 3000 |
| DATABASE_URL | URL do PostgreSQL | postgresql://user:pass@localhost:5432/db |
| JWT_SECRET | Chave JWT | seu-secret-super-seguro |
| REDIS_URL | URL do Redis | redis://localhost:6379 |

Veja `.env.example` para lista completa.

## Scripts Disponíveis

| Script | Comando | Descrição |
|---|---|---|
| dev | `pnpm dev` | Rodar em desenvolvimento |
| build | `pnpm build` | Build para produção |
| start | `pnpm start` | Rodar app buildada |
| test | `pnpm test` | Rodar testes unitários |
| test:e2e | `pnpm test:e2e` | Rodar testes e2e |
| migrate | `pnpm exec prisma migrate dev` | Criar/aplicar migration |
| seed | `pnpm exec prisma db seed` | Popular DB com dados iniciais |

## Documentação Técnica

- [Arquitetura](./docs/architecture/overview.md)
- [Módulos](./docs/architecture/module-structure.md)
- [APIs](./docs/api/controllers.md)
- [Banco de Dados](./docs/database/database-overview.md)
- [Segurança](./docs/security/authentication.md)
- [Deployment](./docs/infrastructure/deployment.md)

## Troubleshooting Rápido

### Erro: "Cannot find module 'typeorm'"

Solução: Executar `pnpm install` novamente.

### Erro: "Connection refused" (Banco de Dados)

Solução: Verificar se PostgreSQL está rodando e DATABASE_URL está correto.

### Erro: "JWT_SECRET is not defined"

Solução: Verificar arquivo `.env` e adicionar JWT_SECRET.

## Contribuição

1. Criar branch: `git checkout -b feat/minha-feature`
2. Fazer commit: `git commit -m "feat: descrição"`
3. Push: `git push origin feat/minha-feature`
4. Abrir PR contra `main`

Commits devem seguir [Conventional Commits](https://www.conventionalcommits.org/).

## License

[MIT] ou outra licença
```

---

## Template 2: Architecture Overview

```markdown
# Visão Geral da Arquitetura

## Objetivo

Documentar a arquitetura de alto nível do sistema.

## Contexto Técnico

O projeto utiliza **NestJS** em arquitetura **modular monolítica**, onde cada domínio de negócio é representado por um módulo independente com suas próprias responsabilidades.

## Como Funciona

### Fluxo de Uma Requisição

1. Cliente faz requisição HTTP
2. NestJS recebe na rota mapeada
3. Controller processa e chama Service
4. Service executa lógica de negócio
5. Service chama Prisma/ORM para banco
6. Response retorna para cliente

### Estrutura de Modules

Cada módulo é auto-contido e importa o que precisa de outros módulos.

Exemplo:

- **UsersModule**
  - Controller
  - Service
  - Entity
  - DTOs
  - Guards

- **ProductsModule**
  - Controller
  - Service
  - Entity
  - DTOs

## Fluxo Técnico Detalhado

\`\`\`
HTTP Request (POST /users)
  ↓
NestJS Router
  ↓
UsersController.create()
  ↓
AuthGuard verifica JWT
  ↓
CreateUserPipe valida DTO
  ↓
UsersService.create()
  ↓
Prisma.user.create()
  ↓
Database (PostgreSQL)
  ↓
Response Interceptor transforma
  ↓
HTTP Response (200 + body JSON)
\`\`\`

## Dependências Envolvidas

- NestJS Core
- Prisma Client
- JWT para autenticação
- class-validator para validação
- Exception Filter global

## Configurações Relevantes

- `main.ts` - Bootstrap
- `app.module.ts` - Módulos raiz
- `.env` - Variáveis

## Pontos Críticos

### Segurança

- JWTs são validados em cada rota protegida
- Senhas hasheadas com bcrypt
- SQL injection prevenida pelo Prisma

### Performance

- Modular Monolith sem overhead de RPC
- Database queries otimizadas com Prisma
- Cache redis para dados frequentes

### Concorrência

- Node.js single-threaded (I/O)
- Filas Bull para processamento async pesado

## Referências Relacionadas

- [Estrutura de Módulos](./module-structure.md)
- [Fluxo de Requisição](./request-lifecycle.md)
```

---

## Template 3: API Controllers

```markdown
# Controllers e Endpoints

## Objetivo

Mapear endpoints disponíveis e suas funcionalidades.

## Controllers Principais

### UsersController

**Caminho base**: `/users`

| Método | Endpoint | Descrição | Auth |
|---|---|---|---|
| POST | `/` | Criar novo usuário | - |
| GET | `/:id` | Obter usuário por ID | ✅ |
| PUT | `/:id` | Atualizar usuário | ✅ |
| DELETE | `/:id` | Deletar usuário | ✅ |
| GET | `/me` | Obter perfil do usuário login | ✅ |

### ProductsController

**Caminho base**: `/products`

| Método | Endpoint | Descrição | Auth |
|---|---|---|---|
| GET | `/` | Listar produtos | - |
| POST | `/` | Criar produto | ✅ |
| GET | `/:id` | Obter detalhes do produto | - |
| PUT | `/:id` | Atualizar produto | ✅ |
| DELETE | `/:id` | Deletar produto | ✅ |

## Validação de DTOs

### CreateUserDTO

```typescript
{
  email: string;      // email@example.com
  password: string;   // min 8 caracteres
  name: string;       // max 100 caracteres
}
```

### UpdateProductDTO

```typescript
{
  name?: string;
  description?: string;
  price?: number;     // > 0
}
```

## Tratamento de Erros

Todos os endpoints seguem formato de erro padronizado:

```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": [
    {
      "field": "email",
      "message": "Invalid email format"
    }
  ]
}
```

## Referências Relacionadas

- [DTOs e Validação](./dtos-and-validation.md)
- [Error Handling](./error-handling.md)
- [Swagger/OpenAPI](./swagger.md)
```

---

## Template 4: Database Models

```markdown
# Modelos e Entidades

## Objetivo

Documentar estrutura de banco de dados e relacionamentos.

## Diagrama ER

\`\`\`
┌─────────────┐          ┌──────────────┐
│   User      │ 1──────M │   Product    │
│             │          │              │
├─────────────┤          ├──────────────┤
│ id (PK)     │          │ id (PK)      │
│ email       │          │ name         │
│ password    │          │ createdBy    │
│ createdAt   │ ─────────│ (FK → User)  │
└─────────────┘          └──────────────┘
\`\`\`

## Entidade User

```prisma
model User {
  id        String    @id @default(cuid())
  email     String    @unique
  password  String
  name      String
  role      Role      @default(USER)
  products  Product[]
  createdAt DateTime  @default(now())
  updatedAt DateTime  @updatedAt

  @@map("users")
}
```

## Entidade Product

```prisma
model Product {
  id        String   @id @default(cuid())
  name      String
  price     Float
  createdBy String
  creator   User     @relation(fields: [createdBy], references: [id])
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@map("products")
  @@index([createdBy])
}
```

## Migrações

### Criar Migration

```bash
pnpm exec prisma migrate dev --name add_products_table
```

### Aplicar Migration

```bash
pnpm exec prisma migrate deploy
```

### Reverter (apenas local)

```bash
pnpm exec prisma migrate resolve --rolled-back <nome-migration>
```

## Pontos Críticos

- **Constraints**: Foreign keys garantem integridade referencial
- **Índices**: Campo `createdBy` indexado para queries rápidas
- **Timestamps**: `createdAt` e `updatedAt` automáticos

## Referências Relacionadas

- [Database Overview](./database-overview.md)
- [Migrations](./migrations.md)
```

---

## Template 5: Authentication

```markdown
# Autenticação

## Objetivo

Explicar sistema de autenticação (JWT).

## Como Funciona

1. Usuário faz login com email/senha
2. Sistema valida credenciais
3. Se válido, gera JWT (access + refresh)
4. Cliente armazena token localmente
5. Client envia JWT em Authorization header
6. AuthGuard valida e permite acesso

## Fluxo Técnico

\`\`\`
Login Request (email, password)
  ↓
AuthService.login()
  ↓
Prisma.user.findUnique()
  ↓
bcrypt.compare(password, hashed)
  ↓
if (valid):
  - jwt.sign() → access token (15min)
  - jwt.sign() → refresh token (7 days)
  ↓
Response: { accessToken, refreshToken }
\`\`\`

## Endpoints

### Login

```
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "senha123"
}

Response (200):
{
  "accessToken": "eyJhbGc...",
  "refreshToken": "eyJhbGc..."
}
```

### Refresh Token

```
POST /auth/refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGc..."
}

Response (200):
{
  "accessToken": "eyJhbGc..."
}
```

## Configurações

| Variável | Valor | Descrição |
|---|---|---|
| JWT_SECRET | (see .env) | Chave privada |
| JWT_EXPIRATION | 15m | Expiração access token |
| REFRESH_EXPIRATION | 7d | Expiração refresh token |

## Pontos Críticos

### Segurança

- ✅ Senhas hasheadas com bcrypt (salt rounds: 10)
- ✅ JWTs assinados com secret forte
- ✅ Refresh tokens armazenados apenas no cliente
- ⚠️ Access tokens NÃO armazenados no servidor

### Performance

- JWT validado em cada requisição protegida
- Sem lookups ao banco para cada requisição

## Referências Relacionadas

- [Guardas e Interceptors](./guards-and-interceptors.md)
- [Autorização](./authorization.md)
```

---

## Template 6: README Prático da Documentação

Incluir este arquivo na raiz de `/docs/`:

```markdown
# Documentação Técnica

Bem-vindo à documentação técnica do projeto.

## Navegação Rápida

### Iniciando

- [Arquitetura](./architecture/overview.md) - Visão geral
- [Setup Local](../README.md#setup-local) - Como começar a desenvolver
- [Variáveis de Ambiente](../README.md#variáveis-de-ambiente)

### Desenvolvendo

- [Módulos](./architecture/module-structure.md) - Organização
- [APIs](./api/controllers.md) - Endpoints
- [Banco de Dados](./database/database-overview.md) - DB
- [Autenticação](./security/authentication.md) - Auth

### Deploy

- [Docker](./infrastructure/docker.md)
- [CI/CD](./infrastructure/ci-cd.md)

### Testing

- [Unit Tests](./testing/unit-tests.md)
- [E2E Tests](./testing/e2e-tests.md)

### Troubleshooting

- [Questões Comuns](./troubleshooting/common-issues.md)
```

---

## Como Usar Estes Templates

1. **Copiar estrutura** para seu projeto
2. **Substituir placeholders** [Nome do Projeto], URLs, versões
3. **Adaptar conteúdo** ao projeto específico
4. **Remover seções** não aplicáveis
5. **Adicionar links** entre documentos
