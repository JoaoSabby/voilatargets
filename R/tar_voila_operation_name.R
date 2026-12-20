#' @title Obter a operação de cada target
#' @description A operação é a função chamada no comando do target.
#' @details `tarchetypes::tar_hook_outer()` envolve o comando de todos os targets com a
#'   mesma função. Quando todos têm a mesma função por fora e outra chamada dentro dela, a
#'   de fora é tratada como gancho e a operação passa a ser a de dentro. Chama
#'   `tar_voila_command_call()`.
#' @param commands Lista com a expressão do comando de cada target.
#' @returns Vetor de texto com uma operação por target; vazio quando o comando não chama
#'   função.
#' @noRd
tar_voila_operation_name <- function(commands) {
  ## Nome da funcao chamada em cada comando; comando sem chamada fica vazio
  command_calls <- lapply(unname(commands), tar_voila_command_call)
  operation_names <- vapply(
    command_calls,
    function(command_call) {
      if (!is.call(command_call)) {
        return("")
      }
      function_name <- deparse1(command_call[[1L]])
      return(function_name)
    },
    character(1L)
  )

  ## Primeira chamada dentro dos argumentos de cada comando
  inner_calls <- lapply(command_calls, function(command_call) {
    inner_call <- Find(is.call, as.list(command_call)[-1L])
    return(inner_call)
  })

  ## A mesma funcao em volta de todos os targets e um gancho
  is_single_name <- length(unique(operation_names)) == 1L
  is_hook <- length(commands) > 1L &&
    is_single_name &&
    all(vapply(inner_calls, is.call, logical(1L)))
  if (is_hook) {
    operation_names <- tar_voila_operation_name(inner_calls)
  }

  # Retorna as operacoes na ordem recebida
  return(operation_names)
}
####
## Fim
#
