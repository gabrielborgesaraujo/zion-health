package com.gabrielaraujo.backend.application.system.port.inbound

import com.gabrielaraujo.backend.domain.system.SystemStatus

/**
 * Porta de entrada (caso de uso): consultar o status operacional do serviço.
 *
 * Adapters inbound (REST) dependem desta interface, nunca da implementação —
 * é o contrato que a camada de aplicação expõe para fora.
 */
fun interface GetSystemStatusUseCase {
    fun execute(): SystemStatus
}
