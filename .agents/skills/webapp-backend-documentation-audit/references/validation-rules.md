# Guia de Validação: Estrutura, Linking, Redundância e Acuracidade

## Objetivo

Validar 4 aspectos críticos de documentação backend:
1. **Estrutura** — organização de arquivos e pastas
2. **Linking** — navegação entre documentos
3. **Redundância** — evitar duplicação
4. **Acuracidade** — correspondência com código real

**Criticidade**: 🟡 MÉDIA → 🔴 CRÍTICA (depende do aspecto)

---

## Categoria C: Estrutura

**Criticidade**: 🟡 MÉDIA (impacto na navegabilidade)

### Validação

#### C1: README na Raiz de /docs

✓ Arquivo `README.md` ou `index.md` existe em `/docs`
✓ Contém visão geral e índice de seções

**Issue**: Falta README em `/docs`
**Sugestão**: Criar `/docs/README.md` com índice de seções

---

#### C2: Subpastas Organizadas por Tema

Estrutura esperada (se funcionalidade existe no projeto):

```
/docs
  /architecture        → Se projeto tem múltiplos módulos
  /setup               → Se há configuração necessária
  /running             → Se há operação/CLI
  /api                 → Se há endpoints/Controllers
  /database            → Se usa banco de dados
  /security            → Se tem autenticação/autorização
  /infrastructure      → Se usa Docker/CI-CD
  /messaging           → Se usa filas/eventos
  /cache               → Se usa cache
  /testing             → Se tem testes
```

✓ Pastas existem apenas para funcionalidades **realmente presentes** no projeto
✓ Nenhuma pasta vazia

**Issue**: Existe `/docs/messaging/` mas projeto não usa filas
**Sugestão**: Remover pasta `/docs/messaging/`

**Issue**: `/docs/security/` existe vazio (zero arquivos)
**Sugestão**: Remover pasta ou preencher com conteúdo

---

#### C3: Cada Arquivo Tem Propósito Claro

✓ Cada `.md` cumpre função específica (não é redundante)
✓ Descrição clara do que arquivo documenta

**Issue**: Arquivo `/docs/api/webhooks.md` mas projeto não tem webhooks
**Sugestão**: Remover arquivo (código não inclui webhooks)

**Issue**: Arquivo `/docs/architecture/patterns.md` não é mencionado em nenhum lugar
**Sugestão**: Adicionar referência em `/docs/architecture/README.md` ou remover

---

### Checklist

- [ ] `/docs/README.md` existe com índice
- [ ] Pastas existem apenas para funcionalidades reais
- [ ] Nenhuma pasta vazia
- [ ] Todo arquivo tem propósito claro

---

## Categoria D: Linking e Navegação

**Criticidade**: 🟡 MÉDIA (impacto na experiência)

### Validação

#### D1: Links Internos Usam Caminhos Relativos

✓ Links são **caminhos relativos**: `[texto](../api/controllers.md)`
✓ Nunca URLs absolutos: `[texto](/docs/api/controllers.md)` ❌
✓ Nunca URLs externas para documentos internos

**Issue**: Link absoluto em `docs/setup/environment.md:12`
```markdown
[Autenticação](/docs/security/authentication.md)  ❌
```
**Sugestão**:
```markdown
[Autenticação](../security/authentication.md)  ✅
```

---

#### D2: Links Apontam para Arquivos Existentes

✓ Verificar que arquivo referenciado **realmente existe**

**Issue**: Link quebrado em `docs/api/controllers.md:8`
```markdown
[DTOs](../api/dtos.md)  ❌ (arquivo é dtos-and-validation.md)
```
**Sugestão**:
```markdown
[DTOs](./dtos-and-validation.md)  ✅
```

**Como validar**: 
- Buscar por arquivo referenciado
- Confirmar path relativo correto

---

#### D3: Seção "Veja também" com Links Relacionados

✓ Todo arquivo tem seção "Veja também" (ou "Referências relacionadas")
✓ Contém 3-7 links para documentos relacionados
✓ Links são relevantes, não aleatórios

**Issue**: Arquivo `docs/api/controllers.md` sem "Veja também"
**Sugestão**: Adicionar ao final:
```markdown
## Veja também

- [DTOs e Validação](./dtos-and-validation.md)
- [Error Handling](./error-handling.md)
- [Autenticação e Guards](../security/authentication.md)
```

---

#### D4: Sem Links Excessivos

✓ Máximo ~10 links por arquivo (caso contrário, documentação fragmentada)

**Issue**: Arquivo `docs/architecture/overview.md` com 25 links
**Sugestão**: Consolidar informação ou considerar se arquivo é muito longo

---

#### D5: Links Têm Texto Descritivo

✓ Texto deve indicar o que será encontrado
✓ Nunca: "clique aqui", "veja", "link"

**Issue**:
```markdown
Para mais informação [clique aqui](../api/controllers.md)
```
**Sugestão**:
```markdown
Para mais informação sobre [Controllers](../api/controllers.md)
```

---

### Checklist

- [ ] Links internos usam caminhos relativos
- [ ] Nenhum link quebrado (arquivo existe)
- [ ] Todo arquivo tem seção "Veja também"
- [ ] Max 10 links por arquivo
- [ ] Texto de link é descritivo

---

## Categoria E: Redundância

**Criticidade**: 🟡 MÉDIA (impacto na manutenção)

### Validação

#### E1: Sem Conceitos Duplicados

✓ Mesmos conceitos/explicações não aparecem em múltiplos arquivos
✓ Buscar por termos-chave em todos os arquivos

**Exemplo**: Termo "validação" em ambos arquivos:
- `docs/api/controllers.md` — explica validação em Controllers
- `docs/api/dtos-and-validation.md` — re-explica validação

**Issue**: Redundância encontrada
```markdown
# Em controllers.md (linha 12):
"Validação ocorre quando DTO é criado"

# Em dtos-and-validation.md (linha 8):
"Validação ocorre quando DTO é instanciado"
```
**Sugestão**: Uma referencia a outra:
```markdown
# Em controllers.md:
Validação de entrada é automática via [DTOs](../api/dtos-and-validation.md).

# Em dtos-and-validation.md:
DTOs são usados em todos os [Controllers](./controllers.md).
```

---

#### E2: Explicação Completa em Um Único Local

✓ Se conceito é explicado, explica uma vez
✓ Outros documentos referenciam via link

**Issue**: Fluxo de autenticação descrito em:
- `docs/security/authentication.md` (200 linhas)
- `docs/setup/environment.md` (50 linhas — cópia simplificada)
- `docs/api/guards.md` (80 linhas — cópia com detalhes API)

**Sugestão**: Consolidar tudo em `docs/security/authentication.md`, outros arquivos linkam lá.

---

#### E3: Sem Copy-Paste de Explicações

✓ Se mesma explicação aparece em 2 lugares, consolidar

**Busca**: Pegar parágrafo e buscar em todos arquivos

---

### Checklist

- [ ] Nenhum conceito duplicado entre arquivos
- [ ] Explicação completa em um único local
- [ ] Sem cópias de texto entre arquivos

---

## Categoria F: Acuracidade

**Criticidade**: 🔴 CRÍTICA (impacto na confiança)

### Validação

#### F1: Nomes de Módulos Correspondem ao Código

✓ Se documenta "UserModule", confirmar que existe `user.module.ts` ou similar

**Issue**: Documenta "AuthenticationModule" 
```markdown
# Em docs/security/authentication.md
"O AuthenticationModule gerencia autenticação"
```
Mas no código é `AuthModule`

**Sugestão**: Buscar no workspace por `*auth*module*` e confirmar nome real

---

#### F2: Paths de Arquivos Existem

✓ Se documenta `src/modules/user/user.controller.ts`, confirmar que existe

**Issue**: Referencia `src/auth/LoginController.ts` pero arquivo real é `src/auth/controller/LoginController.ts`

**Sugestão**: Buscar em workspace e atualizar path

---

#### F3: Nomes de Classes/Funções Correspondem

✓ Se documenta função `validateEmail()`, confirmar que existe com esse nome

**Issue**: Documenta `checkEmail()` mas função real é `validateEmail()`

**Sugestão**: Atualizar documentação para nome real

---

#### F4: Exemplos de Código São Válidos

✓ Sintaxe is válida para linguagem especificada
✓ Exemplos não mostram código obsoleto ou errado

**Issue**: Exemplo TypeScript inválido:
```typescript
const user: User = {
  name: "John"
  age: 30  ❌ falta vírgula
}
```
**Sugestão**: Corrigir para sintaxe válida

---

#### F5: Configurações Correspondem ao Código Real

✓ Se documenta env var `DB_HOST`, confirmar que código a usa

**Issue**: Documenta env var `DATABASE_URL` mas código usa `DB_URL`

**Sugestão**: Buscar em `main.ts`, `*config*` por padrão real

---

#### F6: Nenhuma Funcionalidade Descrita que Não Existe

✓ Validar que funcionalidades documentadas existem no projeto

**Issue**: Documenta "Rate Limiting via Redis" mas projeto não tem Redis configurado

**Sugestão**: Remover documento ou confirmar que funcionalidade existe

---

### Processo de Acuracidade

1. **Amostragem**: Para arquivos > 5, validar 20% dos claims (nomes, paths, configs)
2. **Busca em workspace**: Usar `grep`, `find`, search de editor
3. **Validação de sintaxe**: Executar exemplos de código se possível
4. **Confirmação com code**: Ler arquivo real e comparar com documentação

---

### Checklist

- [ ] Nomes de módulos correspondem ao código
- [ ] Paths de arquivos existem
- [ ] Nomes de classes/funções correspondem
- [ ] Exemplos de código são válidos
- [ ] Configurações (env vars, MV params) correspondem
- [ ] Nenhuma funcionalidade descrita que não existe

---

## Score de Estrutura/Linking/Redundância/Acuracidade

Calcular separadamente:

**Estrutura**: (Pastas corretas × 3 + Arquivos com propósito × 1) / 4
**Linking**: (Links relativos × 1 + Links existem × 1 + "Veja também" × 1 + Links descritivos × 1) / 4
**Redundância**: (Sem duplicação × 1 + Consolidação × 1) / 2
**Acuracidade**: (Nomes × 1 + Paths × 1 + Exemplos × 1 + Configs × 1 + Funcionalidades × 1) / 5

**Score Final (F)** = Média dos 4 scores

Considerar aprovado se **≥ 85%**.

