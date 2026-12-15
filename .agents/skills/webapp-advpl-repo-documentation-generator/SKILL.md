---
name: webapp-advpl-repo-documentation-generator
description: "Gera documentação de repositório para bases ADVPL/TLPP. Use quando o Codex precisar documentar arquivos `.prw` ou `.tlpp`, explicar o que cada fonte faz, criar `docs/` ou `documentacao` para um repositório Protheus, espelhar a estrutura real dos fontes dentro de `docs/` ou regenerar a documentação após mudanças nos fontes. Detecta automaticamente a arquitetura dos fontes em vez de presumir pastas como `Fontes/`. Suporta um modo de análise `deep` que produz documentação detalhada por arquivo com contrato, fluxo, comparação entre cabeçalho e código e referências oficiais da TOTVS via Context7. A saída é sempre descritiva: registra o que o fonte faz, sem recomendações, próximos passos ou classificação de severidade."
user-invocable: true
disable-model-invocation: true
metadata:
  version: '1.2.0'
---

# Gerador de documentação de repositório ADVPL/TLPP

Gera documentação para qualquer repositório ADVPL/TLPP sem assumir uma convenção fixa de pastas.

## Estilo descritivo

Esta skill é **somente geradora de documentação**. Em qualquer modo, tudo que ela produz é descritivo: registra o que o fonte faz, quais dados ele lê e grava, o que o cabeçalho declara e o que o código implementa.

Nunca inclua na documentação gerada:

- recomendações, sugestões de correção, refatoração ou melhoria;
- próximos passos, planos de ação, pendências ou encaminhamentos ("confirmar com o analista", "verificar com o responsável");
- classificação de severidade, criticidade, risco ou prioridade;
- julgamento de qualidade do código;
- rótulos avaliativos como "bug", "problema", "ponto de atenção" ou "má prática".

Fatos observados no código são registrados como fatos. Registrar que uma data está fixa em `arquivo.prw:412` é descrição; classificar isso como bug crítico a corrigir não é. Incertezas continuam sendo sinalizadas ("comportamento inferido a partir da estrutura", "não determinável a partir do código"), porque isso também descreve o estado do conhecimento sobre o fonte.

## Modos

A skill possui dois modos de execução:

- **default** — executa apenas o gerador (`scripts/generate-advpl-repo-docs.ps1`) e valida a saída. O Markdown por arquivo é gerado a partir de inferência estrutural + cabeçalho `Protheus.doc`. É rápido e suficiente para fontes simples.
- **deep** — após o gerador rodar, o agente **reescreve cada Markdown** com descrição minuciosa: contrato real, fluxo em árvore, mapeamento completo das funções estáticas, dados consumidos (tabelas/parâmetros/variáveis externas), comparação entre o que o cabeçalho declara e o que o código faz, chamadores e referências oficiais da TOTVS validadas via Context7. `README.md` e `REFERENCIAS-TOTVS.md` são reorganizados com diagrama de pipeline, resumo de cabeçalho vs. código e agrupamento por categoria funcional.

### Como ativar o modo deep

Detecte no prompt do usuário qualquer um destes gatilhos:

- argumento `deep`, `--deep`, `mode=deep`, `modo deep` na invocação
- frases como "análise minuciosa de cada arquivo", "documentação detalhada", "use Context7 oficial da TOTVS", "obtenha referências oficiais da TOTVS"
- pedido explícito de "reescrever cada doc com contrato/fluxo/dados consumidos"

Quando ativado, **siga integralmente** as instruções de [references/deep-analysis.md](references/deep-analysis.md). Esse arquivo define a estrutura mínima de cada Markdown no modo deep, o checklist por arquivo e os limites de uso do Context7.

## Diferenças operacionais entre modo padrão e modo deep

- **Modo padrão (`default`)** — termina no script `scripts/generate-advpl-repo-docs.ps1`. O gerador produz `README.md`, `REFERENCIAS-TOTVS.md` e um Markdown por fonte com a estrutura padrão de 7 seções. Nesse modo, `REFERENCIAS-TOTVS.md` permanece em **lista plana** e o README traz inventário, raízes detectadas e arquivos ignorados.
- **Modo deep** — sempre começa pela saída do modo padrão, mas **não termina nela**. O agente precisa reler os fontes, reescrever cada Markdown, reescrever `README.md` e reorganizar `REFERENCIAS-TOTVS.md` por categoria funcional. O script padrão não gera sozinho as seções adicionais de contrato, fluxo, cabeçalho vs. código e consolidações do modo deep.
- Se o usuário não pediu modo deep, **não sintetize manualmente** as seções extras do deep. Use e valide apenas o contrato do modo padrão.

## Fluxo de trabalho

1. Definir a raiz do repositório.
- Por padrão, use a raiz atual do workspace.
- Mantenha as ferramentas auxiliares dentro desta skill.
- Não crie scripts auxiliares locais do repositório em `tools/` nem na raiz do projeto.

2. Detectar a arquitetura dos fontes antes de escrever a documentação.
- Varra o repositório em busca de `.prw` e `.tlpp`.
- Não presuma `Fontes/`, `src/`, `custom/`, `erp/` ou qualquer outro caminho fixo.
- Trate o conjunto real de arquivos como fonte da verdade da arquitetura.
- Se nenhum arquivo ADVPL/TLPP for encontrado, pare e reporte isso claramente.

3. Obter referências oficiais da TOTVS quando elas melhorarem materialmente a documentação.
- Prefira as fontes oficiais do Context7 listadas em [references/totvs-context7.md](references/totvs-context7.md).
- Use referências oficiais para MVC, TLPP, ExecBlock, DBSelectArea, RecLock, TCQUERY, WSSERVICE/WSMETHOD e conceitos correlatos do framework.
- Mantenha a lista consolidada de referências em `docs/REFERENCIAS-TOTVS.md`.

4. Gerar a documentação com o script empacotado.

```powershell
$exe = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell.exe' }
& $exe -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>\scripts\generate-advpl-repo-docs.ps1" -Root "<repo-root>"
```

- Por padrão, a documentação é gravada em `<repo-root>\docs`. Use `-DocsFolderName "<name>"` para mudar apenas o nome da pasta, ainda dentro de `<repo-root>`, ou `-DocsPath "<absolute-or-relative-path>"` para escrever em qualquer local. Caminhos absolutos são usados como estão; caminhos relativos são resolvidos a partir de `<repo-root>`. Exemplos:
  - `-DocsFolderName "documentacao"` → `<repo-root>\documentacao`
  - `-DocsPath "../protheus-docs"` → pasta irmã ao lado do repositório
  - `-DocsPath "D:\dev-docs\star-g-protheus"` → caminho absoluto fora do repositório
- O script se recusa a rodar quando o caminho resolvido da documentação é igual à raiz do repositório ou a contém. Isso protege o usuário de apagar todos os `.md` do repositório durante a limpeza de órfãos.
- O gerador empacotado já incorpora as regras de normalização e inferência que antes exigiam reparo posterior, então o Markdown deve sair no padrão final já na primeira execução.
- Deixe o script espelhar cada fonte como `<docs-root>/<relative-source-path>.md`.
- Mantenha a raiz do repositório limpa: o script já vive dentro da skill.
- Compatibilidade: o script funciona no Windows PowerShell 5.1 e no PowerShell 7+. O `-ExecutionPolicy Bypass` se aplica apenas ao processo filho; a política global da máquina do usuário não é alterada.

5. Validar a saída.
- Reconcilie as contagens: `total de .prw/.tlpp encontrados no repositório == "Arquivos documentados" + "Arquivos ignorados"`. Ambos os números são impressos no stdout e registrados em `docs/README.md`.
- Inspecione `docs/README.md`, incluindo a seção `Arquivos ignorados` quando existir, para confirmar que apenas caminhos excluídos por convenção (`.vscode`, `bin`, `obj`, ...) foram pulados.
- Inspecione pelo menos um arquivo menor e um arquivo maior ou mais crítico.
- Sinalize incertezas quando o código não oferecer contexto suficiente para um resumo funcional confiável.

6. (Somente no modo deep) Enriquecer cada Markdown gerado com a estrutura de análise minuciosa.
- Aplique isso somente quando um dos gatilhos do modo deep listados em **Modos** for detectado no prompt do usuário.
- Siga [references/deep-analysis.md](references/deep-analysis.md) literalmente: ele é o contrato do que cada Markdown por arquivo deve conter no modo deep.
- Para cada arquivo documentado, **leia o fonte completo** com a ferramenta `Read` sobre todo o `.prw`/`.tlpp`, em chunks quando houver mais de 2000 linhas, antes de reescrever a documentação. Nunca confie apenas na inferência estrutural do script.
- Resolva e consulte o Context7 uma única vez por sessão. Prefira `/gomesad/doc-advpl-tlpp` para API AdvPL/TLPP e `/websites/tdn_totvs_display_framework` para MVC/Framework. Limite: **3 chamadas ao Context7 por execução** (1 resolução + até 2 consultas).
- Após reescrever a documentação por arquivo, regenere `docs/README.md` com diagrama de pipeline, resumo de cabeçalho vs. código e parâmetros consolidados, e regenere `docs/REFERENCIAS-TOTVS.md` agrupando por categoria funcional (linguagem, acesso a dados, fiscal, UI, job/schedule, MVC etc.).
- Valide: toda documentação por arquivo precisa ter as seções mínimas, nenhuma URL TDN pode ser inventada, toda incerteza deve estar explicitamente sinalizada e nenhum documento pode conter recomendação, próximos passos ou severidade.

## Manutenção

- Para regressão local da própria skill, execute `tests/test-webapp-advpl-repo-documentation-generator.ps1`.
- O fixture permanente fica em `tests/fixtures/sample-repo` e cobre Web Service, MVC, REST TLPP e arquivos ignorados por convenção.
- O teste valida o gerador padrão, a limpeza de órfãos, a preservação de arquivos não Markdown e a estrutura mínima dos artefatos gerados.

## Contrato de saída

### Modo padrão (`default`)

- Criar `docs/README.md`.
- Criar `docs/REFERENCIAS-TOTVS.md` em **lista plana**, sem agrupamento por categoria funcional.
- Criar um arquivo Markdown por fonte ADVPL/TLPP em `docs/<relative-source-path>.md`.
- Abrir todo Markdown gerado com o bloco `<!-- AVISO PARA AGENTES DE IA ... -->` descrito em [references/output-structure.md](references/output-structure.md). Ele é invisível em renderizadores Markdown e avisa agentes de IA que o documento é de leitura humana, pode estar desatualizado e não substitui a leitura do fonte.
- Preservar a estrutura real de pastas do repositório dentro de `docs/`.
- Incluir a data/hora da última modificação da documentação em cada documento por arquivo.
- Manter o README focado em inventário, raízes detectadas, contagens e arquivos ignorados; diagrama de pipeline e consolidações ficam para o modo deep.
- Não deixar `docs/.advpl-doc-manifest.json` para trás. O script rastreia os arquivos gerados em memória e apaga o manifesto, inclusive sobras de execuções antigas, ao final da operação.

### Modo deep (estende o modo padrão)

O gerador padrão continua responsável apenas pelo esqueleto inicial. As seções adicionais abaixo surgem na etapa de reescrita do agente, nunca como saída direta do script.

Além do contrato padrão, todo Markdown por arquivo deve conter as seções mínimas definidas em [references/deep-analysis.md](references/deep-analysis.md):

- **Aviso para agentes de IA** (bloco `<!-- ... -->` do gerador padrão, preservado literalmente na primeira linha; vale também para `README.md` e `REFERENCIAS-TOTVS.md`).
- **Fonte original** (caminho, tipo, linhas, data/hora).
- **Objetivo** (texto autoral baseado no código, não apenas no cabeçalho).
- **Contrato** (assinatura, parâmetros, retorno, constantes).
- **Fluxo de execução** (diagrama em árvore das ramificações).
- **Funções estáticas** (contrato + lógica + queries + efeitos colaterais de cada uma).
- **Dados consumidos** (tabelas/aliases, parâmetros, variáveis externas).
- **Cabeçalho vs. código** (o que o cabeçalho declara, o que o código faz e referência `arquivo:linha`, sem severidade).
- **User Functions e funções estáticas** (lista, indicando quais não têm chamador identificado no repositório).
- **Includes**.
- **Chamadores conhecidos** (rotinas `u_*` que chamam o fonte, além de `@see`).
- **Referências oficiais da TOTVS** (links TDN validados via Context7 + link para `REFERENCIAS-TOTVS.md`).

E ainda:

- `docs/README.md` deve trazer diagrama de pipeline em ASCII, inventário com Tipo+Linhas, tabelas customizadas consolidadas, parâmetros consolidados e o resumo de cabeçalho vs. código.
- `docs/REFERENCIAS-TOTVS.md` deve agrupar referências por **categoria funcional** (linguagem, acesso a dados, parâmetros, fiscal, UI, job/schedule, MVC, WS/relatórios, bibliotecas customizadas).

## Arquivos de apoio

- Leia [references/output-structure.md](references/output-structure.md) quando precisar do layout exato de saída e da estratégia de limpeza.
- Leia [references/totvs-context7.md](references/totvs-context7.md) antes de resolver bibliotecas no Context7 para referências oficiais da TOTVS.
- Leia [references/deep-analysis.md](references/deep-analysis.md) **antes de iniciar o modo deep**. Esse arquivo é o checklist por arquivo e a estrutura mínima do Markdown enriquecido.

## Observações

- Prefira o cabeçalho do fonte (`Protheus.doc`, `Objetivo:`, `Descricao:`) quando ele existir, mas nunca confie nele cegamente.
- Não espere que o script padrão entregue automaticamente contrato, fluxo, pipeline e agrupamento categorizado de referências; isso pertence exclusivamente à etapa deep.
- Sempre valide o cabeçalho contra o código real: comentários e docstrings podem estar desatualizados, copiados de outra rotina ou simplesmente errados.
- Cruze objetivo declarado, parâmetros, retorno e efeitos colaterais com o que o código realmente faz, incluindo funções chamadas, tabelas acessadas, campos gravados, Model do MVC e rotas WSSERVICE.
- Quando o cabeçalho e o código divergirem, documente o que o código realmente faz e registre a divergência como fato, sem qualificar qual lado está errado e sem propor correção.
- Recorra à inferência estrutural apenas quando o arquivo não se explicar sozinho e marque qualquer propósito funcional inferido como incerto quando o código for ambíguo.
- Mantenha a documentação concisa, mas específica o suficiente para mantenedores, desenvolvedores e analistas funcionais.

## Estilo de escrita (pt-BR)

Toda a documentação gerada deve estar em português do Brasil e DEVE usar acentuação correta. Isso se aplica à saída do script empacotado e também a qualquer texto em pt-BR que você, como agente, escreva ao enriquecer, reescrever ou complementar a documentação gerada.

- Sempre escreva formas acentuadas: `documentação`, `referência`, `função`, `integração`, `parâmetro`, `análise`, `descrição`, `observação`, `código`, `saída`, `serviço`, `método`, `padrão`, `negócio`, `já`, `também`, `não`, `última`, `relatório`, `extensão`, `lógica`, `validação`, `configuração`, `emissão eletrônica`, `responsável`, `técnico`, `área`, `cabeçalho`, `comentário`.
- Nunca escreva formas sem acento como `documentacao`, `referencia`, `funcao`, `descricao`, `codigo`, `nao`, `tambem`, `metodo` ou `relatorio` em conteúdo novo.
- Quando o cabeçalho original do fonte usar português sem acentuação, comum em fontes legados, cite-o literalmente. Não "corrija" silenciosamente o texto de origem. Apenas o texto novo, autoral ou inferido, deve seguir esta regra.
- Se você editar [scripts/generate-advpl-repo-docs.ps1](scripts/generate-advpl-repo-docs.ps1), mantenha-o salvo como **UTF-8 com BOM** para que o Windows PowerShell 5.1 leia corretamente os literais acentuados. O arquivo já possui BOM; não o remova.
