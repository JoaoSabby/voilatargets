#' @title Classe S7 da sessão em acompanhamento
#' @description Junta a configuração, o plano e o agente da última chamada a
#'   `tar_voila_start()`. Só existe com o agente em execução no momento da criação.
#' @param config Objeto `tar_voila_config`.
#' @param plan Objeto `tar_voila_plan`.
#' @param agent Processo do agente (`processx::process`).
#' @returns Objeto S7 `tar_voila_session`.
#' @importFrom S7 new_class new_S3_class
#' @noRd
tar_voila_session <- new_class(
  name = "tar_voila_session",
  package = "voilatargets",
  properties = list(
    config = tar_voila_config,
    plan = tar_voila_plan,
    agent = new_S3_class("process")
  ),
  validator = function(self) {
    ## O agente precisa estar em execucao
    if (!self@agent$is_alive()) {
      return("o agente n\u00e3o est\u00e1 em execu\u00e7\u00e3o")
    }

    # Retorna vazio quando a sessao e valida
    return(NULL)
  }
)
####
## Fim
#
