# Guia de Validação: Markdown Lint para Documentação de API

## Objetivo

Garantir legibilidade, consistência e padronização da documentação técnica em Markdown.

Criticidade: 🟡 MÉDIA

---

## Regras

### 1) Um único H1 por arquivo

- O arquivo deve iniciar com um H1.
- Não deve haver múltiplos H1 no mesmo documento.

### 2) Hierarquia sem saltos

- Sequência válida: H1 -> H2 -> H3.
- Não pular de H1 para H3 diretamente.

### 3) Linha em branco entre seções

- Heading deve ter linha em branco antes/depois (quando aplicável).

### 4) Headings não podem estar vazios

- Todo heading precisa conter conteúdo logo abaixo.

### 5) Bloco de código com linguagem

Exemplos válidos:

- `advpl`
- `tlpp`
- `json`
- `sql`
- `bash`
- `text`

### 6) Blocos longos devem ser reduzidos

- Evitar blocos muito extensos sem necessidade.
- Preferir trecho representativo + explicação objetiva.

### 7) Listas consistentes

- Usar `-` para listas não ordenadas.
- Usar `1.` para listas ordenadas.

### 8) Links com sintaxe correta

- Formato obrigatório: `[texto](caminho)`.
- Evitar links quebrados.

---

## Checklist

- [ ] Um único H1
- [ ] Hierarquia de headings consistente
- [ ] Espaçamento entre seções
- [ ] Sem heading vazio
- [ ] Blocos com linguagem
- [ ] Listas padronizadas
- [ ] Links válidos e sintaticamente corretos
