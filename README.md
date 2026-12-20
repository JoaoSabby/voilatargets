# voilatargets

Pacote R que liga um pipeline do [targets](https://docs.ropensci.org/targets/) ao
painel [Voilà](https://github.com/JoaoSabby/voila). O pipeline não muda: um agente à
parte lê o store, o log e a telemetria e envia o andamento ao servidor.

> **Situação:** o pacote traz o Voilà 1.1.0. A API de entrada e o agente chegam no
> Voilà 2.0.0. Até lá, `tar_voila_start()` avisa que não há monitor e o pipeline roda
> normalmente.

## Instalação

Precisa de Linux x86-64 com AVX-512 e do [Go](https://go.dev/dl/) 1.26 ou mais novo. O
Voilà é compilado na instalação com `GOAMD64=v4`, sem acessar a internet.

```r
pak::pak("JoaoSabby/voilatargets")
```

## Uso

```r
library(targets)
library(voilatargets)

tar_voila_config_set(
  store = tar_config_get("store"),
  log_file = "/dados/logs/vendas.log",
  telemetry_dir = "/dados/telemetria",
  crew_log_dir = "/dados/logs/crew",
  run = "20261220T080000",
  pipeline = "vendas",
  detail = "loja 12"
)
tar_voila_start()

tar_make()
```

`tar_voila_status()` mostra o agente, a fila e os passos. `tar_voila_stop()` encerra o
agente antes do fim.

## Atualizar o Voilà que vai no pacote

```bash
tools/update_voila.sh v1.1.0 ../voila
```
