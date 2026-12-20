#' @title Iniciar o acompanhamento do pipeline
#'
#' @usage
#' tar_voila_start()
#'
#' @description
#' Monta o plano a partir dos targets declarados, garante o servidor do Voilà e
#' sobe o agente que acompanha o próximo `targets::tar_make()`.
#'
#' @details
#' Deve ser chamada antes de cada `targets::tar_make()`. O pipeline não muda: o
#' agente é outro processo, que lê o store, o log e a telemetria e termina sozinho.
#'
#' Fluxo:
#'
#' 1. Confere se há configuração.
#' 2. Lê os targets com `targets::tar_manifest()` e `targets::tar_network()`, em um
#'    processo separado, e monta o plano com um `PLAN_ID` novo.
#' 3. Confere o servidor em `GET /v1/health` e sobe o servidor local se preciso.
#' 4. Encerra o agente anterior, se ele ainda acompanhar o mesmo store.
#' 5. Sobe o agente e guarda a sessão para [tar_voila_status()] e
#'    [tar_voila_stop()].
#'
#' A CPU e a memória de cada passo vêm da coluna `phase` que o `targets` grava em
#' cada amostra do `autometric`, então o `_targets.R` não precisa de nenhuma linha
#' a mais.
#'
#' @section Flow Chart:
#' `r sub("width=[^ ]+ ", "", flow_embed(flow_view(tar_voila_start, prefix = "##", code = FALSE), "tar_voila_start", alt = "Fluxograma de tar_voila_start"))`
#'
#' @section Endereço da página:
#' Com o servidor no ar, a função mostra o endereço da página e o devolve:
#'
#' * Console do RStudio: o endereço passa por `rstudioapi::translateLocalUrl()` e a
#'   página abre no Viewer.
#' * Terminal do RStudio Server: o mesmo endereço, obtido do programa `rserver-url`
#'   que vem com o RStudio. Ele é mostrado, sem abrir nada. O código de acesso muda
#'   quando a página do RStudio é recarregada; se o endereço não abrir, use um
#'   terminal novo.
#' * Outros casos: o endereço configurado em `url`. O navegador só abre em sessão
#'   interativa com tela gráfica.
#'
#' Cada endereço é aberto uma vez por sessão do R.
#'
#' @section Falhas:
#' A função interrompe só quando não há configuração ou o plano é inválido, antes
#' de o pipeline começar. Falha do servidor ou do agente vira mensagem no console
#' e o pipeline segue:
#'
#' * Servidor sem resposta: o agente sobe e envia quando o servidor voltar.
#' * Servidor sem o protocolo `v1` ou que recusa a credencial: o agente não sobe.
#' * Agente que termina logo ao subir: o motivo está em `<store>/voila/agent.log`.
#'
#' @returns De forma invisível, o endereço da página do Voilà, já traduzido, ou
#'   `NULL` quando o pipeline vai rodar sem monitor.
#'
#' @seealso [tar_voila_config_set()], [tar_voila_status()], [tar_voila_stop()]
#'
#' @references
#' Landau, W. M. Documentação do pacote targets. <https://docs.ropensci.org/targets/>
#'
#' Leach, P., Mealling, M. e Salz, R. (2005). A Universally Unique IDentifier
#' (UUID) URN Namespace. RFC 4122. \doi{10.17487/RFC4122}
#'
#' @examples
#' \dontrun{
#' tar_voila_config_set(
#'   tar_voila_targets_store = targets::tar_config_get("store"),
#'   tar_voila_run_id = "20261220T080000",
#'   tar_voila_pipeline_name = "vendas"
#' )
#' tar_voila_start()
#' targets::tar_make()
#' }
#'
#' @importFrom cli cli_abort cli_alert_danger
#' @export
tar_voila_start <- function() {
  ## Confere se ha configuracao
  config <- tar_voila_config_get()
  if (is.null(config)) {
    cli_abort("Chame {.fn tar_voila_config_set} antes de {.fn tar_voila_start}.")
  }

  ## Monta o plano
  plan <- tar_voila_plan_build(config)

  ## Garante o servidor
  page_url <- tar_voila_page_url(config)
  if (!tar_voila_server_up(config, page_url)) {
    return(invisible(NULL))
  }

  ## Encerra o agente anterior quando ele acompanha o mesmo store
  session <- voila_state$session
  if (
    !is.null(session) &&
      identical(session@config@tar_voila_targets_store, config@tar_voila_targets_store)
  ) {
    tar_voila_stop()
  }

  ## Sobe o agente e confere se ele continua em execucao depois de meio segundo
  agent <- tar_voila_agent_start(config, plan)
  agent$wait(timeout = 500)
  if (!agent$is_alive()) {
    file_log <- file.path(config@tar_voila_targets_store, "voila", "agent.log")
    cli_alert_danger(
      "O agente do Voil\u00e0 n\u00e3o ficou em execu\u00e7\u00e3o. Motivo em {.file {file_log}}."
    )
    cli_alert_danger("O pipeline segue sem monitor.")
    return(invisible(NULL))
  }

  ## Guarda a sessao para as outras funcoes
  voila_state$session <- tar_voila_session(config = config, plan = plan, agent = agent)

  # Retorna o endereco da pagina
  return(invisible(page_url))
}
####
## Fim
#
