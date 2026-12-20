test_that("a primeira chamada usa os padroes", {
  local_voila()
  config <- local_config()
  expect_equal(config@url, "http://127.0.0.1:8080")
  expect_equal(config@server, "process")
  expect_null(config@tar_voila_logger_file)
})

test_that("os padroes vem das variaveis de ambiente", {
  local_voila()
  file_token <- withr::local_tempfile(lines = "abc")
  withr::local_envvar(VOILA_URL = "https://servidor:9000/", VOILA_TOKEN_FILE = file_token)
  config <- local_config()
  expect_equal(config@url, "https://servidor:9000")
  expect_equal(basename(config@token_file), basename(file_token))
})

test_that("uma chamada nova troca so o que foi informado", {
  local_voila()
  path_log <- withr::local_tempfile()
  local_config(tar_voila_logger_file = path_log, phases = list(Carga = "a", Fim = "b"))
  config <- tar_voila_config_set(tar_voila_pipeline_name = "clientes", phases = list(Carga = "c"))
  expect_equal(config@tar_voila_pipeline_name, "clientes")
  expect_equal(config@tar_voila_run_id, "r1")
  expect_equal(basename(config@tar_voila_logger_file), basename(path_log))
  expect_equal(config@phases, list(Carga = "c"))

  config <- tar_voila_config_set(tar_voila_logger_file = NULL)
  expect_null(config@tar_voila_logger_file)
})

test_that("os caminhos ficam absolutos, inclusive o store que ainda nao existe", {
  local_voila()
  path_project <- normalizePath(withr::local_tempdir())
  withr::local_dir(path_project)
  config <- tar_voila_config_set(
    tar_voila_targets_store = "_targets",
    tar_voila_run_id = "r1",
    tar_voila_pipeline_name = "vendas"
  )
  expect_equal(config@tar_voila_targets_store, file.path(path_project, "_targets"))
})

test_that("valores invalidos interrompem e mantem a configuracao anterior", {
  local_voila()
  expect_snapshot(error = TRUE, tar_voila_config_set())
  local_config()
  expect_snapshot(error = TRUE, {
    tar_voila_config_set(tar_voila_targets_store = "/nao/existe/_targets")
    tar_voila_config_set(tar_voila_logger_file = "/nao/existe/vendas.log", url = "servidor:80")
    tar_voila_config_set(phases = list("a"), server = "docker")
    tar_voila_config_set(token_file = "/nao/existe")
    tar_voila_config_set(tar_voila_run_id = 1)
  })
  expect_equal(tar_voila_config_get()@url, "http://127.0.0.1:8080")
})

test_that("server = rstudio para fora do RStudio", {
  local_voila()
  local_mocked_bindings(tar_voila_is_rstudio = function() FALSE)
  expect_snapshot(error = TRUE, local_config(server = "rstudio"))
  local_mocked_bindings(tar_voila_is_rstudio = function() TRUE)
  expect_equal(local_config(server = "rstudio")@server, "rstudio")
})

test_that("o nome do pipeline aceita ate 30 caracteres, com ou sem acento", {
  local_voila()
  text_limit <- strrep("\u00e3", 30L)
  local_config()
  config <- tar_voila_config_set(tar_voila_pipeline_name = text_limit)
  expect_equal(config@tar_voila_pipeline_name, text_limit)
  expect_snapshot(
    error = TRUE,
    tar_voila_config_set(tar_voila_pipeline_name = strrep("a", 31L))
  )
})
