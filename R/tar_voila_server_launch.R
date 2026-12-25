#' @title Iniciar o servidor local do Voilà
#' @description Grava o `voila.yaml` e sobe `voila serve` na porta do endereço, como
#'   processo à parte ou como job do RStudio.
#' @details O histórico e o log ficam em `tools::R_user_dir("voilatargets", "data")`. O
#'   arquivo é gravado em JSON, que também é YAML válido, para os caminhos saírem com as
#'   aspas certas. Chama `tar_voila_binary()`.
#' @param config Objeto `tar_voila_config`.
#' @returns `invisible(TRUE)`.
#' @importFrom curl curl_parse_url
#' @importFrom jsonlite write_json
#' @importFrom processx process
#' @importFrom rlang %||%
#' @noRd
tar_voila_server_launch <- function(config) {
  ## Prepara a pasta de dados
  path_data <- tools::R_user_dir("voilatargets", "data")
  path_log <- file.path(path_data, "log")
  dir.create(path_log, showWarnings = FALSE, recursive = TRUE)

  ## Grava a configuracao do servidor
  url_parts <- curl_parse_url(config@url)
  server_config <- list(
    voila_historical_dir = file.path(path_data, "historical"),
    voila_log_file = path_log,
    host = url_parts$host,
    port = as.integer(url_parts$port %||% 80L)
  )
  file_config <- file.path(path_data, "voila.yaml")
  write_json(server_config, file_config, auto_unbox = TRUE, pretty = TRUE)

  ## Job do RStudio, visivel na aba Background Jobs
  if (config@server == "rstudio") {
    rstudioapi::jobRunScript(
      path = system.file("rstudio", "voila_serve.R", package = "voilatargets"),
      name = "Voil\u00e0",
      workingDir = path_data
    )
    return(invisible(TRUE))
  }

  ## Processo a parte, que continua depois do fim da sessao do R; o log anterior e mantido
  process$new(
    command = tar_voila_binary(),
    args = c("serve", "-config", file_config),
    stdout = paste0(">>", file.path(path_log, "voila.log")),
    stderr = "2>&1",
    cleanup = FALSE
  )

  # Retorna o fim da inicializacao
  return(invisible(TRUE))
}
####
## Fim
#
