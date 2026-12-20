#' @title Conferir se o valor é um texto único e preenchido
#' @description Predicado usado nas validações das classes do pacote.
#' @param value Valor a conferir.
#' @returns `TRUE` para um texto único, não vazio e não ausente; `FALSE` nos demais.
#' @importFrom rlang is_string
#' @noRd
tar_voila_is_text <- function(value) {
  ## Confere tipo, tamanho, ausencia e conteudo
  is_text <- is_string(value) && !is.na(value) && nzchar(value)

  # Retorna o resultado da conferencia
  return(is_text)
}
####
## Fim
#
