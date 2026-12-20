test_that("fora do RStudio o endereco e o configurado, com a barra final", {
  local_voila()
  expect_equal(tar_voila_page_url(local_config()), "http://127.0.0.1:8765/")
})

test_that("no console do RStudio o endereco passa pelo translateLocalUrl", {
  skip_if_not_installed("rstudioapi")
  local_voila()
  local_mocked_bindings(tar_voila_is_rstudio = function() TRUE)
  local_mocked_bindings(
    translateLocalUrl = function(url, absolute) paste(url, absolute),
    .package = "rstudioapi"
  )
  expect_equal(tar_voila_page_url(local_config()), "http://127.0.0.1:8765/ TRUE")
  expect_equal(tar_voila_page_url(local_config(url = "http://servidor:1")), "http://servidor:1/")

  # Falha do RStudio vira mensagem e nao interrompe
  config <- local_config(url = "http://127.0.0.1:8765")
  local_mocked_bindings(
    translateLocalUrl = function(url, absolute) stop("sem resposta"),
    .package = "rstudioapi"
  )
  expect_message(page_url <- tar_voila_page_url(config), "sem resposta")
  expect_equal(page_url, "http://127.0.0.1:8765/")
})

test_that("no terminal do RStudio Server o endereco usa o rserver-url", {
  local_voila()
  path_bin <- withr::local_tempdir()
  withr::local_envvar(
    RS_SERVER_URL = "http://ludu:8787/",
    RS_SESSION_URL = "",
    RS_PORT_TOKEN = "91c63048efb0",
    RS_RPOSTBACK_PATH = file.path(path_bin, "rpostback")
  )
  file_tool <- file.path(path_bin, "rserver-url")
  writeLines(c("#!/bin/sh", "printf \"porta$1\""), file_tool)
  Sys.chmod(file_tool, "755")
  expect_equal(tar_voila_page_url(local_config()), "http://ludu:8787/p/porta8765/")
  withr::local_envvar(RS_SESSION_URL = "/s/abc/")
  expect_equal(tar_voila_page_url(local_config()), "http://ludu:8787/s/abc/p/porta8765/")

  # Programa com falha: volta ao endereco configurado
  writeLines(c("#!/bin/sh", "exit 1"), file_tool)
  config <- local_config()
  expect_message(page_url <- tar_voila_page_url(config), "proxy do RStudio")
  expect_equal(page_url, "http://127.0.0.1:8765/")
})
