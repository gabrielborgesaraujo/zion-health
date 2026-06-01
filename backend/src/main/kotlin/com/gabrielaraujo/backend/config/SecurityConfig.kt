package com.gabrielaraujo.backend.config

import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.annotation.web.invoke
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.web.SecurityFilterChain

/**
 * Segurança do backend (resource server interno).
 *
 * Fase 0: stateless e sem autenticação real — expõe apenas os stubs públicos
 * (ping, actuator de saúde, OpenAPI) e nega o resto. A validação de JWT do
 * Keycloak via JWKS e a malha Zero Trust (mTLS gateway↔backend) entram na
 * Fase 1 (Núcleo de Segurança).
 */
@Configuration
class SecurityConfig {
    @Bean
    fun securityFilterChain(http: HttpSecurity): SecurityFilterChain {
        http {
            // CSRF é responsabilidade do BFF (gateway); o backend é stateless.
            csrf { disable() }
            sessionManagement { sessionCreationPolicy = SessionCreationPolicy.STATELESS }
            authorizeHttpRequests {
                authorize("/api/v1/ping", permitAll)
                authorize("/actuator/health/**", permitAll)
                authorize("/actuator/info", permitAll)
                authorize("/v3/api-docs/**", permitAll)
                authorize("/swagger-ui/**", permitAll)
                authorize("/swagger-ui.html", permitAll)
                authorize(anyRequest, authenticated)
            }
        }
        return http.build()
    }
}
