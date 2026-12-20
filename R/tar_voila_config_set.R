#' @title Configurar o acompanhamento do pipeline no Voilà
#'
#' @usage
#' tar_voila_config_set(
#'   tar_voila_targets_store,
#'   tar_voila_targets_crew_log_dir,
#'   tar_voila_logger_file,
#'   tar_voila_autometric_dir,
#'   run,
#'   pipeline,
#'   detail,
#'   phases,
#'   url,
#'   server,
#'   token_file
#' )
#'
#' @description
#' Valida os parâmetros e os caminhos do pipeline e os guarda na sessão do R, para
#' [tar_voila_start()] usar. Nada é gravado em disco.
#'
#' @details
#' Uma chamada nova troca só os argumentos informados e mantém os outros. Em uma
#' execução com várias unidades, basta trocar `pipeline` e `detail` entre uma
#' unidade e outra. `NULL` é um valor: ele desliga a fonte.
#'
#' Um caminho que ainda não existe é aceito quando a pasta acima dele existe,
#' porque o store, o log e a telemetria são criados pelo próprio pipeline. Os
#' caminhos são convertidos para absolutos.
#'
#' O histórico guarda um arquivo por unidade, em `<run>/<pipeline>_<detail>.json`.
#' Repetir os três valores substitui o registro anterior.
#'
#' Fluxo: reúne os valores informados, completa com os que já estavam em uso (ou
#' com os padrões, na primeira chamada), converte os caminhos, confere o modo do
#' servidor e valida tudo na classe S7 `tar_voila_config`.
#'
#' @section Flow Chart:
#' `r sub("width=[^ ]+ ", "", flow_embed(flow_view(tar_voila_config_set, prefix = "##", code = FALSE), "tar_voila_config_set", alt = "Fluxograma de tar_voila_config_set"))`
#'
#' @section Servidor local:
#' Com `url` em `127.0.0.1` ou `localhost` e nenhum servidor no ar,
#' [tar_voila_start()] sobe o Voilà da forma escolhida em `server`:
#'
#' * `"process"`: processo à parte, que continua depois do fim da sessão do R.
#' * `"rstudio"`: job na aba Background Jobs do RStudio, com a página no Viewer.
#'   Fora do RStudio, a configuração é recusada.
#'
#' Servidor em outra máquina nunca é iniciado pelo pacote.
#'
#' @param tar_voila_targets_store Pasta do store do `targets`, em geral
#'   `targets::tar_config_get("store")`. Obrigatório na primeira chamada.
#' @param tar_voila_targets_crew_log_dir Pasta informada em
#'   `crew::crew_options_local(log_directory)`. `NULL` (padrão) desliga a fonte.
#' @param tar_voila_logger_file Arquivo de log do pipeline, em JSON Lines. `NULL`
#'   (padrão) desliga a fonte.
#' @param tar_voila_autometric_dir Pasta informada em
#'   `crew::crew_options_metrics(path)`, com os arquivos do `autometric`. `NULL`
#'   (padrão) desliga a fonte.
#' @param run ID de agrupamento: todas as unidades com o mesmo `run` pertencem à
#'   mesma execução. No Voilà, cada `run` é uma pasta do histórico e aparece na lista
#'   de pipelines já processados. Use um valor novo a cada execução, em geral a data e
#'   a hora do início, e repita-o nas unidades dela. Obrigatório na primeira chamada.
#' @param pipeline Nome do pipeline ou da unidade, com até 30 caracteres. É o título
#'   no topo da página do Voilà, aparece na lista de processados e começa o nome do
#'   arquivo do histórico. Obrigatório na primeira chamada.
#' @param detail Texto livre, com até 30 caracteres, que diferencia unidades com o
#'   mesmo `pipeline`, como a loja ou a tabela. Aparece ao lado do título e na lista
#'   de processados e completa o nome do arquivo do histórico. O padrão é vazio.
#' @param phases Lista nomeada: cada item é uma fase, com os nomes dos targets
#'   dela. O padrão é `list()`, sem fases.
#' @param url Endereço do servidor, com `http://` ou `https://`. O padrão vem da
#'   variável de ambiente `VOILA_URL` e, sem ela, é `http://127.0.0.1:8080`.
#' @param server Modo do servidor local: `"process"` (padrão) ou `"rstudio"`.
#' @param token_file Arquivo com o segredo da API, exigido por servidor em outra
#'   máquina. O padrão vem da variável de ambiente `VOILA_TOKEN_FILE`.
#'
#' @returns A configuração em uso, objeto S7 `tar_voila_config`, de forma
#'   invisível. Interrompe quando algum valor é inválido.
#'
#' @seealso [tar_voila_config_get()], [tar_voila_start()]
#'
#' @references
#' Landau, W. M. (2021). The targets R package: a dynamic Make-like
#' function-oriented pipeline toolkit for reproducibility and high-performance
#' computing. *Journal of Open Source Software*, 6(57), 2959.
#' \doi{10.21105/joss.02959}
#'
#' Documentação do Voilà. <https://github.com/JoaoSabby/voila>
#'
#' @examples
#' # Primeira unidade da execução
#' tar_voila_config_set(
#'   tar_voila_targets_store = file.path(tempdir(), "_targets"),
#'   run = "20261220T080000",
#'   pipeline = "vendas",
#'   detail = "loja 12",
#'   phases = list(Carga = c("raw_sales", "loaded_sales"))
#' )
#'
#' # Unidade seguinte: só muda o que é diferente
#' tar_voila_config_set(pipeline = "clientes")
#' tar_voila_config_get()
#'
#' @importFrom cli cli_abort
#' @importFrom rlang current_env exec try_fetch
#' @importFrom S7 props
#' @export
tar_voila_config_set <- function(
  tar_voila_targets_store,
  tar_voila_targets_crew_log_dir,
  tar_voila_logger_file,
  tar_voila_autometric_dir,
  run,
  pipeline,
  detail,
  phases,
  url,
  server,
  token_file
) {
  ## Reune os valores informados; argumento omitido fica de fora e NULL e mantido
  informed_names <- as.character(names(match.call())[-1L])
  informed_values <- mget(informed_names)
  call_env <- current_env()

  ## Parte da configuracao em uso ou, na primeira chamada, dos padroes
  current_config <- tar_voila_config_get()
  if (is.null(current_config)) {
    config_values <- tar_voila_config_default()
  } else {
    config_values <- props(current_config)
  }
  config_values[informed_names] <- informed_values

  ## Ajusta os caminhos e o endereco
  # Caminhos absolutos, porque o agente roda em outro processo
  path_names <- c(
    "tar_voila_targets_store",
    "tar_voila_logger_file",
    "tar_voila_autometric_dir",
    "tar_voila_targets_crew_log_dir",
    "token_file"
  )
  config_values[path_names] <- lapply(config_values[path_names], tar_voila_path_absolute)

  # Endereco sem a barra final, para juntar com as rotas
  if (tar_voila_is_text(config_values$url)) {
    config_values$url <- trimws(config_values$url, which = "right", whitespace = "/")
  }

  ## Confere se o modo rstudio pode ser usado nesta sessao
  if (identical(config_values$server, "rstudio") && !tar_voila_is_rstudio()) {
    cli_abort(
      "{.code server = \"rstudio\"} exige o RStudio e o pacote {.pkg rstudioapi}."
    )
  }

  ## Valida e guarda na sessao
  config <- try_fetch(
    exec(tar_voila_config, !!!config_values),
    error = function(cnd) {
      cli_abort(
        "A configura\u00e7\u00e3o do Voil\u00e0 \u00e9 inv\u00e1lida.",
        parent = cnd,
        call = call_env
      )
    }
  )
  voila_state$config <- config

  # Retorna a configuracao em uso, sem mostrar
  return(invisible(config))
}
####
## Fim
#
