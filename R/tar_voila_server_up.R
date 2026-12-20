#' @title Garantir o servidor do Voilà
#' @description Confere `GET /v1/health`. Sem resposta em endereço local, sobe o servidor e
#'   espera até 10 segundos. Servidor de outra máquina nunca é iniciado.
#' @details Servidor sem resposta não impede o acompanhamento: o agente guarda os registros
#'   na fila e envia quando ele voltar. Credencial recusada ou protocolo sem `v1` impedem.
#'   Chama `tar_voila_server_get()` e `tar_voila_server_launch()`.
#' @param config Objeto `tar_voila_config`.
#' @returns `TRUE` quando o agente pode ser iniciado; `FALSE` quando o servidor recusa.
#' @importFrom purrr detect
#' @importFrom cli cli_alert_success cli_alert_danger
#' @importFrom rlang %||%
#' @noRd
tar_voila_server_up <- function(config) {
  ## Confere se ja ha um servidor no endereco
  health <- tar_voila_server_get(config, "/v1/health")

  ## Sobe o servidor local; com https ele precisaria de certificado, entao nao e iniciado
  is_launchable <- tar_voila_is_local(config@url) && startsWith(config@url, "http://")
  if (is.na(health$status) && is_launchable) {
    tar_voila_server_launch(config)

    # Espera a primeira resposta, em ate 50 tentativas
    detect(seq_len(50L), function(attempt) {
      Sys.sleep(0.2)
      is_up <- !is.na(tar_voila_server_get(config, "/v1/health")$status)
      return(is_up)
    })
    health <- tar_voila_server_get(config, "/v1/health")

    # Pagina no Viewer quando o servidor e um job do RStudio
    if (!is.na(health$status) && config@server == "rstudio") {
      rstudioapi::viewer(config@url)
    }
  }

  ## Sem resposta: o agente segue e envia depois
  server_url <- config@url
  server_reason <- health$reason %||% "protocolo v1 ausente"
  if (is.na(health$status)) {
    cli_alert_danger("O servidor {.url {server_url}} n\u00e3o respondeu: {server_reason}")
    cli_alert_danger("O envio come\u00e7a quando o servidor voltar.")
    return(TRUE)
  }

  ## Resposta sem o protocolo v1: o pipeline segue sem monitor
  if (!"v1" %in% health$body$PROTOCOLS) {
    cli_alert_danger("O servidor {.url {server_url}} recusou o plano: {server_reason}")
    cli_alert_danger("O pipeline segue sem monitor.")
    return(FALSE)
  }

  ## Servidor pronto
  cli_alert_success("Voil\u00e0 em {.url {server_url}}")
  return(TRUE)
}
####
## Fim
#
