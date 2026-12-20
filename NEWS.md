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
