test_that("conta os registros depois do ultimo confirmado", {
  path_store <- withr::local_tempdir()
  path_voila <- file.path(path_store, "voila")
  dir.create(path_voila)
  expect_equal(tar_voila_queue_count(path_store), 0L)

  writeLines(c("{}", "{}", "{}"), file.path(path_voila, "spool.jsonl"))
  expect_equal(tar_voila_queue_count(path_store), 3L)
  writeLines("2", file.path(path_voila, "spool.ack"))
  expect_equal(tar_voila_queue_count(path_store), 1L)
  file.create(file.path(path_voila, "spool.ack"))
  expect_equal(tar_voila_queue_count(path_store), 3L)
})
