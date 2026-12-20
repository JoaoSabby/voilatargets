# valores invalidos interrompem e mantem a configuracao anterior

    Code
      tar_voila_config_set()
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `tar_voila_targets_store` deve ser um caminho, e a pasta acima dele deve existir
      - `tar_voila_run_id` deve ser um texto preenchido
      - `tar_voila_pipeline_name` deve ser um texto preenchido, com até 30 caracteres

---

    Code
      tar_voila_config_set(tar_voila_targets_store = "/nao/existe/_targets")
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `tar_voila_targets_store` deve ser um caminho, e a pasta acima dele deve existir
    Code
      tar_voila_config_set(tar_voila_logger_file = "/nao/existe/vendas.log", url = "servidor:80")
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `tar_voila_logger_file` deve ser um caminho, e a pasta acima dele deve existir
      - `url` deve começar com http:// ou https://
    Code
      tar_voila_config_set(phases = list("a"), server = "docker")
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `phases` deve ser uma lista nomeada com os nomes dos targets de cada fase
      - `server` deve ser "process" ou "rstudio"
    Code
      tar_voila_config_set(token_file = "/nao/existe")
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `token_file` deve ser um arquivo existente
    Code
      tar_voila_config_set(tar_voila_run_id = 1)
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object properties are invalid:
      - @tar_voila_run_id must be <character>, not <double>

# server = rstudio para fora do RStudio

    Code
      local_config(server = "rstudio")
    Condition
      Error in `tar_voila_config_set()`:
      ! `server = "rstudio"` exige o RStudio e o pacote rstudioapi.

# o nome do pipeline aceita ate 30 caracteres, com ou sem acento

    Code
      tar_voila_config_set(tar_voila_pipeline_name = strrep("a", 31L))
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `tar_voila_pipeline_name` deve ser um texto preenchido, com até 30 caracteres

