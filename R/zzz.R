# Estado da sessao do R: a configuracao em uso (config) e a ultima sessao (session)
voila_state <- new.env(parent = emptyenv())

.onLoad <- function(libname, pkgname) {
  ## Registra os metodos S7 dos genericos de outros pacotes
  methods_register()
}
####
## Fim
#
