test_that("o binario instalado responde a versao declarada no DESCRIPTION", {
  skip_on_cran()
  skip_if(!nzchar(system.file("bin", "voila", package = "voilatargets")), "sem binario")
  version <- utils::packageDescription("voilatargets")[["Config/voila/version"]]
  output <- processx::run(tar_voila_binary(), "version")$stdout
  expect_match(output, version, fixed = TRUE)
})
