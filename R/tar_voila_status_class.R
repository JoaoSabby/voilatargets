#' @title Classe S7 da situação do acompanhamento
#' @description Resposta de `tar_voila_status()`. A classe se chama `tar_voila_status`; o
#'   objeto tem o sufixo `_class` porque a função pública usa o mesmo nome.
#' @param active Agente em execução.
#' @param agent Lista com `pid` e `reason` (motivo quando inativo).
#' @param queued Registros gravados na fila local e ainda não confirmados.
#' @param server Lista com `url`, `plan` (resposta do servidor) e `reason` (motivo quando
#'   não há resposta).
#' @returns Objeto S7 `tar_voila_status`.
#' @importFrom S7 new_class class_logical class_list class_integer method<-
#' @importFrom cli cli_rule cli_alert_success cli_alert_danger cli_bullets
#' @noRd
tar_voila_status_class <- new_class(
  name = "tar_voila_status",
  package = "voilatargets",
  properties = list(
    active = class_logical,
    agent = class_list,
    queued = class_integer,
    server = class_list
  )
)

# Mostra a situacao em linhas curtas, com o motivo de cada falha
method(print, tar_voila_status_class) <- function(x, ...) {
  cli_rule(left = "Voil\u00e0")

  ## Agente
  agent_info <- x@agent
  if (x@active) {
    cli_alert_success("Agente ativo (pid {agent_info$pid})")
  } else {
    cli_alert_danger("Agente inativo: {agent_info$reason}")
  }

  ## Servidor e passos
  server_info <- x@server
  plan_info <- server_info$plan
  if (is.null(plan_info)) {
    cli_alert_danger("Servidor: {server_info$reason}")
  } else {
    cli_alert_success("Servidor {.url {server_info$url}} respondendo")
    cli_bullets(c(
      "*" = "Pipeline {plan_info$PIPELINE}, run {plan_info$RUN}, estado {plan_info$STATE}",
      "*" = "{plan_info$STEPS_DONE} de {plan_info$STEPS_TOTAL} passos conclu\u00eddos",
      "*" = "{plan_info$STEPS_ERRORED} com erro",
      "*" = "\u00daltimo registro em {plan_info$LAST_RECORD}"
    ))
  }

  ## Fila local
  cli_bullets(c("*" = "Registros na fila local: {x@queued}"))

  # Retorna o proprio objeto, sem mostrar
  return(invisible(x))
}
####
## Fim
#
