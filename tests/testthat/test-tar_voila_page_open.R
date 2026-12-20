test_that("sessao interativa com tela abre o navegador uma vez por endereco", {
  local_voila()
  opened <- character()
  withr::local_options(
    rlang_interactive = TRUE,
    browser = function(url) opened <<- c(opened, url)
  )
  withr::local_envvar(DISPLAY = ":0")
  config <- local_config()
  expect_equal(tar_voila_page_open(config), TRUE)
  expect_equal(tar_voila_page_open(config), FALSE)
  expect_equal(opened, "http://127.0.0.1:8765")
})

test_that("sessao nao interativa ou sem tela nao abre nada", {
  local_voila()
  withr::local_options(rlang_interactive = FALSE, browser = function(url) stop("abriu"))
  withr::local_envvar(DISPLAY = ":0")
  expect_equal(tar_voila_page_open(local_config()), FALSE)
  withr::local_options(rlang_interactive = TRUE)
  withr::local_envvar(RS_SERVER_URL = "http://ludu:8787/")
  expect_equal(tar_voila_page_open(local_config()), FALSE)
  withr::local_envvar(DISPLAY = NA, RS_SERVER_URL = NA)
  expect_equal(tar_voila_page_open(local_config()), FALSE)
})

test_that("no RStudio a pagina abre no Viewer com o endereco local", {
  skip_if_not_installed("rstudioapi")
  local_voila()
  opened <- character()
  local_mocked_bindings(tar_voila_is_rstudio = function() TRUE)
  local_mocked_bindings(
    viewer = function(url, height) opened <<- c(opened, url),
    .package = "rstudioapi"
  )
  expect_equal(tar_voila_page_open(local_config()), TRUE)
  expect_equal(opened, "http://127.0.0.1:8765")
})
