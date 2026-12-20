#' @title Classe S7 de um passo do plano
#' @description Um passo corresponde a um target. As propriedades têm os nomes do contrato
#'   JSON do Voilà, em maiúsculas, e a conversão para JSON não precisa de tabela de nomes.
#' @param STEP Nome do target.
#' @param OPERATION Função chamada no comando do target.
#' @param PHASE Fase, ou texto vazio.
#' @param STAGE Etapa, ou texto vazio.
#' @param DEPENDS Nomes dos targets de que o passo depende.
#' @returns Objeto S7 `tar_voila_step`.
#' @importFrom S7 new_class new_property class_character
#' @noRd
tar_voila_step <- new_class(
  name = "tar_voila_step",
  package = "voilatargets",
  properties = list(
    STEP = class_character,
    OPERATION = new_property(class_character, default = ""),
    PHASE = new_property(class_character, default = ""),
    STAGE = new_property(class_character, default = ""),
    DEPENDS = class_character
  ),
  validator = function(self) {
    ## O nome identifica o passo no plano
    if (!tar_voila_is_text(self@STEP)) {
      return("`STEP` deve ser um texto preenchido")
    }

    # Retorna vazio quando o passo e valido
    return(NULL)
  }
)
####
## Fim
#
