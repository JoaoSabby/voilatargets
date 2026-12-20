#' @title Endereço da página do Voilà para quem está na frente do navegador
#' @description No RStudio Server o navegador não alcança o `127.0.0.1` do servidor. O
#'   endereço precisa passar pelo proxy do RStudio.
#' @details Três casos: no console do RStudio, `rstudioapi::translateLocalUrl()`; no
#'   terminal do RStudio Server, `tar_voila_proxy_url()`; nos demais, ou com o servidor em
#'   outra máquina, o endereço configurado. Falha na tradução vira mensagem e devolve o
#'   endereço configurado.
#' @param config Objeto `tar_voila_config`.
#' @returns Texto com o endereço, terminado em `/`.
#' @importFrom cli cli_alert_danger
#' @importFrom rlang try_fetch
#' @noRd
tar_voila_page_url <- function(config) {
  ## Endereco direto; sem a barra final a pagina nao acha os arquivos dela no proxy
  direct_url <- paste0(config@url, "/")
  if (!tar_voila_is_local(config@url)) {
    return(direct_url)
  }

  ## Passa pelo proxy quando a sessao e do RStudio
  page_url <- try_fetch(
    if (tar_voila_is_rstudio()) {
      rstudioapi::translateLocalUrl(url = direct_url, absolute = TRUE)
    } else if (all(nzchar(Sys.getenv(c("RS_SERVER_URL", "RS_PORT_TOKEN"))))) {
      tar_voila_proxy_url(config)
    } else {
      direct_url
    },
    error = function(cnd) {
      url_reason <- conditionMessage(cnd)
      cli_alert_danger("O endere\u00e7o n\u00e3o passou pelo proxy do RStudio: {url_reason}")
      return(direct_url)
    }
  )

  # Retorna o endereco da pagina
  return(page_url)
}
####
## Fim
#
