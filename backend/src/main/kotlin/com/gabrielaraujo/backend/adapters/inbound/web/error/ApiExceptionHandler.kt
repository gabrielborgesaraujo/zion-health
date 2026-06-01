package com.gabrielaraujo.backend.adapters.inbound.web.error

import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatus
import org.springframework.http.ProblemDetail
import org.springframework.web.bind.MethodArgumentNotValidException
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import java.net.URI
import java.time.Instant

/**
 * Tratamento global de erros seguindo RFC 7807 (Problem Details).
 *
 * Garante um formato de erro consistente em toda a API. Mensagens são genéricas
 * por padrão — nunca vazar stack traces ou detalhes internos ao cliente.
 */
@RestControllerAdvice
class ApiExceptionHandler {
    private val log = LoggerFactory.getLogger(javaClass)

    @ExceptionHandler(MethodArgumentNotValidException::class)
    fun handleValidation(ex: MethodArgumentNotValidException): ProblemDetail {
        val problem =
            ProblemDetail.forStatusAndDetail(
                HttpStatus.BAD_REQUEST,
                "Um ou mais campos são inválidos.",
            )
        problem.type = URI.create("https://docs.zion.health/errors/validation")
        problem.title = "Erro de validação"
        problem.setProperty("timestamp", Instant.now())
        problem.setProperty(
            "errors",
            ex.bindingResult.fieldErrors.associate { it.field to (it.defaultMessage ?: "inválido") },
        )
        return problem
    }

    @ExceptionHandler(Exception::class)
    fun handleUnexpected(ex: Exception): ProblemDetail {
        log.error("Erro não tratado", ex)
        val problem =
            ProblemDetail.forStatusAndDetail(
                HttpStatus.INTERNAL_SERVER_ERROR,
                "Ocorreu um erro inesperado. Tente novamente mais tarde.",
            )
        problem.type = URI.create("https://docs.zion.health/errors/internal")
        problem.title = "Erro interno"
        problem.setProperty("timestamp", Instant.now())
        return problem
    }
}
