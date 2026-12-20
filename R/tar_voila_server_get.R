#' @title Consultar uma rota do servidor do Voilà
#' @description Faz um `GET` com limite de 5 segundos. Falha de rede não interrompe: volta
#'   como motivo, para quem chamou decidir.
#' @details Fluxo: prepara a requisição, consulta e interpreta o corpo. Chama
#'   `tar_voila_is_local()`.
#' @param config Objeto `tar_voila_config`, com o endereço e o arquivo do segredo.
#' @param path Rota, começando com `/`.
#' @returns Lista com `status` (código HTTP, ou `NA` sem resposta), `body` (JSON lido, ou
#'   lista vazia) e `reason` (motivo, ou `NULL` com resposta 200).
#' @importFrom curl new_handle handle_setopt handle_setheaders curl_fetch_memory
#' @importFrom jsonlite fromJSON validate
#' @importFrom rlang try_fetch %||%
#' @noRd
tar_voila_server_get <- function(config, path) {
  ## Prepara a requisicao
  request_handle <- new_handle(timeout = 5L)

  # Servidor local nunca passa pelo proxy da rede
  if (tar_voila_is_local(config@url)) {
    handle_setopt(request_handle, noproxy = "*")
  }

  # Segredo no cabecalho, quando configurado
  if (!is.null(config@token_file)) {
    token_value <- trimws(readLines(config@token_file, n = 1L, warn = FALSE))
    handle_setheaders(request_handle, Authorization = paste("Bearer", token_value))
  }

  ## Consulta o servidor; a falha de rede vira motivo
  response <- try_fetch(
    curl_fetch_memory(paste0(config@url, path), handle = request_handle),
    error = function(cnd) list(status_code = NA_integer_, reason = conditionMessage(cnd))
  )
  if (is.na(response$status_code)) {
    server_response <- list(status = NA_integer_, body = list(), reason = response$reason)
    return(server_response)
  }

  ## Interpreta o corpo; texto que nao e JSON conta como vazio
  response_text <- rawToChar(response$content)
  response_body <- list()
  if (validate(response_text)) {
    response_body <- as.list(fromJSON(response_text))
  }

  # Motivo quando a resposta nao e 200
  response_reason <- NULL
  if (response$status_code != 200L) {
    response_reason <- response_body$ERROR %||% paste("resposta HTTP", response$status_code)
  }

  # Retorna o codigo, o corpo e o motivo
  server_response <- list(
    status = response$status_code,
    body = response_body,
    reason = response_reason
  )
  return(server_response)
}
####
## Fim
#
