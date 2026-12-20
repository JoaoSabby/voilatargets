#' @title Converter o plano para o JSON do contrato
#' @description As propriedades já têm os nomes do contrato, então a conversão é direta.
#' @param plan Objeto `tar_voila_plan`.
#' @returns Texto JSON em UTF-8. `DEPENDS` sai sempre como lista, mesmo vazia.
#' @importFrom jsonlite toJSON
#' @importFrom purrr map
#' @importFrom S7 props
#' @noRd
tar_voila_plan_json <- function(plan) {
  ## Converte as classes em listas
  plan_fields <- props(plan)
  plan_fields$STEPS <- map(plan@STEPS, function(step) {
    step_fields <- props(step)
    step_fields$DEPENDS <- as.list(step_fields$DEPENDS)
    return(step_fields)
  })

  ## Gera o JSON
  plan_json <- enc2utf8(as.character(toJSON(plan_fields, auto_unbox = TRUE, pretty = TRUE)))

  # Retorna o texto do plano
  return(plan_json)
}
####
## Fim
#
