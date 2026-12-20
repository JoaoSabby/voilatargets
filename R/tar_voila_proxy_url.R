#' @title Endereço do Voilà pelo terminal do RStudio Server
#' @description No terminal o `rstudioapi` não funciona. O RStudio Server traz o programa
#'   `rserver-url`, que converte a porta usando a variável `RS_PORT_TOKEN`.
#' @details O `rserver-url -l` já devolveria o endereço inteiro, mas a versão 2024.12 omite a
#'   barra depois de `RS_SERVER_URL`. Por isso só a porta vem dele e o endereço é montado
#'   aqui. Interrompe quando o programa não existe ou falha.
#' @param config Objeto `tar_voila_config`.
#' @returns Texto com o endereço, terminado em `/`.
#' @importFrom cli cli_abort
#' @importFrom curl curl_parse_url
#' @importFrom processx run
#' @importFrom rlang %||%
#' @noRd
tar_voila_proxy_url <- function(config) {
  ## Localiza o rserver-url, ao lado do rpostback ou na pasta padrao
  path_bin <- c(dirname(Sys.getenv("RS_RPOSTBACK_PATH")), "/usr/lib/rstudio-server/bin")
  file_tool <- Find(file.exists, file.path(path_bin, "rserver-url"))
  if (is.null(file_tool)) {
    cli_abort("O programa {.file rserver-url} n\u00e3o foi encontrado.")
  }

  ## Converte a porta
  server_port <- curl_parse_url(config@url)$port %||% "80"
  proxy_port <- trimws(run(file_tool, server_port, timeout = 5)$stdout)

  ## Junta o endereco do RStudio, a sessao e a porta, sem barras repetidas
  url_parts <- c(Sys.getenv(c("RS_SERVER_URL", "RS_SESSION_URL")), "p", proxy_port)
  url_parts <- trimws(url_parts, whitespace = "/")
  proxy_url <- paste0(paste(url_parts[nzchar(url_parts)], collapse = "/"), "/")

  # Retorna o endereco pelo proxy
  return(proxy_url)
}
####
## Fim
#
