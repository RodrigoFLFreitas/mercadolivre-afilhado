# Guia de Validação: Escrita PT-BR para Documentação ADVPL/TLPP

## Objetivo

Validar que a documentação técnica gerada para fontes ADVPL/TLPP usa português do Brasil correto, terminologia consistente e linguagem rastreável ao código.

Criticidade: 🔴 CRÍTICA

---

## Regra 1: Acentuação Obrigatória em Texto Autoral

Todo texto novo, inferido ou reescrito deve usar acentuação correta.

Palavras recorrentes que precisam aparecer corretamente:

- documentação;
- análise;
- parâmetro;
- configuração;
- integração;
- função;
- método;
- serviço;
- negócio;
- observação;
- referência;
- relatório;
- emissão eletrônica;
- última atualização;
- validação;
- descrição.

Exemplos de issues:

| ❌ Incorreto | ✅ Correto |
| --- | --- |
| documentacao | documentação |
| analise | análise |
| parametro | parâmetro |
| servico | serviço |
| integracoes | integrações |

Checklist:

- [ ] Não há formas ASCII em texto autoral.
- [ ] Terminações `-ção`, `-ções`, `-ária`, `-ório`, `-ência` estão acentuadas.
- [ ] Títulos, bullets e tabelas seguem a mesma regra.

---

## Regra 2: Nomes Técnicos Devem Ser Preservados

Nomes oficiais de tecnologia e APIs não devem ser aportuguesados nem alterados.

Usos corretos esperados:

- AdvPL;
- TLPP;
- Protheus;
- TOTVS;
- ExecBlock;
- DBSelectArea;
- RecLock;
- FWFormModel;
- FWFormView;
- WSSERVICE;
- WSMETHOD;
- TCQUERY.

Exemplos de issues:

| ❌ Incorreto | ✅ Correto |
| --- | --- |
| Exec Block | ExecBlock |
| DbSelectArea | DBSelectArea |
| WsMethod | WSMETHOD no nome técnico citado do recurso, ou `WsMethod` apenas se for o literal do código |
| Protheus/Tlpp | Protheus/TLPP |

Checklist:

- [ ] A capitalização dos nomes técnicos está correta.
- [ ] O texto não cria variantes inexistentes dos termos oficiais.
- [ ] O nome técnico citado corresponde ao símbolo real encontrado no código.

---

## Regra 3: Comentário Legado Sem Acentos Só Pode Aparecer como Citação Literal

Cabeçalhos antigos em ADVPL frequentemente trazem `Descricao`, `Funcao`, `Objetivo`, `Nao`, `Parametros` sem acentuação. Isso só é aceitável quando a documentação deixa claro que se trata de citação literal do fonte.

Exemplos aceitáveis:

- `Cabeçalho original: "Descricao: atualiza titulos em aberto"`
- bloco citado literalmente do comentário de origem.

Exemplos de issue:

- o documento escreve `Descricao:` em texto novo, sem indicar que é uma reprodução literal do fonte;
- o resumo inferido repete o ASCII legado sem aspas nem contextualização.

Checklist:

- [ ] Texto autoral está acentuado.
- [ ] Texto legado sem acento aparece apenas como citação literal.
- [ ] A auditoria diferencia erro de escrita e reprodução fiel de comentário antigo.

---

## Regra 4: Linguagem Técnica Deve Ser Clara e Rastreável

Evitar formulações vagas quando a documentação deveria apontar evidências concretas.

Evitar:

- talvez;
- aparentemente;
- provavelmente;
- etc.;
- "faz várias coisas";
- "integra com diversas tabelas" sem listar ao menos as detectadas.

Preferir:

- `Não identificado no código` quando a evidência não existe;
- `A inferência automática indica...` quando a conclusão vem de heurística;
- `O fonte acessa SA1 e SC5 via DBSelectArea/RecLock` quando isso for comprovável;
- `O documento diverge do cabeçalho legado` quando houver conflito.

Checklist:

- [ ] Não há frases vagas sem evidência.
- [ ] Lacunas são explicitadas como lacunas.
- [ ] A redação diferencia fato observado e inferência.

---

## Regra 5: Frases Completas e Consistentes

A documentação deve ser legível e assertiva.

Validar:

- frases completas, com sujeito e verbo;
- concordância verbal e nominal;
- enumerações com pontuação coerente;
- ausência de saudações, informalidade ou comentários meta.

Exemplos de issue:

| ❌ Incorreto | ✅ Correto |
| --- | --- |
| Integrações externas. ExecBlocks. Tabelas. | O fonte expõe integrações externas, usa ExecBlock e acessa tabelas de negócio. |
| Talvez atualize pedidos. | A documentação não comprova atualização de pedidos; marcar como `Não identificado no código` ou apontar a evidência real. |

Checklist:

- [ ] Frases completas.
- [ ] Concordância correta.
- [ ] Linguagem profissional e direta.

---

## Busca Rápida Recomendada

Termos ASCII frequentes para localizar erros:

```text
\b(documentacao|analise|parametro|integracao|servico|funcao|metodo|validacao|configuracao|referencia|observacao|negocio)\b
```

Expressões vagas:

```text
\b(talvez|aparentemente|provavelmente|etc\.|varias coisas|diversas tabelas)\b
```

---

## Score de Escrita

Sugestão de cálculo:

- 100: sem problemas de escrita;
- 95-99: deslizes pontuais sem comprometer compreensão;
- 90-94: problemas recorrentes, mas localizados;
- abaixo de 90: problema crítico de qualidade textual.
