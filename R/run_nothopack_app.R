#' Run the Nothopack Shiny app
#'
#' Opens the interactive Shiny application bundled with Nothopack.
#'
#' @return The return value from [shiny::runApp()].
#' @export
run_nothopack_app <- function() {
  if (!requireNamespace("shiny", quietly = TRUE)) {
    stop("The 'shiny' package is required to run the Nothopack app.", call. = FALSE)
  }

  app_dir <- system.file("shiny", "nothopack-app", package = "Nothopack")
  if (app_dir == "") {
    stop("The Nothopack Shiny app was not found in the installed package.", call. = FALSE)
  }

  shiny::runApp(app_dir)
}