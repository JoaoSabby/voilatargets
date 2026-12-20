test_that("sem sessao mostra o motivo", {
  local_voila()
  expect_snapshot(tar_voila_status())
})

test_that("junta o agente, a fila e o plano do servidor", {
  local_voila()
  config <- local_config()
  local_session(config)
  local_mocked_bindings(tar_voila_server_get = function(config, path) {
    body <- list(
      PIPELINE = "vendas",
      RUN = "r1",
      STATE = "running",
      STEPS_DONE = 17L,
      STEPS_TOTAL = 24L,
      STEPS_ERRORED = 0L,
      LAST_RECORD = "2026-12-20T08:41:07-03:00"
    )
    list(status = 200L, body = body, reason = NULL)
  })
  status <- tar_voila_status()
  expect_equal(status@active, TRUE)
  expect_equal(status@queued, 0L)
  expect_snapshot(status, transform = function(lines) {
    ifelse(grepl("pid", lines), "v Agente ativo (pid <pid>)", lines)
  })

  tar_voila_stop()
  expect_match(tar_voila_status()@agent$reason, "encerrado")
})
