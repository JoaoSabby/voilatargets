#' @title Classe S7 da configuração em uso
#' @description Guarda os parâmetros e os caminhos informados em `tar_voila_config_set()`
#'   e recusa valores inválidos antes de o pipeline começar.
#' @details As propriedades são as mesmas dos argumentos de `tar_voila_config_set()`.
#'   `NULL` em `tar_voila_targets_crew_log_dir`, `tar_voila_logger_file` ou
#'   `tar_voila_autometric_dir` desliga a fonte.
#' @returns Objeto S7 `tar_voila_config`.
#' @importFrom S7 new_class new_union class_character class_list method<- props
#' @importFrom S7 methods_register
#' @importFrom rlang is_named is_string %||%
#' @importFrom cli cli_rule cli_dl
#' @noRd
tar_voila_config <- new_class(
  name = "tar_voila_config",
  package = "voilatargets",
  properties = list(
    tar_voila_targets_store = class_character,
    tar_voila_targets_crew_log_dir = new_union(NULL, class_character),
    tar_voila_logger_file = new_union(NULL, class_character),
    tar_voila_autometric_dir = new_union(NULL, class_character),
    run = class_character,
    pipeline = class_character,
    detail = class_character,
    phases = class_list,
    url = class_character,
    server = class_character,
    token_file = new_union(NULL, class_character)
  ),
  validator = function(self) {
    ## Confere os caminhos; o store e obrigatorio e as outras fontes aceitam NULL
    path_values <- list(
      tar_voila_targets_crew_log_dir = self@tar_voila_targets_crew_log_dir,
      tar_voila_logger_file = self@tar_voila_logger_file,
      tar_voila_autometric_dir = self@tar_voila_autometric_dir
    )
    path_values <- c(
      list(tar_voila_targets_store = self@tar_voila_targets_store),
      path_values[lengths(path_values) > 0L]
    )
    is_path_broken <- !vapply(path_values, tar_voila_is_path_ready, logical(1L))
    path_messages <- paste0(
      "`",
      names(path_values),
      "` deve ser um caminho, e a pasta acima dele deve existir"
    )

    ## Confere os outros parametros, na mesma ordem das mensagens
    # Nome e detalhe: ate 30 caracteres, que cabem no topo da pagina em uma tela de 1280
    is_pipeline_ready <- tar_voila_is_text(self@pipeline) && nchar(self@pipeline) <= 30L
    is_detail_ready <- is_string(self@detail) && nchar(self@detail) <= 30L

    # Fases: lista nomeada de textos, ou vazia
    is_phases_ready <- length(self@phases) == 0L ||
      (is_named(self@phases) && all(vapply(self@phases, is.character, logical(1L))))

    # Endereco http ou https
    is_url_ready <- tar_voila_is_text(self@url) && grepl("^https?://[^/]+", self@url)

    # Modo do servidor local
    is_server_ready <- tar_voila_is_text(self@server) &&
      self@server %in% c("process", "rstudio")

    # Segredo: arquivo existente, quando informado
    is_token_ready <- is.null(self@token_file) ||
      (tar_voila_is_text(self@token_file) && file.exists(self@token_file))

    # Resultado e mensagem de cada regra
    is_value_broken <- !c(
      tar_voila_is_text(self@run),
      is_pipeline_ready,
      is_detail_ready,
      is_phases_ready,
      is_url_ready,
      is_server_ready,
      is_token_ready
    )
    value_messages <- c(
      "`run` deve ser um texto preenchido",
      "`pipeline` deve ser um texto preenchido, com at\u00e9 30 caracteres",
      "`detail` deve ser um texto com at\u00e9 30 caracteres",
      "`phases` deve ser uma lista nomeada com os nomes dos targets de cada fase",
      "`url` deve come\u00e7ar com http:// ou https://",
      "`server` deve ser \"process\" ou \"rstudio\"",
      "`token_file` deve ser um arquivo existente"
    )

    # Retorna as mensagens das regras desrespeitadas; vazio quando tudo esta certo
    broken_messages <- c(path_messages[is_path_broken], value_messages[is_value_broken])
    return(broken_messages)
  }
)

# Mostra a configuracao em linhas curtas
method(print, tar_voila_config) <- function(x, ...) {
  ## Monta um texto por propriedade; fonte desligada aparece como "desligado"
  config_fields <- props(x)
  config_fields$phases <- toString(names(config_fields$phases))
  config_text <- vapply(config_fields, function(value) value %||% "desligado", character(1L))

  ## Escreve no console, com o valor protegido da interpolacao do cli
  cli_rule(left = "Configura\u00e7\u00e3o do Voil\u00e0")
  config_lines <- paste0("{config_text[[", seq_along(config_text), "]]}")
  names(config_lines) <- names(config_text)
  cli_dl(config_lines)

  # Retorna o proprio objeto, sem mostrar
  return(invisible(x))
}
####
## Fim
#
