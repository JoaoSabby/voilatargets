# o JSON tem os nomes do contrato e DEPENDS sempre em lista

    Code
      cat(tar_voila_plan_json(example_plan(STEPS = steps)))
    Output
      {
        "PLAN_ID": "3f6c1b2e-8d4a-4c7f-9e21-5a0b7d3c9f18",
        "PLAN_VERSION": 1,
        "RUN": "r1",
        "PROCESS": "",
        "PIPELINE": "vendas",
        "DETAIL": "",
        "WORKERS": 1,
        "STEPS": [
          {
            "STEP": "a",
            "OPERATION": "",
            "PHASE": "",
            "STAGE": "",
            "DEPENDS": []
          },
          {
            "STEP": "b",
            "OPERATION": "",
            "PHASE": "",
            "STAGE": "",
            "DEPENDS": [
              "a"
            ]
          }
        ]
      }

