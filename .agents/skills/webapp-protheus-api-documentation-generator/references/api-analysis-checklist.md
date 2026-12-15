# Checklist de Extração de APIs ADVPL/TLPP

Use este checklist durante a análise para evitar omissões.

## 1. Descoberta de Endpoints

- [ ] Encontrou blocos `WSRESTFUL`
- [ ] Encontrou declarações `WSMETHOD`
- [ ] Encontrou endpoints REST customizados fora de blocos WS*
- [ ] Mapeou rotas e prefixos comuns

## 2. Contratos de Entrada

- [ ] Path params identificados
- [ ] Query params identificados
- [ ] Body request identificado (campos e tipos inferíveis)
- [ ] Headers obrigatórios identificados

## 3. Contratos de Saída

- [ ] Estrutura de sucesso identificada
- [ ] Estrutura de erro identificada
- [ ] Códigos HTTP mapeados
- [ ] Mensagens de erro padronizadas (se houver)

## 4. Segurança

- [ ] Mecanismo de autenticação identificado
- [ ] Regras de autorização por endpoint identificadas
- [ ] Dependências externas de segurança referenciadas

## 5. Regras de Negócio

- [ ] Validações por endpoint
- [ ] Dependências de funções utilitárias/regras externas
- [ ] Tabelas SX* ou queries SQL associadas
- [ ] Restrições de empresa/filial/ambiente

## 6. Rastreabilidade

- [ ] Cada endpoint com arquivo fonte
- [ ] Cada endpoint com função/classe
- [ ] Fluxo resumido por endpoint

## 7. Incerteza e Lacunas

- [ ] Informações não comprovadas marcadas como `Não identificado no código`
- [ ] Nenhuma inferência sem evidência direta
- [ ] Pendências para validação manual listadas no final

## 8. Qualidade Final do Documento

- [ ] Estrutura segue o padrão definido no system prompt
- [ ] Linguagem técnica e objetiva
- [ ] Sem conteúdo comercial ou genérico
- [ ] Exemplos alinhados com o código real