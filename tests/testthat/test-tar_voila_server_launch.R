test_that("o servidor sobe com o host e a porta do endereco", {
  local_voila()
  file_args <- withr::local_tempfile()
  local_binary(paste0("echo \"$@\" > ", file_args))
  tar_voila_server_launch(local_config(url = "http://localhost:9123"))
  Find(x = seq_len(50L), f = function(attempt) {
    Sys.sleep(0.1)
    file.exists(file_args) && length(readLines(file_args)) > 0L
  })

  path_data <- tools::R_user_dir("voilatargets", "data")
  file_config <- file.path(path_data, "voila.yaml")
  expect_equal(readLines(file_args), paste("serve -config", file_config))
  server_config <- jsonlite::fromJSON(file_config)
  expect_equal(server_config$host, "localhost")
  expect_equal(server_config$port, 9123L)
})

test_that("subir de novo mantem o log anterior do servidor", {
  local_voila()
  local_binary("echo subiu")
  config <- local_config()
  file_log <- file.path(tools::R_user_dir("voilatargets", "data"), "log", "voila.log")
  count_lines <- function() if (file.exists(file_log)) length(readLines(file_log)) else 0L
  lapply(1:2, function(launch) {
    tar_voila_server_launch(config)
    Find(x = seq_len(50L), f = function(attempt) {
      Sys.sleep(0.1)
      count_lines() >= launch
    })
  })
  expect_equal(readLines(file_log), c("subiu", "subiu"))
})
