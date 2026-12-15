# Checklist de Auditoria: Documentação de API Protheus

Use este checklist para garantir cobertura completa da auditoria.

---

## Pré-Auditoria

- [ ] Escopo existe e está acessível
- [ ] Há pelo menos um arquivo `.md` para análise
- [ ] Código-fonte relevante está disponível para validação
- [ ] Escopo confirmado (arquivo único ou pasta)

## Categoria A: Escrita PT-BR

- [ ] Acentuação correta
- [ ] Pontuação consistente
- [ ] Linguagem técnica objetiva
- [ ] Terminologia estável
- [ ] Frases completas

Score A: ___/100

## Categoria B: Markdown

- [ ] Um único H1 por arquivo
- [ ] Hierarquia sem saltos
- [ ] Espaçamento entre seções
- [ ] Blocos com linguagem
- [ ] Links e listas consistentes

Score B: ___/100

## Categoria C: Estrutura OpenAPI em Markdown

- [ ] Seções mínimas (Visão Geral, Padrões Gerais, Endpoints)
- [ ] Bloco completo por endpoint
- [ ] Campos não comprovados marcados como "Não identificado no código"

Score C: ___/100

## Categoria D: Rastreabilidade Endpoint -> Código

- [ ] Endpoint existe no código
- [ ] Método/rota conferem
- [ ] Arquivo e função/classe corretos

Score D: ___/100

## Categoria E: Contrato de API

- [ ] Request coerente com parsing/validação
- [ ] Response de sucesso aderente
- [ ] Responses de erro comprováveis

Score E: ___/100

## Categoria F: Acuracidade Técnica Protheus

- [ ] Dependências SX/SQL condizem com código
- [ ] Autenticação/headers corretos
- [ ] Regras de negócio comprováveis

Score F: ___/100

---

## Consolidação

- [ ] Issues críticas listadas
- [ ] Issues médias listadas
- [ ] Issues info listadas
- [ ] Sugestões concretas e acionáveis
- [ ] Score final calculado
- [ ] Status final definido

Fórmula recomendada:

Score Final = (A x 20% + B x 20% + C x 15% + D x 20% + E x 15% + F x 10%)

Status:

- ✅ APROVADO: >= 85 e sem crítica
- ⚠️ REQUER AÇÕES: 70-84 ou com crítica
- 🔴 CRÍTICO: < 70 ou múltiplas críticas graves
