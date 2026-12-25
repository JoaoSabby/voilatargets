test_that("sem configuracao interrompe", {
  local_voila()
  expect_snapshot(error = TRUE, tar_voila_start())
})

test_that("o agente recebe so as fontes ligadas e fica na sessao", {
  local_voila()
  local_mocked_bindings(
    tar_voila_plan_build = function(config, ...) example_plan(),
    tar_voila_server_up = function(config, page_url) TRUE
  )
  local_binary(c("echo \"$@\"", "exec sleep 60"))
  config <- local_config(tar_voila_autometric_dir = tempdir())
  withr::defer(tar_voila_stop())

  expect_equal(tar_voila_start(), "http://127.0.0.1:8765/")
  path_voila <- file.path(config@tar_voila_targets_store, "voila")
  expect_equal(
    readLines(file.path(path_voila, "agent.log")),
    paste(
      "agent -plan",
      file.path(path_voila, "plan.json"),
      "-store",
      config@tar_voila_targets_store,
      "-telemetry-dir",
      config@tar_voila_autometric_dir,
      "-url",
      config@url
    )
  )
  expect_equal(
    jsonlite::fromJSON(file.path(path_voila, "plan.json"))$PLAN_ID,
    example_plan()@PLAN_ID
  )

  # Uma chamada nova no mesmo store encerra o agente anterior
  previous_agent <- voila_state$session@agent
  tar_voila_start()
  expect_equal(previous_agent$is_alive(), FALSE)
  expect_equal(voila_state$session@agent$is_alive(), TRUE)
})

test_that("servidor que recusa ou agente que cai nao interrompem", {
  local_voila()
  local_mocked_bindings(
    tar_voila_plan_build = function(config, ...) example_plan(),
    tar_voila_server_up = function(config, page_url) FALSE
  )
  local_config()
  expect_null(tar_voila_start())

  local_mocked_bindings(tar_voila_server_up = function(config, page_url) TRUE)
  local_binary("exit 1")
  expect_message(page_url <- tar_voila_start(), "sem monitor")
  expect_null(page_url)
  expect_null(voila_state$session)
})

test_that("um store novo recebe o .gitignore do targets, e um store existente nao muda", {
  local_voila()
  local_binary("exit 0")
  path_project <- withr::local_tempdir()
  path_store <- file.path(path_project, "_targets")
  config <- tar_voila_config_set(
    tar_voila_targets_store = path_store,
    tar_voila_run_id = "r1",
    tar_voila_pipeline_name = "vendas"
  )
  tar_voila_agent_start(config, example_plan())$wait()

  # Mesmas regras que o targets grava em um store criado por ele
  withr::local_dir(withr::local_tempdir())
  targets::tar_script(list(targets::tar_target(a, 1)), ask = FALSE)
  targets::tar_make(reporter = "silent")
  read_rules <- function(path) {
    rules <- readLines(file.path(path, ".gitignore"))
    rules[!startsWith(rules, "#")]
  }
  expect_equal(read_rules(path_store), read_rules("_targets"))

  unlink(file.path(path_store, ".gitignore"))
  tar_voila_agent_start(config, example_plan())$wait()
  expect_false(file.exists(file.path(path_store, ".gitignore")))
})
