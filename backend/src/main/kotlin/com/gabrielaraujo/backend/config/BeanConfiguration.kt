package com.gabrielaraujo.backend.config

import com.gabrielaraujo.backend.application.system.SystemStatusService
import com.gabrielaraujo.backend.application.system.port.inbound.GetSystemStatusUseCase
import org.springframework.beans.factory.annotation.Value
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

/**
 * Fiação (wiring) dos casos de uso como beans Spring.
 *
 * Mantém a camada de aplicação livre de anotações de framework — apenas o
 * pacote `config` conhece o Spring e instancia as implementações dos ports.
 */
@Configuration
class BeanConfiguration {
    @Bean
    fun getSystemStatusUseCase(
        @Value("\${spring.application.name}") applicationName: String,
    ): GetSystemStatusUseCase = SystemStatusService(applicationName)
}
