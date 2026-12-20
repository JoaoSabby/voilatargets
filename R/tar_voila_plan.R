#' @title Classe S7 do plano
#' @description Plano enviado ao servidor, com as mesmas regras do contrato v1: passos sem
#'   repetição e dependências presentes no plano. O servidor é a autoridade; a conferência
#'   aqui existe para falhar antes do `tar_make()`.
#' @param PLAN_ID UUID versão 4 do plano.
#' @param PLAN_VERSION Versão do formato do plano.
#' @param RUN,PROCESS,PIPELINE,DETAIL Identificação da execução.
#' @param WORKERS Quantidade de workers do crew.
#' @param STEPS Lista de `tar_voila_step`.
#' @returns Objeto S7 `tar_voila_plan`.
#' @importFrom S7 new_class new_property class_character class_integer class_list
#' @importFrom S7 S7_inherits
#' @importFrom purrr every map map_chr
#' @noRd
tar_voila_plan <- new_class(
  name = "tar_voila_plan",
  package = "voilatargets",
  properties = list(
    PLAN_ID = class_character,
    PLAN_VERSION = new_property(class_integer, default = 1L),
    RUN = class_character,
    PROCESS = new_property(class_character, default = ""),
    PIPELINE = class_character,
    DETAIL = new_property(class_character, default = ""),
    WORKERS = new_property(class_integer, default = 1L),
    STEPS = class_list
  ),
  validator = function(self) {
    ## Os passos precisam existir e ter a classe certa antes das outras regras
    is_step_list <- length(self@STEPS) > 0L &&
      every(self@STEPS, function(step) S7_inherits(step, tar_voila_step))
    if (!is_step_list) {
      return("o plano deve ter ao menos um passo")
    }

    ## Separa os nomes e as dependencias dos passos
    step_names <- map_chr(self@STEPS, function(step) step@STEP)
    step_depends <- unlist(map(self@STEPS, function(step) step@DEPENDS))
    repeated_names <- toString(unique(step_names[duplicated(step_names)]))
    missing_names <- toString(setdiff(step_depends, step_names))

    ## Confere cada regra, na mesma ordem das mensagens
    uuid_pattern <- "^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$"
    is_broken <- c(
      !(tar_voila_is_text(self@PLAN_ID) && grepl(uuid_pattern, self@PLAN_ID)),
      !tar_voila_is_text(self@RUN),
      !tar_voila_is_text(self@PIPELINE),
      nzchar(repeated_names),
      nzchar(missing_names)
    )
    rule_messages <- c(
      "`PLAN_ID` deve ser um UUID vers\u00e3o 4",
      "`RUN` deve ser um texto preenchido",
      "`PIPELINE` deve ser um texto preenchido",
      paste("passos repetidos:", repeated_names),
      paste("depend\u00eancias fora do plano:", missing_names)
    )

    # Retorna as mensagens das regras desrespeitadas; vazio quando tudo esta certo
    broken_messages <- rule_messages[is_broken]
    return(broken_messages)
  }
)
####
## Fim
#
