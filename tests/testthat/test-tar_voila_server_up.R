# Respostas fixas do servidor, na ordem das consultas; a ultima se repete
local_health <- function(..., env = parent.frame()) {
  responses <- list(...)
  calls <- new.env()
  calls$count <- 0L
  local_mocked_bindings(
    tar_voila_server_get = function(config, path) {
      calls$count <- calls$count + 1L
      responses[[min(calls$count, length(responses))]]
    },
    tar_voila_server_launch = function(config) {
      calls$launched <- TRUE
    },
    .env = env
  )
  calls
}
down <- list(status = NA_integer_, body = list(), reason = "conexao recusada")
ready <- list(status = 200L, body = list(PROTOCOLS = "v1"), reason = NULL)

test_that("servidor no ar com v1 libera o agente e nao sobe outro", {
  local_voila()
  calls <- local_health(ready)
  expect_snapshot(is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/"))
  expect_equal(is_ready, TRUE)
  expect_null(calls$launched)
})

test_that("endereco local sem servidor sobe o servidor e espera", {
  local_voila()
  calls <- local_health(down, down, ready)
  suppressMessages(is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/"))
  expect_equal(is_ready, TRUE)
  expect_equal(calls$launched, TRUE)
})

test_that("endereco de outra maquina nunca sobe servidor e nao impede o agente", {
  local_voila()
  calls <- local_health(down)
  config <- local_config(url = "http://servidor:8765")
  expect_snapshot(is_ready <- tar_voila_server_up(config, "http://servidor:8765/"))
  expect_equal(is_ready, TRUE)
  expect_null(calls$launched)
})

test_that("credencial recusada ou protocolo sem v1 impedem o agente", {
  local_voila()
  local_health(list(status = 401L, body = list(), reason = "sem credencial"))
  expect_snapshot(is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/"))
  expect_equal(is_ready, FALSE)
  local_health(list(status = 200L, body = list(PROTOCOLS = "v9"), reason = NULL))
  expect_snapshot(is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/"))
  expect_equal(is_ready, FALSE)
})

test_that("painel local de outra versao gera aviso e nao impede o agente", {
  local_voila()
  local_health(list(status = 200L, body = list(PROTOCOLS = "v1", VERSION = "0.0.1"), reason = NULL))
  expect_message(is_ready <- tar_voila_server_up(local_config(), "http://x/"), "0.0.1")
  expect_equal(is_ready, TRUE)
  version <- utils::packageDescription("voilatargets")[["Config/voila/version"]]
  local_health(list(status = 200L, body = list(PROTOCOLS = "v1", VERSION = version), reason = NULL))
  expect_no_message(
    tar_voila_server_up(local_config(), "http://x/"),
    message = "encerre"
  )
})
