#' @title Consultar a situação do acompanhamento
#'
#' @usage
#' tar_voila_status()
#'
#' @description
#' Junta o estado do agente, a fila local e o que o servidor sabe do plano. Só lê:
#' não sobe e não encerra nada.
#'
#' @details
#' O agente e a fila são lidos nesta máquina. O andamento vem de
#' `GET /v1/plans/{PLAN_ID}`. Ao ser mostrado no console, cada item indisponível
#' aparece com o motivo.
#'
#' @section Flow Chart:
#' `r sub("width=[^ ]+ ", "", flow_embed(flow_view(tar_voila_status, prefix = "##", code = FALSE), "tar_voila_status", alt = "Fluxograma de tar_voila_status"))`
#'
#' @section Propriedades:
#' | Propriedade | Conteúdo |
#' | :--- | :--- |
#' | `active` | `TRUE` com o agente em execução |
#' | `agent` | lista com `pid` e `reason`, o motivo quando inativo |
#' | `queued` | registros gravados na fila local e ainda não confirmados |
#' | `server` | lista com `url`, `plan` (resposta do servidor) e `reason` |
#'
#' @returns Objeto S7 `tar_voila_status`, com as propriedades da tabela acima.
#'
#' @seealso [tar_voila_start()], [tar_voila_stop()]
#'
#' @examples
#' tar_voila_status()
#'
#' @export
tar_voila_status <- function() {
  ## Sem sessao nao ha agente nem plano a consultar
  session <- voila_state$session
  if (is.null(session)) {
    start_reason <- "tar_voila_start() ainda n\u00e3o foi chamada"
    status <- tar_voila_status_class(
      active = FALSE,
      agent = list(reason = start_reason),
      queued = 0L,
      server = list(reason = start_reason)
    )
    return(status)
  }

  ## Le o agente
  is_active <- session@agent$is_alive()
  agent_info <- list(pid = session@agent$get_pid())
  if (!is_active) {
    agent_info$reason <- paste0("encerrado (c\u00f3digo ", session@agent$get_exit_status(), ")")
  }

  ## Consulta o plano no servidor
  response <- tar_voila_server_get(
    config = session@config,
    path = paste0("/v1/plans/", session@plan@PLAN_ID)
  )
  server_info <- list(url = session@config@url, reason = response$reason)
  if (is.null(response$reason)) {
    server_info$plan <- response$body
  }

  ## Junta as tres leituras
  status <- tar_voila_status_class(
    active = is_active,
    agent = agent_info,
    queued = tar_voila_queue_count(session@config@tar_voila_targets_store),
    server = server_info
  )

  # Retorna a situacao
  return(status)
}
####
## Fim
#
