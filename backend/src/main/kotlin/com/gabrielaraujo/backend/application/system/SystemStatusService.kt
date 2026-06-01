package com.gabrielaraujo.backend.application.system

import com.gabrielaraujo.backend.application.system.port.inbound.GetSystemStatusUseCase
import com.gabrielaraujo.backend.domain.system.SystemStatus

/**
 * Implementação do caso de uso de status.
 *
 * Propositalmente SEM anotações Spring: a camada application/domain não conhece
 * o framework. A instanciação como bean acontece em
 * [com.gabrielaraujo.backend.config.BeanConfiguration].
 */
class SystemStatusService(
    private val serviceName: String,
) : GetSystemStatusUseCase {
    override fun execute(): SystemStatus = SystemStatus(serviceName, SystemStatus.State.UP)
}
