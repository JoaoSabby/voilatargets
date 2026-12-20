test_that("o Voila instalado acompanha um pipeline do inicio ao fim", {
  skip_on_cran()
  skip_if(!nzchar(system.file("bin", "voila", package = "voilatargets")), "sem binario")
  local_voila()
  withr::local_dir(withr::local_tempdir())
  file_config <- file.path(tools::R_user_dir("voilatargets", "data"), "voila.yaml")
  withr::defer(processx::run("pkill", c("-f", file_config), error_on_status = FALSE))

  # Pipeline de dois passos em uma porta livre
  targets::tar_script(
    list(targets::tar_target(a, 1), targets::tar_target(b, sum(a, 1))),
    ask = FALSE
  )
  url <- paste0("http://127.0.0.1:", httpuv::randomPort())
  tar_voila_config_set(
    tar_voila_targets_store = "_targets",
    tar_voila_run_id = "r1",
    tar_voila_pipeline_name = "vendas",
    url = url
  )
  suppressMessages(page_url <- tar_voila_start())
  expect_equal(page_url, paste0(url, "/"))
  targets::tar_make(reporter = "silent")

  # O agente termina sozinho depois de enviar tudo
  voila_state$session@agent$wait(timeout = 30000)
  expect_equal(voila_state$session@agent$get_exit_status(), 0L)

  # A pagina se atualiza em ciclos: espera ate 10 segundos pelo estado final
  read_state <- function() {
    response <- curl::curl_fetch_memory(paste0(url, "/api/state"))
    jsonlite::fromJSON(rawToChar(response$content))$pipeline
  }
  Find(x = seq_len(50L), f = function(attempt) {
    Sys.sleep(0.2)
    identical(read_state()$status, "done")
  })
  pipeline <- read_state()
  expect_equal(pipeline$status, "done")
  expect_equal(pipeline$steps, list(a = "completed", b = "completed"))
})
