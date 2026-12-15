# Guia de Markdown Lint

## Regras Obrigatórias

### 1. Hierarquia de Headings

**✅ CORRETO**

```markdown
# Título Principal

## Seção

### Subseção

### Outra Subseção

## Outra Seção
```

**❌ INCORRETO**

```markdown
# Título
### Subseção (pulou nível!)

# Outro Título (múltiplos H1)
```

---

### 2. Espaçamento Entre Seções

**✅ CORRETO**

```markdown
# Título

## Seção 1

Conteúdo...

## Seção 2

Conteúdo...
```

**❌ INCORRETO**

```markdown
# Título
## Seção 1
Conteúdo sem espaço...
## Seção 2
```

---

### 3. Blocos de Código com Linguagem

**✅ CORRETO**

````markdown
```typescript
interface User {
  id: string;
  name: string;
}
```

```sql
SELECT * FROM users WHERE active = true;
```
````

**❌ INCORRETO**

```markdown
\`\`\`
const x = 1;
\`\`\`

\`\`\`
SELECT * FROM users;
\`\`\`
```

---

### 4. Listas Consistentes

**✅ CORRETO**

```markdown
## Pontos

- Item 1
- Item 2
- Item 3

## Numeradas

1. Passo 1
2. Passo 2
3. Passo 3
```

**❌ INCORRETO**

```markdown
## Pontos

- Item 1
* Item 2
+ Item 3

## Numeradas

1. Passo 1
3. Passo 2
2. Passo 3
```

---

### 5. Headings Vazios

**❌ INCORRETO**

```markdown
## Seção Vazia

## Próxima Seção
```

Sempre adicione conteúdo ou remova a seção.

---

### 6. Linhas Excessivamente Longas

**✅ CORRETO** (quebrado em múltiplas linhas)

```markdown
Este é um parágrafo longo que foi dividido em varias linhas
para manter a leitura confortável no editor, respeitando o
limite de aproximadamente 100 caracteres.
```

**❌ INCORRETO**

```markdown
Este é um parágrafo extremamente longo que continua indefinidamente sem quebras, dificultando muito a leitura no editor e tornando o arquivo muito difícil de trabalhar em ambiente de desenvolvimento padrão.
```

---

### 7. Uso de Ênfase

**✅ CORRETO**

```markdown
Use **negrito** para destacar conceitos importantes.

Use *itálico* para termos técnicos secundários.

Use `código inline` para referências a variáveis, funções, etc.
```

**❌ INCORRETO**

```markdown
Use ***muito negrito e itálico***

Use `negrito` em código quando não é código

Use **negrito** para tudo
```

---

### 8. Links Internos

**✅ CORRETO**

```markdown
Consulte [Autenticação](../security/authentication.md) para detalhes.

Veja também [este guia](../api/error-handling.md).
```

**❌ INCORRETO**

```markdown
Consulte ../security/authentication.md

Veja também: [Link](../security/authentication.md "title com espaços")
```

---

### 9. Tabelas

**✅ CORRETO**

```markdown
| Coluna 1 | Coluna 2 | Coluna 3 |
|----------|----------|----------|
| Valor 1  | Valor 2  | Valor 3  |
| Valor 4  | Valor 5  | Valor 6  |
```

**❌ INCORRETO**

```markdown
| Coluna 1 | Coluna 2
| --- | ---
| Valor | Valor (alinhamento ruim)
```

---

### 10. Listas Aninhadas

**✅ CORRETO**

```markdown
- Item 1
  - Subitem 1.1
  - Subitem 1.2
- Item 2
  1. Passo 1
  2. Passo 2
```

**❌ INCORRETO**

```markdown
- Item 1
- Subitem 1.1 (sem indentação)
- Subitem 1.2

- Item 2
   - Subitem com abas (usar espaços)
```

---

### 11. Acentuação Obrigatória

**✅ CORRETO**

```markdown
# Documentação Técnica

Explicação de conceitos e arquitectura.

Função: Retorna um número inteiro.
```

**❌ INCORRETO**

```markdown
# Documentacao Tecnica (sem acento)

Explicacao de conceitos e arquitectura. (sem acento em "explicação")

Funcao: Retorna um numero inteiro. (sem acento)
```

---

### 12. Pontuação Adequada

**✅ CORRETO**

```markdown
# Título

Parágrafo com sentença completa. Próxima sentença aqui.

Definição: conceito importante em uma única frase.

Lista de itens:
- Item 1
- Item 2
- Item 3
```

**❌ INCORRETO**

```markdown
# Titulo

Parágrafo com sentença incompleta Próxima sentença sem ponto

Definição conceito importante sem dois-pontos

Lista de itens:
Item 1
Item 2
```

---

## Validação Automática

Usar `markdownlint` para validação:

```bash
npm install --save-dev markdownlint-cli2

# Validar arquivo específico
markdownlint-cli2 "docs/**/*.md"

# Com configuração
markdownlint-cli2 --config .markdownlint.json "docs/**/*.md"
```

---

## Configuração Recomendada (.markdownlint.json)

```json
{
  "extends": "markdownlint/style/prettier",
  "rules": {
    "line-length": {
      "line_length": 100,
      "code_blocks": false
    },
    "no-hard-tabs": true,
    "heading-increment": true,
    "no-duplicate-heading": true,
    "no-trailing-punctuation": false,
    "no-multiple-spaces": true,
    "list-marker-space": true,
    "code-block-style": {
      "style": "fenced"
    }
  }
}
```

---

## Validação Online

- [Markdown Validator](https://www.markdownlint.com/)
- [CommonMark Spec](https://spec.commonmark.org/)
