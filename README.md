# voilatargets

Pacote R que liga um pipeline do [targets](https://docs.ropensci.org/targets/) ao
painel [Voilà](https://github.com/JoaoSabby/voila). O pipeline não muda: um agente à
parte lê o store, o log e a telemetria e envia o andamento ao servidor.

## Instalação

Precisa de Linux e do [Go](https://go.dev/dl/) 1.26 ou mais novo. O Voilà é compilado na
instalação, sem acessar a internet, e usa AVX-512 ou AVX2 quando a CPU tem. Instale na
máquina em que o painel vai rodar: o binário não abre em uma CPU mais antiga.

```r
pak::pak("JoaoSabby/voilatargets")
```

## Uso

```r
library(targets)
library(voilatargets)

tar_voila_config_set(
  tar_voila_targets_store = tar_config_get("store"),
  tar_voila_targets_crew_log_dir = "/dados/logs/crew",
  tar_voila_logger_file = "/dados/logs/vendas.log",
  tar_voila_autometric_dir = "/dados/telemetria",
  tar_voila_run_id = "20261220T080000",
  tar_voila_pipeline_name = "vendas"
)
tar_voila_start()

tar_make()
```

Utilize um conjunto de run + pipeline único por execução: repetir o conjunto substitui o
registro anterior no histórico do Voilà.

`tar_voila_start()` mostra o endereço da página e o devolve. No RStudio Server, tanto no
console quanto no terminal, o endereço já vem traduzido para abrir no seu navegador.

`tar_voila_status()` mostra o agente, a fila e os passos. `tar_voila_stop()` encerra o
agente antes do fim.

## Atualizar o Voilà que vai no pacote

Todo dia o GitHub confere se saiu Voilà novo. Se saiu, traz o código, soma 1 ao minor do
pacote, roda o `R CMD check` com um pipeline de verdade e publica na `main`. Se o check
falhar, nada é publicado. Para receber a versão nova, reinstale o pacote.

Para atualizar à mão:

```bash
tools/update_voila.sh v1.2.0 ../voila
```
