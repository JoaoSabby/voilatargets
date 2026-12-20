#' @title Obter a chamada principal de um comando
#' @description Um comando entre chaves vale pela última expressão, que é o valor do target.
#' @param command Expressão do comando.
#' @returns A última expressão fora das chaves.
#' @importFrom rlang is_call
#' @noRd
tar_voila_command_call <- function(command) {
  ## Entra nas chaves ate a ultima expressao
  if (is_call(command, "{") && length(command) > 1L) {
    last_call <- tar_voila_command_call(command[[length(command)]])
    return(last_call)
  }

  # Retorna a expressao fora das chaves
  return(command)
}
####
## Fim
#
