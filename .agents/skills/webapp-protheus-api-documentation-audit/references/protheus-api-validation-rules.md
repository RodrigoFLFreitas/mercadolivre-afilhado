# Guia de Validação: Estrutura, Rastreabilidade, Contrato e Acuracidade de API Protheus

## Objetivo

Validar os aspectos centrais da documentação técnica de APIs ADVPL/TLPP no Protheus:

1. Estrutura em padrão OpenAPI-like (Markdown)
2. Rastreabilidade endpoint -> código
3. Consistência de contrato (request/response/erros)
4. Acuracidade técnica Protheus (SX, SQL, parâmetros, autenticação)

Criticidade: 🟡 MÉDIA a 🔴 CRÍTICA (conforme categoria)

---

## Categoria C: Estrutura OpenAPI em Markdown

Criticidade: 🟡 MÉDIA

### Validação

#### C1: Seções mínimas obrigatórias

A documentação deve conter, no mínimo:

- Visão Geral
- Padrões Gerais
- Endpoints (com um bloco por endpoint)

Issue:
- Falta seção "Padrões Gerais"

Sugestão:
- Incluir seção com convenções de autenticação, paginação, códigos HTTP e formato de erro.

#### C2: Bloco completo por endpoint

Cada endpoint deve conter:

- Nome funcional
- Método HTTP
- Rota
- Arquivo fonte
- Função/classe
- Path params
- Query params
- Body request
- Response sucesso
- Response erro
- Regras de negócio e dependências

Issue:
- Endpoint sem referência de função/classe

Sugestão:
- Adicionar função/classe responsável ou marcar como `Não identificado no código`.

#### C3: Tratamento de campos incertos

Campos não comprovados em código devem estar explícitos como:

- `Não identificado no código`

Issue:
- Documento preenche método HTTP presumido sem evidência

Sugestão:
- Trocar valor por `Não identificado no código` e registrar lacuna para validação manual.

### Checklist

- [ ] Seções mínimas existem
- [ ] Todo endpoint tem bloco completo
- [ ] Campos não comprovados estão marcados corretamente

---

## Categoria D: Rastreabilidade Endpoint -> Código

Criticidade: 🔴 CRÍTICA

### Validação

#### D1: Endpoint documentado existe no código

Confirmar via análise manual de arquivos ADVPL/TLPP:

- `WSRESTFUL`
- `WSMETHOD`
- Rotas declaradas em classes/serviços REST

Issue:
- Endpoint descrito no markdown sem ocorrência no código

Sugestão:
- Remover endpoint da documentação ou incluir evidência de implementação real.

#### D2: Fonte técnica está corretamente referenciada

Cada endpoint deve apontar para:

- Arquivo fonte
- Função ou classe responsável

Issue:
- Arquivo informado não contém a implementação citada

Sugestão:
- Corrigir referência para o ponto real de implementação.

#### D3: Rota e método coincidem com implementação

Verificar se método HTTP e rota no documento batem com o código.

Issue:
- Documento indica `POST`, mas implementação está em `GET`

Sugestão:
- Corrigir método na documentação e revisar exemplos.

### Checklist

- [ ] Todo endpoint documentado tem evidência no código
- [ ] Arquivo/função-classe estão corretos
- [ ] Método e rota batem com a implementação

---

## Categoria E: Contrato de API (Request/Response/Erros)

Criticidade: 🔴 CRÍTICA

### Validação

#### E1: Request documentado de forma comprovável

Validar:

- Campos de body
- Tipos inferíveis
- Obrigatoriedade quando explícita
- Parametrizações de path/query

Issue:
- Body documentado com campos não localizados em parsing/validação

Sugestão:
- Remover campos não comprovados ou marcar como `Não identificado no código`.

#### E2: Response de sucesso coerente

Validar estrutura de retorno, status HTTP e conteúdo gerado.

Issue:
- Documento cita status 201 sem evidência de retorno correspondente

Sugestão:
- Ajustar status/resposta para o comportamento real observado no código.

#### E3: Response de erro e validações

Documentar erros reais:

- Mensagens
- Códigos HTTP
- Regras de validação que disparam falhas

Issue:
- Erros genéricos documentados sem base no tratamento real

Sugestão:
- Registrar apenas erros comprovados no fluxo de exceção/validação.

### Checklist

- [ ] Request está comprovado no código
- [ ] Response de sucesso está aderente
- [ ] Responses de erro refletem validações reais

---

## Categoria F: Acuracidade Técnica Protheus

Criticidade: 🔴 CRÍTICA

### Validação

#### F1: Consistência com integrações SX e SQL

Quando mencionado no documento, validar uso real de:

- Tabelas SX/alias
- Consultas SQL (embedded SQL ou TCQuery)
- Regras por filial/ambiente

Issue:
- Tabela SX citada no documento não aparece no fluxo do endpoint

Sugestão:
- Corrigir tabela/dependência ou remover menção.

#### F2: Autenticação e headers

Validar mecanismos realmente aplicados:

- Headers obrigatórios
- Token/chave
- Middleware/rotina externa de autenticação

Issue:
- Documento exige header não validado em código

Sugestão:
- Ajustar requisitos de autenticação para o comportamento real.

#### F3: Regras de negócio

Regras declaradas devem existir de forma explícita no código.

Issue:
- Regra descrita no markdown não encontrada em validações/fluxos

Sugestão:
- Remover afirmação ou incluir somente regra comprovada.

### Checklist

- [ ] SX/SQL citados batem com implementação
- [ ] Autenticação/headers estão corretos
- [ ] Regras de negócio são comprováveis

---

## Score por Categoria

Sugestão de cálculo:

- C Estrutura: (itens C conformes / total C) x 100
- D Rastreabilidade: (itens D conformes / total D) x 100
- E Contrato: (itens E conformes / total E) x 100
- F Acuracidade: (itens F conformes / total F) x 100

Score final recomendado:

Score Final = (A x 20% + B x 20% + C x 15% + D x 20% + E x 15% + F x 10%)

Status sugerido:

- ✅ APROVADO: >= 85 e sem issue crítica
- ⚠️ REQUER AÇÕES: 70-84 ou com issue crítica
- 🔴 CRÍTICO: < 70 ou múltiplas críticas graves
