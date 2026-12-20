test_that("sem agente devolve FALSE e com agente encerra", {
  local_voila()
  expect_equal(tar_voila_stop(), FALSE)
  local_session(local_config())
  expect_equal(tar_voila_stop(), TRUE)
  expect_equal(voila_state$session@agent$is_alive(), FALSE)
  expect_equal(tar_voila_stop(), FALSE)
})
