package com.gabrielaraujo.backend.adapters.inbound.web.system

import com.gabrielaraujo.backend.application.system.port.inbound.GetSystemStatusUseCase
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.tags.Tag
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import java.time.Instant

/**
 * Adapter inbound REST de sondagem. Stub da Fase 0 que prova a fatia vertical
 * frontend → gateway → backend. Depende apenas do port (caso de uso).
 */
@RestController
@RequestMapping("/api/v1")
@Tag(name = "System", description = "Sondagem de saúde e status do serviço")
class PingController(
    private val getSystemStatus: GetSystemStatusUseCase,
) {
    @Operation(summary = "Ping de liveness do backend (stub da Fase 0)")
    @GetMapping("/ping")
    fun ping(): PingResponse {
        val status = getSystemStatus.execute()
        return PingResponse(
            service = status.service,
            status = status.state.name,
            timestamp = Instant.now(),
        )
    }

    data class PingResponse(
        val service: String,
        val status: String,
        val timestamp: Instant,
    )
}
