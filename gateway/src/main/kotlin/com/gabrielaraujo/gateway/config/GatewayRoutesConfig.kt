package com.gabrielaraujo.gateway.config

import org.springframework.beans.factory.annotation.Value
import org.springframework.cloud.gateway.server.mvc.filter.BeforeFilterFunctions.uri
import org.springframework.cloud.gateway.server.mvc.handler.GatewayRouterFunctions.route
import org.springframework.cloud.gateway.server.mvc.handler.HandlerFunctions.http
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.web.servlet.function.RequestPredicates.path
import org.springframework.web.servlet.function.RouterFunction
import org.springframework.web.servlet.function.ServerResponse

/**
 * Rotas da borda. Fase 0: encaminha as requisições `/api` para o core (backend).
 *
 * O destino é injetado pelo filtro `before(uri(...))` — no gateway MVC o handler
 * `http()` lê a URI-alvo desse atributo. Na Fase 1 estas rotas passam a exigir
 * sessão autenticada e a propagar o token do Keycloak ao resource server.
 */
@Configuration
class GatewayRoutesConfig {
    @Bean
    fun backendApiRoutes(
        @Value("\${zion.backend.uri}") backendUri: String,
    ): RouterFunction<ServerResponse> =
        route("backend-api")
            .route(path("/api/**"), http())
            .before(uri(backendUri))
            .build()
}
