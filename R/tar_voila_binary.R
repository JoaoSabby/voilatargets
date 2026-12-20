#' @title Localizar o binário do Voilà
#' @description O binário é compilado na instalação e fica na pasta do pacote.
#' @param call Ambiente da função chamadora, para a mensagem de erro.
#' @returns Caminho do binário. Interrompe quando ele não existe.
#' @importFrom cli cli_abort
#' @importFrom rlang caller_env
#' @noRd
tar_voila_binary <- function(call = caller_env()) {
  ## Procura o binario na pasta do pacote
  path_binary <- system.file("bin", "voila", package = "voilatargets")
  if (!nzchar(path_binary)) {
    cli_abort(
      "O bin\u00e1rio do Voil\u00e0 n\u00e3o est\u00e1 na pasta do pacote. Reinstale o {.pkg voilatargets}.",
      call = call
    )
  }

  # Retorna o caminho do binario
  return(path_binary)
}
####
## Fim
#
