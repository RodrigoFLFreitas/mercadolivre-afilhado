# Guia de Validação: Escrita em Português

## Objetivo

Validar que toda documentação backend segue padrões profissionais de **português escrito**, com acentuação correta, pontuação adequada, e linguagem técnica clara.

**Criticidade**: 🔴 CRÍTICA (impacto direto no profissionalismo)

---

## Regra 1: Acentuação Correta

### O Problema

Textos com acentos removidos ("documentacao", "dependencias", "operacoes") comprometem a qualidade profissional. Português é uma língua acentuada.

### Validação

Para **cada arquivo**, escanear:

✓ Todas as palavras que terminam em:
- `-ão` (ação, função, informação)
- `-ões` (configurações, operações, extensões)
- `-ê` (módulo, citê... espera, "citê" é citã no português. "Referência")
- `-ê`, `-ê` (referência, frequência, sequência)
- `-ú` (menú... menu sem acento em português, mas "acentúa")
- `-á` (está, análise, diagramá... diagrama sem acento comumente, mas "compará")

**Palavras comuns documentadas:**
- documentação (não: documentacao)
- dependências (não: dependencias)
- autenticação (não: autenticacao)
- autorização (não: autorizacao)
- configuração (não: configuracao)
- validação (não: validacao)
- operações (não: operacoes)
- módulo (não: modulo)
- função (não: funcao)
- extensão (não: extensao)
- referência (não: referencia)
- deficiência (não: deficiencia)
- sequência (não: sequencia)
- frequência (não: frequencia)

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto | Localização |
|------------|-----------|-------------|
| "Esta é a estrutura do projeto e suas dependencias" | "Esta é a estrutura do projeto e suas dependências" | docs/architecture/overview.md:12 |
| "O modulo pode executar varias operacoes" | "O módulo pode executar várias operações" | docs/api/controllers.md:8 |
| "Configuracao global do projeto" | "Configuração global do projeto" | docs/setup/environment.md:1 |

### Checklist

- [ ] Nenhuma palavra com acentos removidos
- [ ] Verificar especialmente terminações `-ão`, `-ões`, `-á`, `-é`, `-ê`
- [ ] Usar busca por regex: `\b[a-z]+a[o|e]\b` para detectar padrões sem acentos

---

## Regra 2: Pontuação Adequada

### O Problema

Frases sem pontuação, vírgulas faltando, ou uso incorreto de pontuação (":" em vez de ".") comprometem clareza.

### Validação

Para **cada frase**, verificar:

✓ Toda frase completa termina com ponto (`.`)
✓ Listas de mais de 2 itens usam ponto-e-vírgula entre itens:
  - Item 1;
  - Item 2;
  - Item 3.
✓ Enumerações inline usam vírgulas: "Controllers, Services, DTOs" (não: "Controllers Services DTOs")
✓ Pausas lógicas usam vírgulas: "Quando autenticado, o usuário recebe um token"
✓ Explicações após dois-pontos: "Há 3 razões: primeira, segunda, terceira" (não: ": primeira, segunda, terceira")

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto | Tipo |
|------------|-----------|------|
| "Controllers Services DTOs etc" | "Controllers, Services e DTOs" | Falta pontuação em lista |
| "O módulo de autenticação realiza as seguintes tarefas validar tokens verificar permissões" | "O módulo de autenticação realiza as seguintes tarefas: validar tokens, verificar permissões" | Falta pontuação entre tarefas |
| "Existem dois tipos de autenticação JWT e OAuth Existem dois tipos" | "Existem dois tipos de autenticação: JWT e OAuth." | Falta ponto no fim |

### Checklist

- [ ] Toda frase termina com `.`
- [ ] Enumerações inline têm vírgulas
- [ ] Listas verticais usam `;` entre itens
- [ ] Explicações após `:` estão bem formatadas

---

## Regra 3: Gramática Correta

### O Problema

Erros gramaticais (concordância, tempos verbais) comprometem profissionalismo.

### Validação

Para **cada parágrafo**:

✓ Concordância entre sujeito e verbo: "O módulo **é** (não: são)" (singular)
✓ Concordância de gênero: "A função **é** documentada" (não: "O função"), "O módulo **é** configurado"
✓ Tempos verbais consistentes: se começa em presente, mante presente (não: "O módulo faz X e fizeram Y")
✓ Voz ativa preferível: "O Controller valida" (melhor que "A validação é feita pelo Controller")

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto | Tipo |
|------------|-----------|------|
| "O módulo de autenticação validar tokens" | "O módulo de autenticação valida tokens" | Concordância V-S |
| "A Controller recebe a requisição" | "O Controller recebe a requisição" | Concordância de gênero |
| "O sistema processa requisições e respondeu com status 200" | "O sistema processa requisições e responde com status 200" | Tempo verbal inconsistente |

### Checklist

- [ ] Sujeito e verbo concordam em número
- [ ] Artigos concordam com substantivos em gênero
- [ ] Tempos verbais são consistentes no parágrafo

---

## Regra 4: Linguagem Técnica Clara

### O Problema

Frases vagas, jargão sem explicação, ou expressões genéricas ("etc.", "mais ou menos") reduzem clareza técnica.

### Validação

Para **cada parágrafo**:

✓ Nenhuma frase com "etc." (enumerar completamente ou usar "entre outras")
✓ Nenhuma expressão vaga: "mais ou menos", "talvez", "possivelmente", "aparentemente"
✓ Termos técnicos explicados na primeira menção
✓ Saudações e despedidas removidas ("Olá", "Obrigado", "Abs")

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto | Tipo |
|------------|-----------|------|
| "Ele recebe vários tipos de dados como strings, numbers, etc" | "Ele recebe vários tipos de dados: strings, numbers, booleans e objetos" | Enumeração incompleta |
| "A autenticação talvez use JWT ou mais ou menos OAuth" | "A autenticação usa JWT ou OAuth" | Linguagem vaga |
| "O módulo de cache é tipo importante" | "O módulo de cache é fundamental para performance" | Linguagem coloquial |
| "Olá! Aqui está como configurar o projeto" | "Este documento descreve como configurar o projeto" | Saudação informal |

### Checklist

- [ ] Nenhum "etc." ou "entre outros" sem enumeração
- [ ] Nenhuma expressão vaga ou condicional
- [ ] Jargão técnico explicado
- [ ] Sem linguagem coloquial

---

## Regra 5: Frases Completas (Sem Telegrafismo)

### O Problema

Documentação de qualidade evita frases telegráficas (sem verbo, sem pontuação). Frases incompletas reduzem compreensão.

### Validação

Para **cada sentença**:

✓ Toda frase tem ao menos: **sujeito + verbo**
✓ Sem telegrafismos como: "Controllers. Services. DTOs. Configuração global."

### Exemplos de Issues

| ❌ Incorreto | ✅ Correto | Tipo |
|------------|-----------|------|
| "Controllers. Services. DTOs." | "O projeto organiza-se em Controllers, Services e DTOs" | Telegrafismo |
| "Validação de dados. Tratamento de erros. Logging." | "O middleware realiza validação de dados, trata erros e realiza logging" | Telegrafismo |

### Checklist

- [ ] Cada frase tem sujeito + verbo
- [ ] Sem telegrafismos ou listas sem contexto

---

## Processo de Validação Completo

### Passo 1: Busca Automatizada

Usar regex/search em editor para palavras-chave problemáticas:

```
# Acentos removidos (exemplos)
\b(dependencias|autenticacao|autorizacao|modulo|funcao|operacoes|configuracao|validacao)\b

# Expressões vagas
\b(etc|talvez|possivelmente|mais ou menos|aparentemente|tipo)\b

# Pontuação faltante
\w\s+\w\s+\w\s+\w\s*$  (fim de parágrafo sem pontuação)
```

### Passo 2: Leitura Manual

Ler cada parágrafo:
1. Acentuação: OK?
2. Pontuação: OK?
3. Gramática: OK?
4. Clareza: OK?
5. Propósito claro: OK?

### Passo 3: Compilar Issues

Listar cada problema encontrado com:
- Arquivo e linha
- Texto incorreto
- Texto correto sugerido
- Tipo de regra violada

---

## Padrões de Exceção

Certos termos técnicos podem não levar acentos por convenção (*nomes de packages, tecnologias*):

✅ "Na biblioteca `markdown-it`" (nome de package, sem acento)
✅ "No módulo `express`" (nome de package)
✅ "Com `REST API`" (sigla internacional)

Porém, descrevendo em português, sempre acentuar:

❌ "Na biblioteca markdown-it de parse..."
✅ "Na biblioteca `markdown-it` de análise..."

---

## Score de Escrita

**Cálculo**: (Palavras corretas / Total de palavras-chave) × 100

Considerar aprovado se **≥ 95%**.

Considerar crítico se **< 90%**.

