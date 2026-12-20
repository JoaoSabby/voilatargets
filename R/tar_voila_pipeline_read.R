#' @title Ler o pipeline declarado no `_targets.R`
#' @description Roda dentro de um processo `callr`, para não carregar os pacotes do pipeline
#'   na sessão de quem chama.
#' @details O `callr` leva só a função, sem o namespace do pacote. Por isso as chamadas têm
#'   o prefixo `targets::` e nenhuma função interna é usada aqui.
#' @returns Lista com `manifest` (nome, comando e descrição), `edges` (dependências entre
#'   targets) e `workers` (soma dos workers do controlador `crew`, no mínimo 1).
#' @noRd
tar_voila_pipeline_read <- function() {
  ## Le os targets e as dependencias
  manifest <- targets::tar_manifest(
    fields = c("name", "command", "description"),
    callr_function = NULL
  )
  network <- targets::tar_network(
    targets_only = TRUE,
    outdated = FALSE,
    callr_function = NULL
  )

  ## Soma os workers; um grupo de controladores guarda os membros em controllers
  controller <- targets::tar_option_get("controller")
  controller_members <- c(controller$controllers, list(controller))
  worker_counts <- lapply(controller_members, function(member) member$launcher$workers)
  worker_total <- max(1L, as.integer(sum(unlist(worker_counts))))

  # Retorna as tres leituras
  pipeline <- list(manifest = manifest, edges = network$edges, workers = worker_total)
  return(pipeline)
}
####
## Fim
#
