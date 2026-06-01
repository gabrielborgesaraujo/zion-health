package com.gabrielaraujo.backend

import org.junit.jupiter.api.Test
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.testcontainers.service.connection.ServiceConnection
import org.springframework.test.context.DynamicPropertyRegistry
import org.springframework.test.context.DynamicPropertySource
import org.testcontainers.containers.PostgreSQLContainer
import org.testcontainers.junit.jupiter.Container
import org.testcontainers.junit.jupiter.Testcontainers

/**
 * Sobe o contexto completo contra um PostgreSQL real (Testcontainers), exercitando
 * a MESMA `application.yaml` de produção (schema `app`, Flyway, JPA validate). O
 * Flyway aplica a V1, concede privilégios ao role de runtime (`zion_app`, criado
 * pelo init script) e o Hibernate valida o schema.
 *
 * Usamos `@DynamicPropertySource` para os poucos deltas de teste — em vez de um
 * `application.yaml` em test/resources, que SOMBREARIA o de produção por inteiro.
 */
@SpringBootTest
@Testcontainers
class BackendApplicationTests {
    companion object {
        @Container
        @ServiceConnection
        @JvmStatic
        val postgres: PostgreSQLContainer<*> =
            PostgreSQLContainer("postgres:17-alpine")
                .withDatabaseName("zion")
                .withUsername("zion_migrator")
                .withInitScript("testcontainers/init.sql")

        @JvmStatic
        @DynamicPropertySource
        fun flywayProperties(registry: DynamicPropertyRegistry) {
            // O Flyway roda com o usuário do container (o migrator), não com o par
            // fixo do compose; o placeholder do role de runtime herda o default (zion_app).
            registry.add("spring.flyway.user", postgres::getUsername)
            registry.add("spring.flyway.password", postgres::getPassword)
        }
    }

    @Test
    fun contextLoads() {
    }
}
