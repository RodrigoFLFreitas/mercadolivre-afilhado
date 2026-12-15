# Política local de comentários no fonte

Vale para linhas novas de AdvPL/TLPP, inclusive código gerado a partir de templates e exemplos de
skills. Nem o estilo do código existente nem o dos templates autorizam o que esta política proíbe:
comentário que só narra o código sai; o que explica o porquê fica, traduzido para pt-BR.

## Comentários inline

Prefira deixar a intenção no nome, na estrutura ou no tipo. Comentário inline explica o porquê que o
código não deixa evidente: restrição do framework, workaround de build, motivo de reposicionar uma
área, efeito colateral conhecido de rotina padrão ou regra de negócio.

```advpl
// ZAE e exclusiva por filial - SetFilial obrigatorio antes do Seek
// Build 12.1.2410 nao expoe FSize em thread REST - usar Directory
```

Em comentários inline novos, nunca escrever:

- data, autoria ou histórico da alteração, como `// Alterado em 18/05/2026 por Fulano`; isso vai
  para a mensagem de commit ou para o pull request;
- comentário que repete o código, como `// Loop`, `// Build headers` ou `// Inicio Begin Sequence`;
- marcador de início ou fim de alteração.

Nenhuma linha nova, inline ou de cabeçalho, cita atividade, chamado, tarefa, issue, pull request,
ticket, sprint, versão interna ou fase de projeto (como `Ajuste chamado SD-4821`). A versão do
Protheus no cabeçalho não é versão interna.

Separadores e banners são opcionais e seguem o estilo do fonte. Quando usados, só com caracteres
ASCII (`-`, `=`): o traço de desenho de caixa não existe em CP-1252. O texto que vier entre eles
segue as mesmas regras das demais linhas novas; a descrição da rotina fica na documentação de
cabeçalho, e não repetida no banner.

## Autoria e cabeçalho de documentação

Nenhuma linha nova atribui autoria ou participação a ferramenta ou assistente de IA.

Data e autoria só aparecem nas tags de cabeçalho próprias para isso: autor e data de criação, que a
documentação de cabeçalho exige em todo código novo, e `@history`, com a descrição da mudança, só
quando o fonte já o usa. O autor é a pessoa responsável pela entrega, nunca uma IA, um valor de
exemplo (como `Author Name` ou `Dev Team`) ou o autor copiado de código existente. Use o
`git config user.name` quando ele trouxer o nome de uma pessoa (não de bot, conta de serviço ou IA).
Senão, pergunte a quem acompanha a entrega. Sem resposta, escreva `A definir` na tag de autor e
relate a pendência: a tag continua no cabeçalho, porque a documentação de cabeçalho a exige.

## Escopo e revisão

Não limpar comentários legados sem demanda explícita, mas atualizar ou remover o comentário que a
própria mudança deixou incorreto. Antes de concluir uma mudança em `.prw`, `.prg`, `.prx`, `.tlpp`,
`.ch` ou `.aph`, revisar as linhas adicionadas no diff e remover o comentário inline novo que só
narra o código ou que esta política proíbe. Aviso de licença e diretiva de ferramenta (como
`NOSONAR`) ficam.
