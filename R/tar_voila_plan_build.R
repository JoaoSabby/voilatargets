#' @title Montar o plano do pipeline
#' @description Monta o plano a partir dos targets declarados, pela API do `targets`.
#' @details Origem de cada campo: `STEP` é o nome do target; `OPERATION` é a função chamada
#'   no comando; `PHASE` vem do argumento `phases` de `tar_voila_config_set()`; `STAGE` é a
#'   `description` do target; `DEPENDS` são as arestas entre os targets. Chama
#'   `tar_voila_pipeline_read()` e `tar_voila_operation_name()`.
#' @param config Objeto `tar_voila_config`.
#' @param call Ambiente da função chamadora, para a mensagem de erro.
#' @returns Objeto `tar_voila_plan`, com `PLAN_ID` novo a cada chamada.
#' @importFrom callr r
#' @importFrom cli cli_abort
#' @importFrom rlang caller_env try_fetch
#' @importFrom uuid UUIDgenerate
#' @noRd
tar_voila_plan_build <- function(config, call = caller_env()) {
  ## Le os targets em um processo separado
  pipeline <- try_fetch(
    r(tar_voila_pipeline_read),
    error = function(cnd) {
      cli_abort("N\u00e3o foi poss\u00edvel ler os targets do pipeline.", parent = cnd, call = call)
    }
  )
  step_names <- pipeline$manifest$name

  ## Monta os campos de cada passo
  # Operacao: funcao chamada no comando
  step_operations <- tar_voila_operation_name(lapply(pipeline$manifest$command, str2lang))

  # Fase: nome do item de phases que contem o target
  phase_names <- as.character(rep(names(config@phases), lengths(config@phases)))
  step_phases <- phase_names[match(step_names, unlist(config@phases))]
  step_phases[is.na(step_phases)] <- ""

  # Etapa: descricao do target; o targets omite a coluna quando nenhum target tem descricao
  step_stages <- rep("", length(step_names))
  if ("description" %in% names(pipeline$manifest)) {
    step_stages <- as.character(pipeline$manifest$description)
    step_stages[is.na(step_stages)] <- ""
  }

  # Dependencias: origem das arestas que chegam ao target
  step_depends <- lapply(step_names, function(step_name) {
    depend_names <- pipeline$edges$from[pipeline$edges$to == step_name]
    return(depend_names)
  })

  ## Cria o plano; a classe confere as regras do contrato
  step_fields <- list(
    STEP = step_names,
    OPERATION = step_operations,
    PHASE = step_phases,
    STAGE = step_stages,
    DEPENDS = step_depends
  )
  plan <- try_fetch(
    tar_voila_plan(
      PLAN_ID = UUIDgenerate(use.time = FALSE),
      RUN = config@run,
      PIPELINE = config@pipeline,
      DETAIL = config@detail,
      WORKERS = pipeline$workers,
      STEPS = .mapply(tar_voila_step, step_fields, NULL)
    ),
    error = function(cnd) {
      cli_abort("O plano do pipeline \u00e9 inv\u00e1lido.", parent = cnd, call = call)
    }
  )

  # Retorna o plano validado
  return(plan)
}
####
## Fim
#
