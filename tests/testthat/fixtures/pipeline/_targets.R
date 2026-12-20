library(targets)
library(tarchetypes)

tar_option_set(controller = crew::crew_controller_local(name = "voila_test", workers = 3L))

tar_plan(
  pipelinePlan = WritePipelinePlan(),
  sourceFile = CheckSourceFile(),
  sourceHash = CheckSourceHash(sourceFile = sourceFile),
  rawSales = ExtractSales(sourceFile = sourceFile, sourceHash = sourceHash),
  rawCustomers = ExtractCustomers(sourceFile = sourceFile, sourceHash = sourceHash),
  tar_target(loadedSales, LoadSales(rawSales = rawSales), description = "Loading"),
  validatedSales = ValidateSales(
    rawSales = rawSales,
    rawCustomers = rawCustomers,
    loadedSales = loadedSales
  ),
  enrichedSales = EnrichSales(validatedSales = validatedSales, rawCustomers = rawCustomers),
  profileSales = ProfileSales(validatedSales = validatedSales),
  publishedSales = PublishSales(enrichedSales = enrichedSales),
  publishedProfile = PublishProfile(profileSales = profileSales),
  cleanedWork = CleanWorkFiles(
    publishedSales = publishedSales,
    publishedProfile = publishedProfile
  )
) |>
  tar_hook_outer(hook = HookOuterOperation(.x)) |>
  tar_hook_before(hook = HookBeforeOperation())
