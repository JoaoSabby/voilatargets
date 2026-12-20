# servidor no ar com v1 libera o agente e nao sobe outro

    Code
      is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/")
    Message
      v Voilà em <http://ludu:8787/p/abc/>

# endereco de outra maquina nunca sobe servidor e nao impede o agente

    Code
      is_ready <- tar_voila_server_up(config, "http://servidor:8765/")
    Message
      x O servidor <http://servidor:8765> não respondeu: conexao recusada
      x O envio começa quando o servidor voltar.

# credencial recusada ou protocolo sem v1 impedem o agente

    Code
      is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/")
    Message
      x O servidor <http://127.0.0.1:8765> recusou o plano: sem credencial
      x O pipeline segue sem monitor.

---

    Code
      is_ready <- tar_voila_server_up(local_config(), "http://ludu:8787/p/abc/")
    Message
      x O servidor <http://127.0.0.1:8765> recusou o plano: protocolo v1 ausente
      x O pipeline segue sem monitor.

