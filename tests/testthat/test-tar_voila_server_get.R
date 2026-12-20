test_that("as respostas viram codigo, corpo e motivo", {
  skip_on_cran()
  skip_if_not_installed("httpuv")
  local_voila()
  url <- local_server(list(
    "/v1/health" = list(status = 200L, body = "{\"PROTOCOLS\": [\"v1\"]}"),
    "/texto" = list(status = 500L, body = "falhou"),
    "/token" = list(status = 200L, body = "token")
  ))
  file_token <- withr::local_tempfile(lines = "segredo")
  config <- local_config(url = url, token_file = file_token)

  expect_equal(
    tar_voila_server_get(config, "/v1/health"),
    list(status = 200L, body = list(PROTOCOLS = "v1"), reason = NULL)
  )
  expect_equal(tar_voila_server_get(config, "/outra")$reason, "plano desconhecido")
  expect_equal(tar_voila_server_get(config, "/texto")$reason, "resposta HTTP 500")
  expect_equal(tar_voila_server_get(config, "/token")$body$TOKEN, "Bearer segredo")
})

test_that("servidor fora do ar devolve o motivo", {
  local_voila()
  response <- tar_voila_server_get(local_config(url = "http://127.0.0.1:1"), "/")
  expect_equal(response$status, NA_integer_)
  expect_match(response$reason, "127.0.0.1")
})
