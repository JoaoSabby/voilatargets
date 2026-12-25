test_that("o plano valido e aceito", {
  expect_equal(example_plan()@PLAN_VERSION, 1L)
})

test_that("o plano segue as regras do contrato", {
  step <- tar_voila_step(STEP = "a", DEPENDS = "z")
  expect_error(example_plan(PLAN_ID = "abc"), "UUID vers\u00e3o 4")
  expect_error(example_plan(STEPS = list(step, step)), "passos repetidos: a")
  expect_error(example_plan(STEPS = list(step)), "fora do plano: z")
  expect_error(tar_voila_plan(STEPS = list()), "ao menos um passo")
  expect_error(tar_voila_step(STEP = ""), "`STEP` deve ser um texto preenchido")
})
