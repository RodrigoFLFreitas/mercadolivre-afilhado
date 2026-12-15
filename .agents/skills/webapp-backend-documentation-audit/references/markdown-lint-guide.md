# Guia de Validação: Markdown Lint

## Objetivo

Validar que toda documentação backend segue padrões profissionais de **Markdown**, com hierarquia consistente, formatação correta, e estrutura legível.

**Criticidade**: 🟡 MÉDIA (impacto na formatação e experiência de leitura)

---

## Regra 1: Um Único H1 (Título Principal)

### O Problema

Um arquivo `.md` deve ter **exatamente um H1** que determina o tópico. Múltiplos H1s ou começar com H2+ são sinais de estrutura quebrada.

### Validação

✓ Arquivo começa com `# Título` (H1)
✓ Nenhum outro H1 no arquivo
✓ H1 é a primeira linha de conteúdo (ou primeira após comentários YAML)

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| Começa com `## Configuração` | Começa com `# Configuração` |
| `# Título Principal` seguido de `# Outro Título` | Apenas um H1 no arquivo |
| Começa com `### Detalhes` | Começa com `# Título Principal` |

### Checklist

- [ ] Arquivo começa com H1 (não H2, H3, etc.)
- [ ] Apenas um H1 no arquivo inteiro

---

## Regra 2: Hierarquia de Headings Consistente

### O Problema

Pular níveis (H1 → H3, faltando H2) ou descer sem subir cria estrutura confusa.

### Validação

Sequência válida: H1 → H2 → H3 → H2 → H3 → H4 → H3 → H2

✓ Ordem é monotônica ou volta ao mínimo anterior
✓ Nunca avança mais de 1 nível (H2 → H3 OK, H2 → H4 ❌)
✓ Quando volta, volta para nível válido

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto | Problema |
|------------|-----------|----------|
| `# Título`<br>`### Subseção` | `# Título`<br>`## Subseção`<br>`### Detalhe` | Pula H2 |
| `# Título`<br>`## Seção`<br>`#### Detalhe` | `# Título`<br>`## Seção`<br>`### Detalhe` | Pula H3 |
| `# Título`<br>`## A`<br>`## B`<br>`#### Detalhe` | `# Título`<br>`## A`<br>`### A1`<br>`## B` | Pula H3 depois não volta |

### Checklist

- [ ] Nunca pula nível (máximo +1 por vez)
- [ ] Hierarquia é válida do início ao fim

---

## Regra 3: Linha em Branco Entre Seções

### O Problema

Falta de separação visual entre heading e conteúdo, ou entre seções, reduz legibilidade.

### Validação

✓ Uma linha em branco **antes de cada heading** (exceto H1 primeiro)
✓ Uma linha em branco **após heading** antes do conteúdo
✓ Resultado: padrão `heading\n\ncontent\n\nheading\n\ncontent`

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `# Título`<br>`Conteúdo aqui` | `# Título`<br><br>`Conteúdo aqui` |
| `## Seção A`<br>`Conteúdo`<br>`## Seção B` | `## Seção A`<br><br>`Conteúdo`<br><br>`## Seção B` |
| `Parágrafo`<br>`## Seção` | `Parágrafo`<br><br>`## Seção` |

### Checklist

- [ ] Linha em branco após cada heading
- [ ] Linha em branco antes de cada heading (exceto O primeiro)
- [ ] Conteúdo não toca diretamente em headings

---

## Regra 4: Sem Headings Vazios

### O Problema

Um heading sem conteúdo abaixo é estrutural inválido.

### Validação

✓ Todo heading tem pelo menos um parágrafo/lista/bloco abaixo
✓ Antes de próximo heading há conteúdo significativo

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `## Configuração`<br><br>`## Autenticação` | `## Configuração`<br><br>`Esta seção explica...`<br><br>`## Autenticação` |
| `### Detalhes`<br><br>`#### Sub-detalhe` | `### Detalhes`<br><br>`Conteúdo aqui...`<br><br>`#### Sub-detalhe` |

### Checklist

- [ ] Nenhum heading seguido logo por outro heading
- [ ] Todo heading tem conteúdo abaixo

---

## Regra 5: Blocos de Código com Linguagem Especificada

### O Problema

Blocos de código sem linguagem especificada (```` ```` vs `` ```typescript ``) fazem syntax highlighting falhar.

### Validação

✓ Cada bloco de código tem linguagem: `` ```typescript ``, `` ```bash ``, `` ```json ``
✓ Linguagem é apropriada ao contexto
✓ Nenhum bloco vazio: `` ```\n``` ``

### Linguagens Comuns

| Contexto | Linguagem | Exemplo |
|----------|-----------|---------|
| Código TypeScript/NestJS | `typescript` | `` ```typescript\nconst x = 1;\n``` `` |
| CLI/Terminal | `bash` | `` ```bash\nnpm install\n``` `` |
| JSON | `json` | `` ```json\n{"key": "value"}\n``` `` |
| SQL | `sql` | `` ```sql\nSELECT * FROM users;\n``` `` |
| Variáveis de ambiente | `env` ou `bash` | `` ```env\nDB_HOST=localhost\n``` `` |
| Linha de comando genérica | `bash` | `` ```bash\n$ npm run dev\n``` `` |

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `` ```\nconst x = 1;\n``` `` | `` ```typescript\nconst x = 1;\n``` `` |
| `` ```\nnpm install\n``` `` | `` ```bash\nnpm install\n``` `` |
| `` ```javascript\nconst x: string = "y";\n``` `` | `` ```typescript\nconst x: string = "y";\n``` `` |

### Checklist

- [ ] Todo bloco de código tem linguagem especificada
- [ ] Linguagem é apropriada
- [ ] Nenhum bloco vazio

---

## Regra 6: Blocos de Código Não Excedem 50 Linhas

### O Problema

Blocos muito longos são desconfortáveis de ler e indicam que o conteúdo deveria estar em arquivo separado.

### Validação

✓ Blocos têm máximo 50 linhas
✓ Se > 50 linhas, considerar:
  - Truncar e referenciar arquivo real
  - Dividir em múltiplos blocos menores
  - Mover para arquivo separado de exemplo

### Exemplos de Issues

| Problema | Sugestão |
|----------|----------|
| `# Config` com 120 linhas de exemplo | Manter 10-15 linhas principais, referenciar `src/config.ts` |
| `# API Response` com 80 linhas de JSON | Dividir em: `Valid Response` (20 linhas) + `Error Response` (20 linhas) |

### Checklist

- [ ] Nenhum bloco de código tem > 50 linhas
- [ ] Blocos longos têm referência ao arquivo real

---

## Regra 7: Listas Consistentes

### O Problema

Misturar `-` com `*`, quebrar indentação, ou usar numeração inconsistente reduz clareza.

### Validação

✓ Listas não ordenadas usam sempre `-` (nunca `*`)
✓ Listas ordenadas usam `1. `, `2. ` (automático no Markdown)
✓ Aninhamento com 2 espaços: `- item` (nível 1), `  - subitem` (nível 2)
✓ Nenhuma mistura de tipos

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `- Item 1`<br>`* Item 2` | `- Item 1`<br>`- Item 2` |
| `- Item 1`<br>`- Subitem` (sem indentação) | `- Item 1`<br>`  - Subitem` |
| `1. Passo 1`<br>`2. Passo 2`<br>`3. Passo 3` (depois volta) | Manter numberação consistente |

### Checklist

- [ ] Listas não ordenadas usam sempre `-`
- [ ] Aninhamento usa 2 espaços
- [ ] Tipos de lista não são misturados

---

## Regra 8: Sem Linhas Excessivamente Longas

### O Problema

Linhas > 120 caracteres prejudicam legibilidade em editores e diffs.

### Validação

✓ Nenhuma linha > 120 caracteres
✓ Quebrar linhas longas em múltiplas linhas
✓ Parágrafos devem quebrar naturalmente

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `Este é um parágrafo muito longo que explica um conceito complexo em detalhes sem quebra de linha e fica ilegível no editor` | `Este é um parágrafo muito longo que explica um conceito complexo.`<br><br>`Em detalhes, fica ilegível no editor sem quebra.` |

### Checklist

- [ ] Nenhuma linha > 120 caracteres
- [ ] Parágrafos longos estão quebrados

---

## Regra 9: Links Formatados Corretamente

### O Problema

Links mal formatados não funcionam ou ficam feios.

### Validação

✓ Formato: `[texto](url)` (nunca `[texto] (url)` com espaço)
✓ URLs internas: caminhos relativos (ver Linking)
✓ Sem URLs nuas (sempre com texto descritivo)

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `[texto] (../path/file.md)` | `[texto](../path/file.md)` |
| `Veja em ../path/file.md` | `Veja em [este arquivo](../path/file.md)` |
| `[clique aqui](https://example.com)` | `[Documentação oficial](https://example.com)` |

### Checklist

- [ ] Links usam formato `[texto](url)`
- [ ] Nenhum link com espaço antes de `(`
- [ ] Texto de link é descritivo (não "clique aqui", "veja")

---

## Regra 10: Tabelas Bem Formatadas

### O Problema

Tabelas com colunas desalinhadas ou separador faltando não renderizam corretamente.

### Validação

✓ Separador de header válido: `| --- |` (não: `|---|`)
✓ Colunas alinhadas visualmente
✓ Mesma quantidade de `|` em todas as linhas

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto |
|------------|-----------|
| `\| A \| B \|`<br>`\|---|` | `\| A \| B \|`<br><br>`\| --- \| --- \|` |
| `\| Col1 \| Col2 \|\| val \| val \|` (desalinhado) | `\| Col1 \| Col2 \|`<br>`\| val \| val \|` |

### Checklist

- [ ] Separador de header tem ` --- ` em cada coluna
- [ ] Mesma quantidade de `|` em todas as linhas

---

## Processo de Validação Completo

### Passo 1: Verificação Estrutural Automatizada

Usar ferramenta [markdownlint](https://github.com/markdownlint/markdownlint) ou regex:

```bash
# Verificar headings
grep -E "^#{1,6} " arquivo.md

# Verificar hierarquia manualmente
# Listar todos os headings com nível
```

### Passo 2: Leitura Manual

1. Abrir arquivo em editor
2. Verificar cada regra acima
3. Compilar issues

### Passo 3: Compilar Issues

Listar cada problema encontrado:
- Linha do arquivo
- Regra violada
- Texto incorreto
- Sugestão de correção

---

## Score de Markdown

**Cálculo**: (Regras seguidas / 10 regras) × 100

Considerar aprovado se **≥ 90%**.

Considerar crítico se **< 80%**.

