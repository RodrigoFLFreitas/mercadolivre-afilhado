# Checklist Rápido — Auditoria de Documentação

Use este checklist como referência rápida durante a auditoria.

## 🎯 Checklist por Fase

### Fase 1: Exploração Initial (5 min)

```
[ ] /docs existe e tem estrutura?
[ ] README.md técnico foi criado ou atualizado?
[ ] Quantos arquivos .md existem em /docs?
[ ] Quantas subpastas: architecture/, setup/, etc.?
[ ] Há seções vazias ou placeholders visíveis?
```

### Fase 2: Fidelidade Rápida (10 min)

Para CADA arquivo em `/docs`:

```
[ ] Abra package.json em paralelo
[ ] Tecnologias mencionadas estão em package.json?
   [ ] Redux mencionado → existe @reduxjs/toolkit?
   [ ] TypeScript → versão em devDependencies?
   [ ] React → versão em dependencies?
[ ] Scripts documentados existem em "scripts"?
[ ] Service worker mencionado → arquivo existe em src/?
[ ] Autenticação descrita → código implementa dela forma?
[ ] Componentes/estrutura → refletem pastas?
```

### Fase 3: Português (5 min)

Buscar padrões comuns de erro:

```
[ ] grep "configuracao" → encontra? Replace com "configuração"
[ ] grep "integracao" → encontra? Replace com "integração"
[ ] grep "validacao" → encontra? Replace com "validação"
[ ] grep "acao" → encontra? Replace com "ação"
[ ] grep "funcao" → encontra? Replace com "função"
[ ] grep "secao" → encontra? Replace com "seção"
[ ] grep "execucao" → encontra? Replace com "execução"

[ ] Scan cada arquivo por typos óbvios (spell-check mental)
[ ] Terminologia consistente? (sempre "rota" ou sempre "route"?)
```

### Fase 4: Estrutura (5 min)

```
[ ] Algum arquivo vazio (0 bytes)?
[ ] Algum arquivo só com título?
[ ] Algum arquivo com "TBD", "...", "será preenchido"?
[ ] Divisão lógica faz sentido?
   [ ] architecture/ = conceitos arquiteturais
   [ ] setup/ = instalação e configuração
   [ ] running/ = como executar
```

### Fase 5: Links (5 min)

```
[ ] Links internos (/docs/...) funcionam?
   À mão: grep -r "\.md" /docs/*.md | grep "(" 
[ ] README.md referencia arquivos que REALMENTE existem?
[ ] URLs externas parecem válidas?
[ ] Exemplos de código (se existem) correspondem ao real?
```

---

## 🏃 Express Check (3 min)

Se pressa:

```
✅ Score >= 8.5?

Validar:
1. Nenhuma invenção? (fidelidade quick check)
2. Português OK? (procure "configuracao", "acao", etc.)
3. Seções vazias? (visual quick scan)

Se SIM em todos → LIBERAR
Se NÃO → revisar detalhado
```

---

## 🔧 Regex para Validação Script

```bash
#!/bin/bash
# Validação rápida via terminal

echo "=== PORTUGUÊS AUDIT ==="
for word in configuracao integracao validacao acao funcao secao execucao; do
    count=$(grep -r "$word" /docs 2>/dev/null | wc -l)
    if [ "$count" -gt 0 ]; then
        echo "⚠️  Encontrado '$word' ($count ocorrências)"
        grep -rn "$word" /docs
    fi
done

echo ""
echo "=== PLACEHOLDER CHECK ==="
grep -rn "TBD\|será preenchido\|\.\.\.\|<NOME>" /docs 2>/dev/null || echo "✅ Sem placeholders"

echo ""
echo "=== ARQUIVOS VAZIOS ==="
find /docs -name "*.md" -type f -size 0 2>/dev/null || echo "✅ Sem vazios"

echo ""
echo "=== SUMMARY ==="
echo "Total de arquivos: $(find /docs -name "*.md" | wc -l)"
echo "Total de subpastas: $(find /docs -type d | wc -l)"
```

---

## 📋 Exemplo Preenchido

```markdown
# ✅ Checklist Auditoria — projeto-xyz

Timestamp: 2026-04-06
Auditor: João Silva

## Fase 1: Exploração ✅
- [x] /docs existe (4 subpastas)
- [x] README.md técnico criado
- [x] 12 arquivos .md
- [x] Sem placeholders visíveis

## Fase 2: Fidelidade ⚠️
- [x] React 18.2.0 em package.json
- [x] TypeScript 5.0 verificado
- [x] Scripts (dev, build, test) existem
- [x] Service worker → confirmado em src/
- [ ] ❌ Redux mencionado em architecture/state.md
    - Mas package.json tem "zustand", não Redux
    - Ação: Reescrever seção

## Fase 3: Português ✅
- [x] Sem "configuracao", "integracao", etc.
- [x] Acentuação visual spot-check OK
- [x] Terminologia consistente

## Fase 4: Estrutura ✅
- [x] Sem arquivos vazios
- [x] Sem "TBD" ou placeholders
- [x] Divisão lógica OK

## Fase 5: Links ✅
- [x] Links internos funcionam
- [x] URLs externas válidas (sampled 3)

## Score: 7.8/10
Recomendação: ⚠️ Revisar — 1 invenção crítica

Próximo: Fix state.md
```

---

## Severity Legend

```
🔴 CRÍTICO (Rejeitar)
   - Invenção de funcionalidades
   - Múltiplos erros de português (5+)
   - Arquivo completamente vazio
   - Fidelidade quebrada

🟡 AVISO (Revisar)
   - 1-2 invenções leves
   - 1-3 erros de português
   - 1 link quebrado
   - Divisão lógica questionável

🟢 OK (Liberar)
   - Tudo verificado
   - Score >= 8.5
```

