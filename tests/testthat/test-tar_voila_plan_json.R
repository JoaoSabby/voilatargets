test_that("o JSON tem os nomes do contrato e DEPENDS sempre em lista", {
  steps <- list(tar_voila_step(STEP = "a"), tar_voila_step(STEP = "b", DEPENDS = "a"))
  expect_snapshot(cat(tar_voila_plan_json(example_plan(STEPS = steps))))
})
