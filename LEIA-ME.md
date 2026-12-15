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

Se "Preço e desconto" falhar com 403, o Mercado Livre não liberou essa consulta para a sua aplicação. Nesse caso a busca automática não funciona, mas **Cadastrar na mão** continua funcionando.

## Uso diário

1. **Escolher**: clique em Buscar ofertas e aprove as boas.
2. **Gerar links**: copie os endereços, gere os links no painel de afiliados e cole de volta na mesma ordem. Se o gerador aceitar só um por vez, use Copiar endereço em cada linha.
3. **Postar**: confira o preço, copie a foto, cole no WhatsApp, copie o texto, cole na legenda e envie. Depois clique em Já postei.

Para a Shopee, use **Cadastrar na mão** com o link criado no painel de afiliados dela.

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
