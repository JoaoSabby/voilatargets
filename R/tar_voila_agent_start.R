#' @title Iniciar o agente do Voilà
#' @description Grava o plano em `<store>/voila/plan.json` e sobe `voila agent`, que lê as
#'   fontes do pipeline e envia os registros ao servidor.
#' @details Em um store novo, grava antes o `.gitignore` que o `targets` só cria quando a
#'   pasta ainda não existe. O agente continua depois do fim da sessão do R, para esvaziar
#'   a fila. A saída dele fica em `<store>/voila/agent.log`. Fonte com `NULL` na
#'   configuração não vira argumento. A ligação entre telemetria e passo é do agente, pela coluna `phase` que o
#'   `targets` grava em cada amostra do `autometric`. Chama `tar_voila_plan_json()` e
#'   `tar_voila_binary()`.
#' @param config Objeto `tar_voila_config`.
#' @param plan Objeto `tar_voila_plan`.
#' @param call Ambiente da função chamadora, para a mensagem de erro.
#' @returns Processo do agente (`processx::process`).
#' @importFrom processx process
#' @importFrom rlang caller_env
#' @noRd
tar_voila_agent_start <- function(config, plan, call = caller_env()) {
  ## Cria o store novo como o targets faria; depois ele nao grava mais o .gitignore
  path_store <- config@tar_voila_targets_store
  if (!dir.exists(path_store)) {
    dir.create(file.path(path_store, "user"), recursive = TRUE)
    writeLines(
      c("*", "!.gitignore", "!meta", "meta/*", "!meta/meta"),
      file.path(path_store, ".gitignore")
    )
  }

  ## Grava o plano
  path_voila <- file.path(path_store, "voila")
  dir.create(path_voila, showWarnings = FALSE, recursive = TRUE)
  file_plan <- file.path(path_voila, "plan.json")
  writeLines(tar_voila_plan_json(plan), file_plan, useBytes = TRUE)

  ## Monta os argumentos; o c() descarta as fontes desligadas
  agent_options <- c(
    "-plan" = file_plan,
    "-store" = path_store,
    "-log-file" = config@tar_voila_logger_file,
    "-telemetry-dir" = config@tar_voila_autometric_dir,
    "-crew-log-dir" = config@tar_voila_targets_crew_log_dir,
    "-url" = config@url,
    "-token-file" = config@token_file
  )
  agent_args <- c("agent", as.vector(rbind(names(agent_options), agent_options)))

  ## Sobe o agente
  agent <- process$new(
    command = tar_voila_binary(call),
    args = agent_args,
    stdout = file.path(path_voila, "agent.log"),
    stderr = "2>&1",
    cleanup = FALSE
  )

  # Retorna o processo do agente
  return(agent)
}
####
## Fim
#
