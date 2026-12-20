test_that("o plano valido e aceito", {
  expect_equal(example_plan()@PLAN_VERSION, 1L)
})

test_that("o plano segue as regras do contrato", {
  step <- tar_voila_step(STEP = "a", DEPENDS = "z")
  expect_snapshot(error = TRUE, {
    example_plan(PLAN_ID = "abc")
    example_plan(STEPS = list(step, step))
    tar_voila_plan(STEPS = list())
    tar_voila_step(STEP = "")
  })
})
