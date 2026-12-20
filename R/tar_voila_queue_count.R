#' @title Contar os registros ainda não confirmados
#' @description Compara a fila do agente (`<store>/voila/spool.jsonl`, um registro por
#'   linha) com o último `SEQ` confirmado (`<store>/voila/spool.ack`).
#' @param store Pasta do store do `targets`.
#' @returns Inteiro com a quantidade de registros por enviar; zero sem fila.
#' @noRd
tar_voila_queue_count <- function(store) {
  ## Sem fila nao ha o que enviar
  file_spool <- file.path(store, "voila", "spool.jsonl")
  if (!file.exists(file_spool)) {
    return(0L)
  }

  ## Le o ultimo registro confirmado; arquivo ausente ou incompleto conta como zero
  file_ack <- file.path(store, "voila", "spool.ack")
  last_ack <- 0L
  if (file.exists(file_ack)) {
    ack_text <- trimws(readLines(file_ack, n = 1L, warn = FALSE))
    if (isTRUE(grepl("^[0-9]{1,9}$", ack_text))) {
      last_ack <- as.integer(ack_text)
    }
  }

  ## Os registros comecam em 1 e crescem de 1 em 1
  spool_lines <- length(readLines(file_spool, warn = FALSE))
  queued <- max(0L, spool_lines - last_ack)

  # Retorna a quantidade por enviar
  return(queued)
}
####
## Fim
#
