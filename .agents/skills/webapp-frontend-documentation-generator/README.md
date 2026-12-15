# Frontend Documentation Generator

**Skill para gerar documentação técnica completa e fiel para projetos frontend.**

## 📂 Conteúdo da Skill

```
webapp-frontend-documentation-generator/
├── SKILL.md                          # Definição principal da skill
├── references/
│   ├── system-prompt.md              # System prompt completo para análise
│   └── analysis-checklist.md         # Checklist de análise por categoria
└── README.md                          # Este arquivo
```

## 🚀 Como Usar

### Comando Rápido

```
/webapp-frontend-documentation-generator
```

### Com Contexto Adicional

```
/webapp-frontend-documentation-generator Documentar arquitetura completa depois da refatoração de state management
```

## ✨ O que Esta Skill Faz

1. **Analisa o repositório** em profundidade (read-only)
   - Stack real, dependências, configurações
   - Testes, autenticação, PWA, APIs, CI/CD, etc.

2. **Apresenta um plano** antes de gerar
   - Arquivos que serão criados
   - Justificativa técnica para cada um

3. **Gera documentação estruturada** em `/docs`
   - architecture/ — visão geral e padrões
   - setup/ — environment e dependencies
   - running/ — scripts e build
   - testing/ — testes e E2E
   - api/ — integração com APIs
   - security/ — autenticação e middleware
   - pwa/ — service workers (se aplicável)
   - performance/ — otimizações
   - styling/ — arquitetura de estilos
   - devops/ — Docker e CI/CD
   - troubleshooting/ — problemas conhecidos

4. **Atualiza README.md técnico** na raiz do projeto

## 🎯 Princípios

✅ **100% Fidelidade** — Documenta apenas o que está implementado  
✅ **Português Técnico** — Acentuação correta, ortografia profissional  
✅ **Sem Genéricos** — Nenhuma seção vazia ou fictícia  
✅ **Pragmático** — Foco em como funciona, não em marketing  
✅ **Estruturado** — Organização clara por domínio técnico  

## 📋 Referências Incluídas

- **system-prompt.md** — System prompt completo com todas as regras
- **analysis-checklist.md** — Checklist de 11 categorias para análise

## 🔄 Fluxo Típico

1. Digite `/webapp-frontend-documentation-generator` no chat Copilot
2. Agente explora o repo (5-10 minutos)
3. Apresenta "PLANO DE DOCUMENTAÇÃO PROPOSTO"
4. Você valida ou ajusta
5. Agente gera `/docs` + atualiza `/README.md`
6. Commit automático (opcional)

## 📝 Saída Garantida

### Fase 1: Plano Proposto

- Lista de arquivos a criar
- Justificativa técnica para cada

### Fase 2: Conteúdo Completo

- Cada arquivo `.md` em `/docs`
- README.md atualizado completamente
- Sem resumos, sem omissões

## 🚨 Regras Críticas

- Nunca inventa funcionalidades
- Nunca documenta sem suposições
- Nunca cria seções vazias
- Nunca simplifica ortografia (é acentuação obrigatória)
- Se não sabe, marca como "Não identificado"

## 📞 Quando Usar

✅ Documentar novo projeto frontend  
✅ Atualizar docs após mudanças arquiteturais  
✅ Criar guias de setup e deployment  
✅ Registrar segurança, autenticação, APIs  
✅ Estruturar performance, PWA, testes  

## 🔗 Integração

A skill é totalmente integrada com:

- VS Code Copilot Chat (`/` comando)
- GitHub Copilot (if configured)
- Análise read-only do repositório
- Geração com fidelidade 100% ao código

---

**Versão**: 1.0  
**Criado**: 2026-04-06  
**Status**: Production-ready



