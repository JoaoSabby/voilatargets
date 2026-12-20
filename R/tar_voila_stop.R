#' @title Encerrar o acompanhamento do pipeline
#'
#' @usage
#' tar_voila_stop()
#'
#' @description
#' Encerra o agente antes do fim do pipeline. Em uso normal ela não é necessária: o
#' agente termina sozinho.
#'
#' @details
#' Envia `SIGTERM` e espera até 10 segundos, para o agente gravar o fim do plano
#' como interrompido quando o pipeline não terminou. Se ele não sair nesse prazo, é
#' encerrado à força e o servidor marca o pipeline como interrompido pela falta do
#' sinal de vida. O `targets::tar_make()` e o servidor não são afetados.
#'
#' @section Flow Chart:
#' `r sub("width=[^ ]+ ", "", flow_embed(flow_view(tar_voila_stop, prefix = "##", code = FALSE), "tar_voila_stop", alt = "Fluxograma de tar_voila_stop"))`
#'
#' @returns De forma invisível, `TRUE` quando o agente foi encerrado ou `FALSE`
#'   quando não havia agente ativo.
#'
#' @seealso [tar_voila_start()], [tar_voila_status()]
#'
#' @examples
#' tar_voila_stop()
#'
#' @export
tar_voila_stop <- function() {
  ## Confere se ha agente ativo
  session <- voila_state$session
  if (is.null(session) || !session@agent$is_alive()) {
    return(invisible(FALSE))
  }

  ## Pede o fim e espera o agente enviar o ultimo registro
  session@agent$signal(tools::SIGTERM)
  session@agent$wait(timeout = 10000)

  ## Encerra a forca quando o agente nao saiu no prazo
  if (session@agent$is_alive()) {
    session@agent$kill()
  }

  # Retorna o agente encerrado
  return(invisible(TRUE))
}
####
## Fim
#
