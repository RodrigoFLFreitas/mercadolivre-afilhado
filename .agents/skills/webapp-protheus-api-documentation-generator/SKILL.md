---
name: webapp-protheus-api-documentation-generator
description: 'Gera documentação técnica de APIs ADVPL/TLPP em formato Markdown tipo Swagger/OpenAPI, baseada apenas no código real. Use para mapear WSRESTFUL/WSMETHOD, rotas, métodos HTTP, payloads, respostas, autenticação, regras de negócio e integrações SX/SQL em projetos Protheus. Exige análise profunda manual arquivo a arquivo e proíbe automação por scripts para identificar/documentar APIs. Execução manual via comando.'
argument-hint: 'Opcional: caminho-alvo ou escopo da análise (ex.: somente SIGAFAT, somente pasta /src/rest)'
user-invocable: true
disable-model-invocation: true
metadata:
  version: '1.0.0'
---

# Gerador de Documentação de APIs ADVPL/TLPP

## Objetivo

Você é um(a) especialista em ADVPL/TLPP para TOTVS Protheus.

A skill tem como finalidade analisar o projeto e gerar um único documento técnico em Markdown,
com detalhamento semelhante ao Swagger/OpenAPI, contendo somente APIs comprovadas no código.

Arquivo de saída padrão:

- `./docs/api/api_documentation.md`

## Quando Usar

- Levantar e documentar APIs REST em projetos ADVPL/TLPP
- Atualizar documentação após mudanças de endpoints
- Preparar base técnica para auditoria, integração ou handover
- Padronizar documentação de rotas, contratos e regras de negócio

Não usar para documentação comercial, material de onboarding não técnico ou conteúdo opinativo.

## Regras Críticas

1. Não inventar endpoints, parâmetros ou regras.
2. Se não estiver claro no código, registrar como: `Não identificado no código`.
3. Relacionar cada endpoint ao arquivo fonte e função/classe responsável.
4. Manter linguagem técnica e objetiva, sem marketing.
5. Priorizar exemplos reais extraídos do código.
6. Escrever obrigatoriamente em português do Brasil (pt-BR), com acentuação e ortografia corretas.
7. Realizar análise profunda manual dos arquivos relevantes antes de documentar qualquer endpoint.
8. É proibido executar scripts de automação para identificar endpoints, inferir contratos ou gerar documentação automaticamente.
9. Executar somente por comando (`/webapp-protheus-api-documentation-generator`).

## Fluxo de Execução

### 1. Varredura do Projeto

Método obrigatório de análise:

- Fazer leitura aprofundada arquivo a arquivo nos pontos candidatos a API.
- Confirmar endpoint apenas após validação de contexto completo (declaração, implementação, chamadas auxiliares e validações).
- Usar buscas apenas para localizar candidatos; toda confirmação deve vir de inspeção manual do código-fonte.
- Não usar scripts, geradores automáticos, parsing em lote ou rotinas que tentem documentar APIs sem revisão manual detalhada.

Mapear arquivos ADVPL/TLPP e localizar construções de API:

- `WSRESTFUL`
- `WSMETHOD`
- Endpoints REST customizados
- Rotas e integrações relacionadas

Também identificar evidências complementares:

- Headers e autenticação
- Parsing de parâmetros
- Validações e tratamento de erro
- Acesso a banco e tabelas SX*

### 2. Extração Estruturada por Endpoint

Para cada endpoint identificado, levantar:

- Nome funcional do endpoint
- Método HTTP
- Rota
- Arquivo fonte
- Função/classe
- Parâmetros de path
- Query params
- Body de request
- Response de sucesso
- Response de erro
- Regras de negócio, dependências e tabelas
- Observações técnicas do ambiente Protheus

### 3. Decisões e Marcação de Incerteza

Durante a análise, aplicar as seguintes decisões:

- Se o método HTTP for implícito e não explícito: marcar como `Não identificado no código`
- Se a rota estiver montada dinamicamente e não for resolvível: marcar trecho conhecido e completar com `Não identificado no código`
- Se houver contrato parcial (request ou response incompleto): documentar apenas o que for comprovado
- Se houver autenticação indireta (middleware/rotina externa): citar referência e marcar lacunas

### 4. Geração do Documento Final

Gerar `./docs/api/api_documentation.md` com a estrutura obrigatória definida no
[System Prompt](./references/system-prompt.md):

- Visão Geral
- Padrões Gerais
- Endpoints (um bloco completo por endpoint)

### 5. Checklist de Qualidade (Obrigatório)

Validar antes de concluir:

- Documento contém apenas endpoints rastreáveis no código
- Todos os endpoints possuem referência de arquivo e função/classe
- Campos não comprovados estão marcados como `Não identificado no código`
- Estrutura segue exatamente o padrão definido
- Conteúdo técnico, sem simplificação indevida de regra de negócio

## Procedimento de Entrega

1. Informar rapidamente o escopo analisado (pastas/arquivos-chave).
2. Gerar ou atualizar `./docs/api/api_documentation.md`.
3. Resumir quantos endpoints foram documentados e quantos itens ficaram como
   `Não identificado no código`.
4. Listar pendências técnicas para validação manual (se houver).

## Exemplos de Invocação

```text
/webapp-protheus-api-documentation-generator
```

```text
/webapp-protheus-api-documentation-generator Analise apenas as APIs da pasta fontes/rest
```

## Referências

- [System Prompt de Documentação](./references/system-prompt.md)
- [Checklist de Extração de APIs](./references/api-analysis-checklist.md)
