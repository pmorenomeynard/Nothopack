# validate_nothopack_2.R
# Formal validation script for Nothopack 2.0.0 on R >= 4.3.
# Run from R/RStudio with:
#   source("D:/Dropbox/work/Codex/proyectos/NOTHOPACK/scripts/validate_nothopack_2.R")
# or from a terminal with:
#   Rscript "D:/Dropbox/work/Codex/proyectos/NOTHOPACK/scripts/validate_nothopack_2.R"

fail <- function(...) stop(paste0(...), call. = FALSE)
pass <- function(...) message("[OK] ", paste0(...))

check_required_columns <- function(x, cols, label) {
  missing_cols <- setdiff(cols, names(x))
  if (length(missing_cols) > 0) {
    fail(label, " is missing columns: ", paste(missing_cols, collapse = ", "))
  }
}

check_numeric_finite <- function(x, cols, label) {
  check_required_columns(x, cols, label)
  for (col in cols) {
    if (!is.numeric(x[[col]])) fail(label, "$", col, " is not numeric")
    if (any(!is.finite(x[[col]]))) fail(label, "$", col, " has non-finite values")
  }
}

run_quiet <- function(expr) {
  withCallingHandlers(
    expr,
    warning = function(w) {
      message("[warning] ", conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
}

message("Nothopack validation started")
message("R version: ", R.version.string)

if (!requireNamespace("Nothopack", quietly = TRUE)) {
  fail("Nothopack is not installed in this R library.")
}

library(Nothopack)
version <- as.character(utils::packageVersion("Nothopack"))
message("Nothopack version: ", version)
message("Nothopack path: ", find.package("Nothopack"))

if (version != "2.0.0") {
  fail("Expected Nothopack 2.0.0, but found ", version)
}
pass("package loads and version is 2.0.0")

# 1. Stand-level simulation --------------------------------------------------
stand_result <- run_quiet({
  BA <- c(36.5, 2.8, 1.6, 2.4)
  N <- c(464, 23, 16, 48)
  stand_input <- input_module(
    ZONE = 1,
    AD = 28,
    HD = 18.5,
    AF = 40,
    N = N,
    BA = BA,
    type = "stand",
    ddiam = FALSE,
    V_model = 1
  )
  core_module(input = stand_input)
})

check_numeric_finite(stand_result$data.sim, c("AGE", "HD", "NHA", "QD", "BA", "VTOT"), "stand_result$data.sim")
if (nrow(stand_result$data.sim) != 13) fail("stand simulation expected 13 rows, got ", nrow(stand_result$data.sim))
pass("stand-level simulation")

# 2. Tree/plot simulation ----------------------------------------------------
tree_result <- run_quiet({
  tree_input <- input_module(
    ZONE = 1,
    AD = 28,
    AF = 33,
    type = "tree",
    area = 500,
    tree.list = plot_example,
    T_model = 2
  )
  core_module(input = tree_input)
})

check_numeric_finite(tree_result$data.sim, c("AGE", "HD", "NHA", "QD", "BA", "VTOT"), "tree_result$data.sim")
check_numeric_finite(tree_result$tree.list, c("ID", "SPECIES", "DBH", "HT", "SS", "FT", "DBH0", "VIND"), "tree_result$tree.list")
if (nrow(tree_result$data.sim) != 6) fail("tree/core simulation expected 6 rows, got ", nrow(tree_result$data.sim))
pass("tree/plot simulation")

# 3. Individual annual DBH increment ----------------------------------------
aidbh_values <- c(
  AIDBH_module(BALc = 2, SDI = 800, DBH = 15, A = 30, SS = 1, model = 1),
  AIDBH_module(BALc = 2, SDI = 800, DBH = 15, A = 30, SS = 1, AD = 50, SSCAL = 0.5, model = 2),
  AIDBH_module(SP = 3, ZONE = 2, BALc = 2, SDI = 800, DBH = 15, A = 30, SS = 1, model = 3),
  AIDBH_module(SP = 3, ZONE = 2, BALc = 2, SDI = 800, DBH = 15, A = 30, SS = 1, AD = 50, SSCAL = 0.5, model = 4)
)

if (any(!is.finite(aidbh_values))) fail("AIDBH values include non-finite results")
if (any(aidbh_values <= 0)) fail("AIDBH values should be positive")
message("AIDBH values: ", paste(round(aidbh_values, 6), collapse = ", "))
pass("individual annual DBH increment models")

# 4. Compatibility PY and PG -------------------------------------------------
compat_results <- run_quiet({
  tree_input <- input_module(
    ZONE = 2,
    AD = 28,
    HD = 23.5,
    AF = 45,
    type = "tree",
    area = 500,
    tree.list = plot_example,
    ddiam = FALSE
  )
  sim_tree <- core_module(input = tree_input)

  BA <- c(1.086, 38.915, 0.0, 0.313)
  N <- c(60, 780, 0, 80)
  stand_input <- input_module(
    ZONE = 2,
    AD = 28,
    HD = 23.5,
    AF = 45,
    N = N,
    BA = BA,
    type = "stand",
    ddiam = FALSE
  )
  sim_stand <- core_module(input = stand_input)

  sim_tree$comptype <- "PY"
  sim_tree$type <- "comp"
  comp_py <- comp_module(sim.tree = sim_tree, sim.stand = sim_stand)

  sim_tree$comptype <- "PG"
  sim_tree$type <- "comp"
  comp_pg <- comp_module(sim.tree = sim_tree, sim.stand = sim_stand)

  list(py = comp_py, pg = comp_pg)
})

check_numeric_finite(compat_results$py$sp.table, c("N", "BA", "QD", "VTHA"), "compat_results$py$sp.table")
check_numeric_finite(compat_results$pg$sp.table, c("N", "BA", "QD", "VTHA"), "compat_results$pg$sp.table")
if (!isTRUE(all.equal(compat_results$py$sp.table$BA[5], 64.610863, tolerance = 1e-5))) {
  fail("PY compatibility total BA differs from expected value")
}
if (!isTRUE(all.equal(compat_results$pg$sp.table$BA[5], 64.610863, tolerance = 1e-5))) {
  fail("PG compatibility total BA differs from expected value")
}
pass("compatibility PY and PG")

message("Nothopack validation completed successfully")

