#' @title Conferir se a sessão roda dentro do RStudio
#' @description O modo `server = "rstudio"` depende do pacote `rstudioapi` e do RStudio.
#' @returns `TRUE` com o `rstudioapi` instalado e o RStudio em uso; `FALSE` nos demais.
#' @importFrom rlang is_installed
#' @noRd
tar_voila_is_rstudio <- function() {
  ## Confere o pacote antes de perguntar pelo RStudio
  is_rstudio <- is_installed("rstudioapi") && rstudioapi::isAvailable()

  # Retorna o resultado da conferencia
  return(is_rstudio)
}
####
## Fim
#
