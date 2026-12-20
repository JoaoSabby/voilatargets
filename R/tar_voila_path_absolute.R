#' @title Converter um caminho para absoluto
#' @description O agente roda em outro processo, então os caminhos não podem depender da
#'   pasta de trabalho da sessão. Funciona também com caminho que ainda não existe.
#' @param path Caminho, ou `NULL` para fonte desligada.
#' @returns O caminho absoluto. Valor que não é texto volta sem mudança, para a classe
#'   `tar_voila_config` recusar com a mensagem dela.
#' @noRd
tar_voila_path_absolute <- function(path) {
  ## Valor sem caminho fica como esta
  if (!tar_voila_is_text(path)) {
    return(path)
  }

  ## Resolve a pasta acima, que existe mesmo quando o caminho ainda sera criado
  path_parent <- normalizePath(dirname(path), mustWork = FALSE)
  path_parent <- trimws(path_parent, which = "right", whitespace = "/")
  path_absolute <- file.path(path_parent, basename(path))

  # Retorna o caminho absoluto
  return(path_absolute)
}
####
## Fim
#
