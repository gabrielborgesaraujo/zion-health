package com.gabrielaraujo.backend.config

import io.swagger.v3.oas.models.OpenAPI
import io.swagger.v3.oas.models.info.Info
import io.swagger.v3.oas.models.info.License
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

/**
 * Metadados da documentação OpenAPI/Swagger do core de negócio.
 * UI disponível em `/swagger-ui.html`, spec em `/v3/api-docs`.
 */
@Configuration
class OpenApiConfig {
    @Bean
    fun zionOpenApi(): OpenAPI =
        OpenAPI().info(
            Info()
                .title("ZIon API")
                .description("API do core de negócio da plataforma de telemedicina ZIon.")
                .version("v1")
                .license(License().name("Proprietary")),
        )
}
