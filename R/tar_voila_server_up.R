#' @title Garantir o servidor do Voilà
#' @description Confere `GET /v1/health`. Sem resposta em endereço local, sobe o servidor e
#'   espera até 10 segundos. Servidor de outra máquina nunca é iniciado.
#' @details Servidor sem resposta não impede o acompanhamento: o agente guarda os registros
#'   na fila e envia quando ele voltar. Credencial recusada ou protocolo sem `v1` impedem.
#'   Com o servidor pronto, mostra e abre a página, e avisa quando o painel
#'   local é de outra versão do Voilà. Chama `tar_voila_server_get()`,
#'   `tar_voila_server_launch()` e `tar_voila_page_open()`.
#' @param config Objeto `tar_voila_config`.
#' @param page_url Endereço da página, de `tar_voila_page_url()`.
#' @returns `TRUE` quando o agente pode ser iniciado; `FALSE` quando o servidor recusa.
#' @importFrom cli cli_alert_success cli_alert_danger cli_alert_warning
#' @importFrom rlang %||%
#' @importFrom utils packageDescription
#' @noRd
tar_voila_server_up <- function(config, page_url) {
  ## Confere se ja ha um servidor no endereco
  health <- tar_voila_server_get(config, "/v1/health")

  ## Sobe o servidor local; com https ele precisaria de certificado, entao nao e iniciado
  is_launchable <- tar_voila_is_local(config@url) && startsWith(config@url, "http://")
  if (is.na(health$status) && is_launchable) {
    tar_voila_server_launch(config)

    # Espera a primeira resposta, em ate 50 tentativas
    Find(x = seq_len(50L), f = function(attempt) {
      Sys.sleep(0.2)
      is_up <- !is.na(tar_voila_server_get(config, "/v1/health")$status)
      return(is_up)
    })
    health <- tar_voila_server_get(config, "/v1/health")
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

  ## Servidor pronto: mostra o endereco
  cli_alert_success("Voil\u00e0 em {.url {page_url}}")

  # Painel local que ficou no ar depois de uma atualizacao do pacote
  server_version <- health$body$VERSION
  package_version <- packageDescription("voilatargets")[["Config/voila/version"]]
  is_outdated <- tar_voila_is_local(config@url) &&
    !is.null(server_version) &&
    !identical(server_version, package_version)
  if (is_outdated) {
    cli_alert_warning(
      "O painel no ar \u00e9 o Voil\u00e0 {server_version}, e o pacote traz o {package_version}."
    )
    cli_alert_warning(
      "Para trocar, encerre o processo {.code voila serve} e chame {.fn tar_voila_start} de novo."
    )
  }

  ## Abre a pagina
  tar_voila_page_open(config)
  return(TRUE)
}
####
## Fim
#
