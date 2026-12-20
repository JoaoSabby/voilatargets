operations <- function(...) tar_voila_operation_name(rlang::exprs(...))

test_that("a operacao e a funcao chamada no comando", {
  expect_equal(operations(f(a), pkg::g(), a), c("f", "pkg::g", ""))
  expect_equal(
    operations({
      b <- 1
      h(b)
    }),
    "h"
  )
})

test_that("o gancho que envolve todos os targets e descartado", {
  expect_equal(operations(hook(f(a)), hook(g())), c("f", "g"))
  expect_equal(operations(load(a), load(b)), c("load", "load"))
  expect_equal(operations(hook(f(a))), "hook")
})
