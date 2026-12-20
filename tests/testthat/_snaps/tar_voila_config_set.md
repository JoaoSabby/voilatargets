# valores invalidos interrompem e mantem a configuracao anterior

    Code
      tar_voila_config_set()
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `tar_voila_targets_store` deve ser um caminho, e a pasta acima dele deve existir
      - `run` deve ser um texto preenchido
      - `pipeline` deve ser um texto preenchido, com até 30 caracteres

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
      tar_voila_config_set(phases = list("a"), server = "docker", detail = NA)
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object properties are invalid:
      - @detail must be <character>, not <logical>
    Code
      tar_voila_config_set(token_file = "/nao/existe")
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `token_file` deve ser um arquivo existente
    Code
      tar_voila_config_set(run = 1)
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object properties are invalid:
      - @run must be <character>, not <double>

# server = rstudio para fora do RStudio

    Code
      local_config(server = "rstudio")
    Condition
      Error in `tar_voila_config_set()`:
      ! `server = "rstudio"` exige o RStudio e o pacote rstudioapi.

# pipeline e detail aceitam ate 30 caracteres, com ou sem acento

    Code
      tar_voila_config_set(pipeline = strrep("a", 31L), detail = strrep("b", 31L))
    Condition
      Error in `tar_voila_config_set()`:
      ! A configuração do Voilà é inválida.
      Caused by error:
      ! <voilatargets::tar_voila_config> object is invalid:
      - `pipeline` deve ser um texto preenchido, com até 30 caracteres
      - `detail` deve ser um texto com até 30 caracteres

