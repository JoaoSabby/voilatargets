#' @title Consultar a configuração em uso
#'
#' @usage
#' tar_voila_config_get()
#'
#' @description
#' Devolve a configuração guardada por [tar_voila_config_set()], para conferência.
#'
#' @details
#' Só lê a sessão do R. Ao ser mostrada no console, a configuração aparece em
#' linhas curtas, e uma fonte com `NULL` aparece como "desligado".
#'
#' @section Flow Chart:
#' `r sub("width=[^ ]+ ", "", flow_embed(flow_view(tar_voila_config_get, prefix = "##", code = FALSE), "tar_voila_config_get", alt = "Fluxograma de tar_voila_config_get"))`
#'
#' @returns Objeto S7 `tar_voila_config`, ou `NULL` quando ainda não há
#'   configuração na sessão.
#'
#' @seealso [tar_voila_config_set()]
#'
#' @examples
#' tar_voila_config_get()
#'
#' @export
tar_voila_config_get <- function() {
  ## Le a configuracao da sessao
  config <- voila_state$config

  # Retorna a configuracao, ou NULL sem configuracao
  return(config)
}
####
## Fim
#
