#' @title Conferir se o endereço do servidor é desta máquina
#' @description Só um servidor local pode ser iniciado pelo pacote.
#' @param url Endereço do servidor.
#' @returns `TRUE` para `127.0.0.1` ou `localhost`; `FALSE` nos demais.
#' @importFrom curl curl_parse_url
#' @noRd
tar_voila_is_local <- function(url) {
  ## Separa o host do endereco e compara com os nomes locais
  url_host <- curl_parse_url(url)$host
  is_local <- url_host %in% c("127.0.0.1", "localhost")

  # Retorna o resultado da conferencia
  return(is_local)
}
####
## Fim
#
