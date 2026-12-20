# Roda o servidor do Voila como job do RStudio; a pasta de trabalho e a pasta de dados
processx::run(
  command = system.file("bin", "voila", package = "voilatargets"),
  args = c("serve", "-config", "voila.yaml"),
  stdout = "",
  stderr = ""
)
