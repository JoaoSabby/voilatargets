#' @title Abrir a página do Voilà
#' @description No RStudio, abre no Viewer. Fora dele, abre o navegador só em sessão
#'   interativa com tela gráfica; em Rscript, agendador, terminal remoto e
#'   terminal do RStudio Server nada é aberto.
#' @details Cada endereço é aberto uma vez por sessão do R, para uma execução com várias
#'   unidades não abrir uma página por unidade. O Viewer recebe o endereço local e faz a
#'   tradução sozinho. Falha ao abrir não interrompe.
#' @param config Objeto `tar_voila_config`.
#' @returns `invisible(TRUE)`, ou `FALSE` quando não havia o que abrir.
#' @importFrom rlang is_interactive try_fetch
#' @importFrom utils browseURL
#' @noRd
tar_voila_page_open <- function(config) {
  ## Escolhe como abrir
  is_rstudio <- tar_voila_is_rstudio()
  has_screen <- nzchar(Sys.getenv("DISPLAY")) && !nzchar(Sys.getenv("RS_SERVER_URL"))
  has_browser <- is_interactive() && has_screen
  if (identical(voila_state$page_opened, config@url) || !(is_rstudio || has_browser)) {
    return(invisible(FALSE))
  }

  ## Abre e guarda o endereco, para nao abrir de novo
  voila_state$page_opened <- config@url
  try_fetch(
    if (is_rstudio) rstudioapi::viewer(config@url) else browseURL(config@url),
    error = function(cnd) NULL
  )

  # Retorna o fim da abertura
  return(invisible(TRUE))
}
####
## Fim
#
