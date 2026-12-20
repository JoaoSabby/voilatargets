# o plano segue as regras do contrato

    Code
      example_plan(PLAN_ID = "abc")
    Condition
      Error:
      ! <voilatargets::tar_voila_plan> object is invalid:
      - `PLAN_ID` deve ser um UUID versão 4
    Code
      example_plan(STEPS = list(step, step))
    Condition
      Error:
      ! <voilatargets::tar_voila_plan> object is invalid:
      - passos repetidos: a
      - dependências fora do plano: z
    Code
      tar_voila_plan(STEPS = list())
    Condition
      Error:
      ! <voilatargets::tar_voila_plan> object is invalid:
      - o plano deve ter ao menos um passo
    Code
      tar_voila_step(STEP = "")
    Condition
      Error:
      ! <voilatargets::tar_voila_step> object is invalid:
      - `STEP` deve ser um texto preenchido

