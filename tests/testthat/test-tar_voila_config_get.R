test_that("sem configuracao devolve NULL", {
  local_voila()
  expect_null(tar_voila_config_get())
})

test_that("a configuracao e mostrada em linhas curtas", {
  local_voila()
  tar_voila_config_set(
    tar_voila_targets_store = "/tmp",
    tar_voila_run_id = "r1",
    tar_voila_pipeline_name = "vendas {1 + 1}",
    phases = list(Carga = "a", Fim = "b")
  )
  expect_snapshot(tar_voila_config_get())
})
