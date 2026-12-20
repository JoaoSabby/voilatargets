# Copia o binario do Voila para a pasta bin/ do pacote instalado
path_bin <- file.path(R_PACKAGE_DIR, "bin")
dir.create(path_bin, showWarnings = FALSE, recursive = TRUE)
is_copied <- file.copy("voila", path_bin, overwrite = TRUE, copy.mode = TRUE)
if (!is_copied) {
  stop("O binario do Voila nao foi copiado para ", path_bin, ".")
}
