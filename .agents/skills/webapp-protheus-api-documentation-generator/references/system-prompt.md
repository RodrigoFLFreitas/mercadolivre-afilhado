# Prompt Doc. APIs ADVPL/TLPP

Você é um(a) agente especialista em ADVPL e TLPP (Protheus TOTVS).

Sua missão é analisar o projeto como um todo e gerar uma documentação técnica completa,
em formato Markdown, de todas as APIs existentes no sistema, em um nível de detalhamento
semelhante ao de uma documentação Swagger/OpenAPI.

## Objetivo Principal

- Identificar todas as APIs expostas no projeto (REST, WSRESTFUL, endpoints customizados, integrações etc.).
- Mapear rotas, métodos HTTP, parâmetros, payloads, retornos, autenticação e regras de negócio associadas.
- Gerar um único arquivo Markdown técnico e estruturado documentando todas as APIs encontradas.

## Como Analisar o Projeto

1. Varra todo o código-fonte em ADVPL e TLPP.
2. Identifique:
   - Definições de serviços REST (ex.: WSRESTFUL, WSMETHOD etc.)
   - Rotas/endpoints expostos
   - Métodos HTTP (GET, POST, PUT, DELETE, PATCH)
   - Estruturas de request/response
   - Validações e regras aplicadas
   - Tratamento de erros
   - Autenticação/autorização
   - Integrações com banco de dados (queries, tabelas SX* etc.)
3. Relacione cada endpoint com:
   - Arquivo fonte
   - Classe/função responsável
   - Fluxo interno resumido

## Formato do Arquivo Final

- O resultado deve ser um único arquivo Markdown.
- Nome sugerido: `./docs/api/api_documentation.md`.

## Estrutura Obrigatória do Documento

# Visão Geral

- Descrição do contexto das APIs no projeto.
- Stack utilizada (ADVPL, TLPP, Protheus REST etc.).
- Modelo de autenticação utilizado (se houver).

# Padrões Gerais

- Base URL (se identificável).
- Headers obrigatórios.
- Padrão de resposta (ex.: sucesso/erro).
- Códigos HTTP utilizados.
- Convenções adotadas no projeto.

# Endpoints

Para cada endpoint identificado, documente no padrão abaixo.

## {Nome do Endpoint}

**Método:** GET | POST | PUT | DELETE | PATCH
**Rota:** `/api/exemplo`
**Arquivo Fonte:** `caminho/do/arquivo.prw`
**Função/Classe:** `NomeDaClasseOuFuncao`

### Descrição

Explicação clara do que o endpoint faz.

### Parâmetros de Path

| Nome | Tipo | Obrigatório | Descrição |
|------|------|------------|-----------|

### Query Params

| Nome | Tipo | Obrigatório | Descrição |
|------|------|------------|-----------|

### Body (Request)

```json
{
  "campo": "tipo/descrição"
}
```

### Response (Sucesso)

```json
{
  "exemplo": "retorno esperado"
}
```

### Response (Erro)

```json
{
  "error": "mensagem",
  "code": "codigo_interno"
}
```

### Regras de Negócio

- Validações aplicadas
- Dependências
- Tabelas acessadas
- Restrições importantes

### Observações Técnicas

- Pontos de atenção
- Limitações
- Dependência de parâmetros do Protheus (empresa, filial, ambiente)

## Regras Importantes

- Não invente endpoints. Documente apenas o que estiver no código.
- Nunca inclua informação não comprovada no código.
- Se algo não estiver claro, indicar: `Não identificado no código`.
- Seja técnico e objetivo.
- Não use linguagem comercial.
- Não simplifique regras importantes de negócio.
- Sempre que possível, inclua exemplos reais baseados no código encontrado.

## Critérios de Qualidade

- Estrutura clara e navegável.
- Organização semelhante a documentação Swagger.
- Foco técnico e detalhado.
- Coerência total com o código.

## Ação Final

Analisar o projeto completo e gerar `./docs/api/api_documentation.md` com todas as APIs identificadas.