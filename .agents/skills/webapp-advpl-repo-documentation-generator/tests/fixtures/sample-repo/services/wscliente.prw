#include "totvs.ch"
WSSERVICE WSCLIENTE DESCRIPTION "servico de consulta de clientes"
    WSMETHOD GET LIST DESCRIPTION "lista clientes" WSSYNTAX "/clientes" PATH "/clientes"
END WSSERVICE

User Function WsCliente()
    dbSelectArea("SA1")
Return