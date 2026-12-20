# o plano repete o pipeline do examples/targets

    Code
      cat(purrr::map_chr(steps, function(step) {
        paste(step$STEP, step$OPERATION, step$PHASE, step$STAGE, toString(sort(step$
          DEPENDS)), sep = " | ")
      }), sep = "\n")
    Output
      cleanedWork | CleanWorkFiles |  |  | publishedProfile, publishedSales
      enrichedSales | EnrichSales |  |  | rawCustomers, validatedSales
      loadedSales | LoadSales |  | Loading | rawSales
      pipelinePlan | WritePipelinePlan | Verification |  | 
      profileSales | ProfileSales |  |  | validatedSales
      publishedProfile | PublishProfile |  |  | profileSales
      publishedSales | PublishSales |  |  | enrichedSales
      rawCustomers | ExtractCustomers |  |  | sourceFile, sourceHash
      rawSales | ExtractSales |  |  | sourceFile, sourceHash
      sourceFile | CheckSourceFile | Verification |  | 
      sourceHash | CheckSourceHash | Verification |  | sourceFile
      validatedSales | ValidateSales |  |  | loadedSales, rawCustomers, rawSales

