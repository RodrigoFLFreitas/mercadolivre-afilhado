# Achadinhos

Programa que roda só neste computador. Ele procura ofertas entre os mais vendidos do Mercado Livre, você aprova, e ele deixa foto e texto prontos para colar no seu grupo ou canal do WhatsApp.

## Abrir

1. Instale o Python 3.9 ou mais novo: https://www.python.org/downloads/ (marque **Add python.exe to PATH**).
2. Dê dois cliques em `Iniciar.bat`. A tela abre no navegador.
3. Deixe a janela preta aberta enquanto usa. Para encerrar, feche-a.

## Conectar ao Mercado Livre (uma vez)

Ser afiliado não dá acesso à busca. É preciso criar uma aplicação, com a sua conta:

1. Entre em https://developers.mercadolivre.com.br e abra a área de aplicações.
2. Crie uma aplicação. Se pedir um endereço de retorno (redirect URI), use um endereço `https://` seu; este programa não o utiliza.
3. Habilite o fluxo **Client Credentials** e deixe só permissão de leitura.
4. Copie o App ID e a chave secreta para **Ajustes** e salve.
5. Clique em **Testar conexão**. Os quatro itens devem aparecer como "funcionando".

Se "Preço e desconto" falhar com 403, o Mercado Livre não liberou essa consulta para a sua aplicação. A busca então traz os mais vendidos só com nome e foto. Clique em **Ver preço no site** e, na página do produto, em **Mandar para o Achadinhos**: o preço entra na mesma oferta.

## Uso diário

1. **Escolher**: clique em Buscar ofertas e aprove as boas.
2. **Gerar links**: copie os endereços, gere os links no painel de afiliados e cole de volta na mesma ordem. Se o gerador aceitar só um por vez, use Copiar endereço em cada linha.
3. **Postar**: confira o preço, copie a foto, cole no WhatsApp, copie o texto, cole na legenda e envie. Depois clique em Já postei.

## Botão "Mandar para o Achadinhos"

Em **Ajustes**, arraste o botão para a barra de favoritos. Na página de um produto do Mercado Livre ou da Shopee, clique nele: o programa abre com nome, preço e foto preenchidos. O programa precisa estar aberto. Sempre compare o preço com o do site antes de salvar, porque as lojas mudam as páginas.

Não depende do App ID do Mercado Livre. Se salvar sem o link de afiliado, a oferta fica em **Gerar links**.

## Compartilhar

Em **Postar**, o botão abre a janela de compartilhamento do Windows com a foto e o texto. É preciso ter o WhatsApp instalado pela Microsoft Store. Se o texto não aparecer na legenda, aperte Ctrl+V. Se o botão não aparecer, seu navegador não tem esse recurso: use Copiar foto e Copiar texto.

## Como sai a nota "Facilidade de venda" (0 a 100)

| Critério | Até |
| --- | --- |
| Posição entre os mais vendidos | 40 |
| Desconto (50% ou mais vale o máximo) | 30 |
| Preço baixo (até R$ 50 vale o máximo) | 20 |
| Frete grátis | 10 |

É uma regra simples, não uma previsão. Para mudar os pesos, edite a função `nota` em `achadinhos/regras.py`.

## Seus dados

Ficam na pasta `dados`. O arquivo `dados/credenciais.json` guarda a chave secreta sem criptografia: não envie essa pasta a ninguém. Para mudar de computador, copie a pasta inteira.
