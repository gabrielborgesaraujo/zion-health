package com.gabrielaraujo.backend.domain.system

/**
 * Estado operacional de um componente do sistema.
 *
 * Entidade de domínio pura — sem qualquer dependência de framework (Spring/JPA),
 * conforme a regra hexagonal do projeto: o core não conhece infraestrutura.
 */
data class SystemStatus(
    val service: String,
    val state: State,
) {
    enum class State { UP, DEGRADED, DOWN }
}
