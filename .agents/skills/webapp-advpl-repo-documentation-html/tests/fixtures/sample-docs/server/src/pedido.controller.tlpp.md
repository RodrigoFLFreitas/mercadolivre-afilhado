# pedido.controller.tlpp

## Fonte original
- Caminho: [server/src/controller/pedido.controller.tlpp](../../../server/src/controller/pedido.controller.tlpp)
- Tipo: Controlador de aplicação
- Linhas: 180
- Última modificação da documentação: 14/05/2026 09:31:00

## Objetivo
Orquestra a regra de negócio de pedidos entre as rotas e os repositórios, aplicando validações de domínio.

## Contrato
### Assinatura
```advpl
Class PedidoController
Method New() Constructor
Method listar() as array
Method aprovar(cNum) as logical
```

## Fluxo de execução
```text
pedido.controller.tlpp
+-- recebe chamada da rota
+-- valida regra de negócio
```

## Dados consumidos
### Tabelas / Aliases
| Alias | Uso | Campos relevantes |
|---|---|---|
| SC7 | área ISAM | C7_NUM, C7_STATUS |

## Pontos de atenção e divergências
1. Baixa - Método aprovar não registra log de auditoria.

## Referências oficiais da TOTVS
- [TLPP Classes](https://tdn.totvs.com/display/tec/TLPP)
