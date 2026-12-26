# voilatargets 0.4.0

* Traz o Voilà 1.2.1. No fuso do Brasil, o log e a telemetria voltam a chegar ao painel: o
  Voilà 1.2.0 lia em hora local o início do `tar_make()`, que o `targets` grava em UTC.
* As horas da página seguem o fuso do ambiente (`TZ`), e o histórico guarda os últimos
  registros da execução.

# voilatargets 0.3.0

* `tar_voila_start()` grava o `.gitignore` em um store novo. Antes, o `targets` achava a
  pasta já criada e não o gravava, e um `git add` podia levar os dados do pipeline.
* `tar_voila_start()` avisa quando o painel local no ar é de outra versão do Voilà, como
  acontece depois de atualizar o pacote.
* O log do servidor local (`voila.log`) não é mais apagado a cada subida. O pacote passa a
  pedir o `processx` 3.9.0 ou mais novo.

# voilatargets 0.2.1

* Traz o Voilà 1.2.0, com a API de entrada (`/v1/`) e o comando `voila agent`:
  `tar_voila_start()` passa a acompanhar o pipeline.

# voilatargets 0.2.0

* A instalação lê as instruções da CPU e compila o Voilà com `GOAMD64=v4`, `v3` ou
  `v1`. O pacote não exige mais x86-64 nem depende do `purrr`.
* O servidor e o agente que o pacote usa chegam no Voilà 1.2.0, e não mais na 2.0.0.
* `tar_voila_config_set()` tem parâmetros com nomes novos, e os antigos deixam de
  funcionar: `store` é `tar_voila_targets_store`, `crew_log_dir` é
  `tar_voila_targets_crew_log_dir`, `log_file` é `tar_voila_logger_file`,
  `telemetry_dir` é `tar_voila_autometric_dir`, `run` é `tar_voila_run_id` e
  `pipeline` é `tar_voila_pipeline_name`. O `detail` foi removido.
* `tar_voila_config_set()` aceita até 30 caracteres em `tar_voila_pipeline_name`, e o
  endereço padrão passa a ser `http://127.0.0.1:8765`, a mesma porta do Voilà.
* `tar_voila_start()` mostra e devolve o endereço da página, já traduzido quando o R
  roda no console ou no terminal do RStudio Server. Sem monitor, devolve `NULL`.
* `tar_voila_start()` não para mais com erro quando nenhum target tem `description`.

# voilatargets 0.1.0

* Primeira versão. Traz o código do Voilà 1.1.0, compilado na instalação. A API de
  entrada (`/v1/`) e o agente chegam no Voilà 2.0.0; até lá, `tar_voila_start()`
  avisa que não há monitor e o pipeline roda normalmente.
* `tar_voila_config_set()` e `tar_voila_config_get()` guardam e mostram os
  parâmetros e os caminhos da execução.
* `tar_voila_start()` monta o plano a partir dos targets, garante o servidor e sobe
  o agente.
* `tar_voila_status()` mostra o agente, a fila local e a situação do plano.
* `tar_voila_stop()` encerra o agente antes do fim do pipeline.
