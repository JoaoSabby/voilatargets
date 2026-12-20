# Limpa a sessao do pacote e troca as variaveis de ambiente durante o teste
local_voila <- function(env = parent.frame()) {
  withr::local_envvar(
    VOILA_URL = NA,
    VOILA_TOKEN_FILE = NA,
    RS_SERVER_URL = NA,
    RS_PORT_TOKEN = NA,
    DISPLAY = NA,
    R_USER_DATA_DIR = withr::local_tempdir(.local_envir = env),
    .local_envir = env
  )
  rm(list = ls(voila_state), envir = voila_state)
  withr::defer(rm(list = ls(voila_state), envir = voila_state), envir = env)
}

# Configuracao valida em uma pasta temporaria
local_config <- function(..., env = parent.frame()) {
  path_store <- withr::local_tempdir(.local_envir = env)
  tar_voila_config_set(
    tar_voila_targets_store = path_store,
    tar_voila_run_id = "r1",
    tar_voila_pipeline_name = "vendas",
    ...
  )
}

# Plano com um passo
example_plan <- function(...) {
  plan_fields <- list(
    PLAN_ID = "3f6c1b2e-8d4a-4c7f-9e21-5a0b7d3c9f18",
    RUN = "r1",
    PIPELINE = "vendas",
    STEPS = list(tar_voila_step(STEP = "a"))
  )
  plan_fields[...names()] <- list(...)
  rlang::exec(tar_voila_plan, !!!plan_fields)
}

# Binario de mentira: um shell script que responde ao SIGTERM
local_binary <- function(script, env = parent.frame()) {
  file_binary <- withr::local_tempfile(.local_envir = env)
  writeLines(c("#!/bin/sh", script), file_binary)
  Sys.chmod(file_binary, "755")
  local_mocked_bindings(tar_voila_binary = function(...) file_binary, .env = env)
}

# Sessao com um processo que fica em execucao
local_session <- function(config, env = parent.frame()) {
  agent <- processx::process$new("sleep", "60")
  withr::defer(agent$kill(), envir = env)
  voila_state$session <- tar_voila_session(
    config = config,
    plan = example_plan(),
    agent = agent
  )
}

# Servidor HTTP de mentira, em outro processo porque o curl bloqueia a sessao
local_server <- function(responses, env = parent.frame()) {
  port <- httpuv::randomPort()
  server <- callr::r_bg(
    function(port, responses) {
      httpuv::runServer(
        "127.0.0.1",
        port,
        list(call = function(req) {
          response <- responses[[req$PATH_INFO]]
          if (is.null(response)) {
            response <- list(status = 404L, body = "{\"ERROR\": \"plano desconhecido\"}")
          }
          if (identical(response$body, "token")) {
            response$body <- paste0("{\"TOKEN\": \"", req$HTTP_AUTHORIZATION, "\"}")
          }
          list(
            status = response$status,
            headers = list("Content-Type" = "application/json"),
            body = response$body
          )
        })
      )
    },
    args = list(port = port, responses = responses)
  )
  withr::defer(server$kill(), envir = env)
  url <- paste0("http://127.0.0.1:", port)
  Find(x = seq_len(100L), f = function(attempt) {
    Sys.sleep(0.1)
    !is.na(tar_voila_server_get(local_config(url = url), "/")$status)
  })
  url
}
