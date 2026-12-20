#' @title Padrões da configuração
#' @description Valores usados na primeira chamada a `tar_voila_config_set()`.
#'   `tar_voila_targets_store`, `tar_voila_run_id` e `tar_voila_pipeline_name` não têm
#'   padrão e ficam vazios, para a classe pedir o valor.
#' @returns Lista com uma entrada por propriedade de `tar_voila_config`.
#' @noRd
tar_voila_config_default <- function() {
  ## O arquivo do segredo so existe quando a variavel de ambiente esta preenchida
  token_file <- NULL
  if (nzchar(Sys.getenv("VOILA_TOKEN_FILE"))) {
    token_file <- Sys.getenv("VOILA_TOKEN_FILE")
  }

  ## Monta os padroes
  config_values <- list(
    tar_voila_targets_store = character(),
    tar_voila_targets_crew_log_dir = NULL,
    tar_voila_logger_file = NULL,
    tar_voila_autometric_dir = NULL,
    tar_voila_run_id = character(),
    tar_voila_pipeline_name = character(),
    phases = list(),
    url = Sys.getenv("VOILA_URL", unset = "http://127.0.0.1:8765"),
    server = "process",
    token_file = token_file
  )

  # Retorna os padroes
  return(config_values)
}
####
## Fim
#
