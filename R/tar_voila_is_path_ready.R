#' @title Conferir se o caminho existe ou pode ser criado
#' @description Um caminho ausente é aceito quando a pasta acima dele existe, porque o
#'   `targets`, o logger e o crew criam o store, o log e a telemetria só durante a
#'   execução.
#' @param path Caminho a conferir.
#' @returns `TRUE` para caminho existente ou com a pasta acima existente.
#' @noRd
tar_voila_is_path_ready <- function(path) {
  ## Confere o caminho e a pasta acima dele
  is_ready <- tar_voila_is_text(path) && (file.exists(path) || dir.exists(dirname(path)))

  # Retorna o resultado da conferencia
  return(is_ready)
}
####
## Fim
#
