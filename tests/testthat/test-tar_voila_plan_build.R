test_that("o plano repete o pipeline do examples/targets", {
  skip_if_not_installed("tarchetypes")
  skip_if_not_installed("crew")
  local_voila()
  path_pipeline <- withr::local_tempdir()
  file.copy(test_path("fixtures", "pipeline", "_targets.R"), path_pipeline)
  config <- local_config(
    phases = list(Verification = c("pipelinePlan", "sourceFile", "sourceHash"))
  )
  withr::local_dir(path_pipeline)
  plan <- tar_voila_plan_build(config)

  expect_equal(plan@WORKERS, 3L)
  names(plan@STEPS) <- purrr::map_chr(plan@STEPS, function(step) step@STEP)
  steps <- purrr::map(plan@STEPS, S7::props)[order(names(plan@STEPS))]
  expect_snapshot(cat(
    purrr::map_chr(steps, function(step) {
      paste(
        step$STEP,
        step$OPERATION,
        step$PHASE,
        step$STAGE,
        toString(sort(step$DEPENDS)),
        sep = " | "
      )
    }),
    sep = "\n"
  ))

  # A leitura nao cria nada na pasta do pipeline
  expect_equal(list.files(path_pipeline, all.files = TRUE, no.. = TRUE), "_targets.R")
})

test_that("pipeline sem _targets.R interrompe com mensagem clara", {
  local_voila()
  config <- local_config()
  withr::local_dir(withr::local_tempdir())
  expect_error(tar_voila_plan_build(config), "ler os targets do pipeline")
})
