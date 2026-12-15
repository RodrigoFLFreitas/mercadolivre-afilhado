# pedido.routes.tlpp

## Fonte original
- Caminho: [server/src/pedido.routes.tlpp](../../../server/src/pedido.routes.tlpp)
- Tipo: Mapa de rotas REST
- Linhas: 420
- Última modificação do fonte: 14/05/2026 09:10:00
- Última modificação da documentação: 14/05/2026 09:30:00

## Objetivo
Expõe as rotas REST de pedidos de compra, delegando autenticação e consultas para classes de aplicação e repositórios internos.

## Contrato
### Assinatura
```advpl
User Function getPedidos()
User Function getPedidoDetail()
User Function postPedido()
Static Function validPedido(cNum) as logical
```
### Parâmetros
| Nome | Tipo | Default | Descrição |
|---|---|---|---|
| cNum | character | - | Número do pedido consultado. |
### Constantes
| Constante | Valor | Significado |
|---|---|---|
| STATUS_OK | 'A' | Pedido aprovado. |

## Fluxo de execução
```text
pedido.routes.tlpp
+-- publica endpoints REST
|   +-- GET portal/v1/pedidos (linha 30)
|   +-- GET portal/v1/pedidos/:id (linha 70)
|   +-- POST portal/v1/pedidos (linha 110)
+-- delega a funções estáticas: validPedido
```

## Dados consumidos
### Tabelas / Aliases
| Alias | Uso | Campos relevantes |
|---|---|---|
| SC7 | SQL | C7_NUM, C7_FORNECE, C7_EMISSAO |
| SA2 | SQL | A2_COD, A2_NOME |

### Parâmetros do sistema
| Parâmetro | Default | Uso |
|---|---|---|
| MV_PORTAL | .T. | Habilita o portal de compras. |

## Pontos de atenção e divergências
1. Alta - Consulta SQL sem filtro de filial pode retornar registros de outras filiais. Referência: TDN TCQuery.
2. Média - Falta validação de número de pedido vazio antes da query.

## Referências oficiais da TOTVS
- [TCQuery](https://tdn.totvs.com/display/tec/TCQuery)
- [WSRESTFUL](https://tdn.totvs.com/display/tec/WSRESTFUL)
