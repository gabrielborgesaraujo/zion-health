package com.gabrielaraujo.gateway.config

import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.annotation.web.invoke
import org.springframework.security.web.SecurityFilterChain

/**
 * Segurança da borda (BFF).
 *
 * Fase 0: apenas roteia tráfego público (proxy das rotas sob `/api`) e expõe
 * o actuator de saúde. O login OIDC confidential + PKCE, a sessão em cookie
 * `__Host-`, o anti-CSRF e a checagem de Origin/Referer entram na Fase 1.
 */
@Configuration
class SecurityConfig {
    @Bean
    fun securityFilterChain(http: HttpSecurity): SecurityFilterChain {
        http {
            // O anti-CSRF do BFF é introduzido na Fase 1; por ora a borda é stateless.
            csrf { disable() }
            authorizeHttpRequests {
                authorize("/actuator/health/**", permitAll)
                authorize("/actuator/info", permitAll)
                authorize("/api/**", permitAll)
                authorize(anyRequest, authenticated)
            }
        }
        return http.build()
    }
}
