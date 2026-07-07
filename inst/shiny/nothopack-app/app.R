library(shiny)
library(Nothopack)

if (!requireNamespace("sf", quietly = TRUE)) {
  stop("The 'sf' package is required to run this app.", call. = FALSE)
}
sf::sf_use_s2(FALSE)

`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

app_file <- sys.frame(1)$ofile
app_dir <- if (is.null(app_file)) {
  normalizePath(getwd(), winslash = "/", mustWork = FALSE)
} else {
  dirname(normalizePath(app_file, winslash = "/", mustWork = FALSE))
}

txt <- list(
  en = list(
    app_title = "Nothopack",
    app_subtitle = "Growth and yield simulator for mixed Nothofagus second-growth forests",
    language = "Language",
    location = "Location",
    stand = "Stand simulation",
    tree = "Individual-tree simulation",
    compatibility = "Compatibility",
    dictionary = "Variable dictionary",
    about = "Background",
    selected_zone = "Selected growth zone",
    download_csv = "Download CSV",
    download_png = "Download PNG",
    compat_info = "Compatibility methods",
    compat_text = "PY adjusts individual-tree predictions proportionally to match stand-level yield at the projection age. PG adjusts proportional growth so tree-level changes are constrained by the stand-level projection. Both methods keep the tree list while forcing consistency with stand-level basal area and mortality.",
    about_text = "NOTHOPACK is a growth and yield simulator for second-growth RORACO forests dominated by Raulí, Roble and Coigüe in southern Chile. The simulator includes inventory processing, whole-stand simulation, individual-tree simulation, stand-tree compatibility and thinning. It was developed from FONDEF D97I1065 and subsequent work by Universidad Austral de Chile, CIEP and collaborators.",
    authors = "Authors",
    institutions = "Institutions",
    features = "Main features",
    how_to_use = "How to use this Shiny app",
    publications = "Associated publications and resources",
    estimate_zone = "Estimate from coordinates",
    manual_zone = "Select manually",
    longitude = "Longitude",
    latitude = "Latitude",
    growth_zone = "Growth zone",
    detected_zone = "Detected growth zone",
    detected_subzone = "Detected subzone",
    use_zone = "Use detected zone",
    map_hint = "Click the map or enter coordinates to detect the growth zone.",
    outside_zone = "Coordinates are outside the available growth-zone map. Select the growth zone manually or verify the coordinates.",
    initial_age = "Initial age",
    final_age = "Final age",
    dominant_height = "Dominant height",
    diameter_distribution = "Generate diameter distribution",
    trees_ha = "Trees per hectare",
    basal_area = "Basal area",
    run_stand = "Run stand simulation",
    run_tree = "Run tree simulation",
    run_comp = "Run compatibility",
    use_example = "Use example plot",
    upload_csv = "Upload tree-list CSV",
    csv_hint = "Required columns: ID, SPECIES, DBH, HT, SS, FT. Optional thinning column: FT.thin, where 1 keeps the tree and 0 removes it at thinning age.",
    plot_area = "Plot area",
    comp_method = "Compatibility method",
    series = "Simulation series",
    stand_table = "Stand table",
    tree_list = "Tree list",
    product_table = "Product volumes",
    product_spec = "Product specification",
    product_spec_hint = "Edit as CSV with columns Product, Dmin, Length. Default products follow: Sawlog 24 cm / 3.7 m, Pulpwood 10 cm / 2.44 m, Residual.",
    thinning = "Thinning",
    use_thinning = "Apply thinning",
    thinning_age = "Thinning age",
    thinning_ba = "Basal area removal",
    thinning_tree_note = "If the CSV includes FT.thin, it is used directly: 1 keeps the tree and 0 removes it at thinning age. If FT.thin is absent, the app removes trees from smaller DBH upward until the target basal area removal is approximated.",
    comp_tree_note = "Compatibility requires an individual-tree plot CSV. Upload a plot before running PY or PG.",
    comp_tree_required = "Upload an individual-tree plot CSV to run compatibility.",
    hd_used = "Dominant height is",
    hd_required = "Dominant height could not be calculated from the uploaded plot. Check DBH, HT and plot expansion factor (FT).",
    warnings = "Warnings",
    model_warnings = "Model-use warnings",
    no_warnings = "No warnings.",
    no_model_warnings = "Inputs are within the main practical ranges checked by the app.",
    final_age_error = "Final age must be greater than or equal to initial age.",
    af90 = "Final age is above 90 years. It is recommended to limit growth estimates to stands under 90 years.",
    long_projection = "Projection period is greater than 10 years. Interpret results carefully as a long projection.",
    calibration = "Some stand inputs are outside observed validation ranges; results should be interpreted as extrapolation.",
    dbh_range = "Some tree DBH values are outside the 5-90 cm range used by Nothopack diameter classes.",
    no_ddist = "No diameter distribution is available for this simulation.",
    no_tree = "No tree list is available for this simulation."
  ),
  es = list(
    app_title = "Nothopack",
    app_subtitle = "Simulador de crecimiento y rendimiento para renovales mixtos de Nothofagus",
    language = "Idioma",
    location = "Ubicacion",
    stand = "Simulacion de rodal",
    tree = "Simulacion de arboles individuales",
    compatibility = "Compatibilidad",
    dictionary = "Diccionario de variables",
    about = "Antecedentes",
    selected_zone = "Zona de crecimiento seleccionada",
    download_csv = "Descargar CSV",
    download_png = "Descargar PNG",
    compat_info = "Metodos de compatibilidad",
    compat_text = "PY ajusta proporcionalmente las predicciones de arboles individuales para hacerlas coincidir con el rendimiento del modelo de rodal a la edad de proyeccion. PG ajusta el crecimiento proporcional, de modo que los cambios a nivel de arbol quedan restringidos por la proyeccion de rodal. Ambos metodos conservan la lista de arboles, pero fuerzan consistencia con area basal y mortalidad a nivel de rodal.",
    about_text = "NOTHOPACK es un simulador de crecimiento y rendimiento para renovales RORACO dominados por rauli, roble y coigue en el sur de Chile. El simulador incluye procesamiento de inventarios, simulacion de rodal, simulacion de arboles individuales, compatibilidad rodal-arbol y raleo. Fue desarrollado a partir del proyecto FONDEF D97I1065 y trabajo posterior de Universidad Austral de Chile, CIEP y colaboradores.",
    authors = "Autores",
    institutions = "Instituciones",
    features = "Caracteristicas principales",
    how_to_use = "Como usar esta aplicacion Shiny",
    publications = "Publicaciones y recursos asociados",
    estimate_zone = "Estimar desde coordenadas",
    manual_zone = "Seleccionar manualmente",
    longitude = "Longitud",
    latitude = "Latitud",
    growth_zone = "Zona de crecimiento",
    detected_zone = "Zona de crecimiento detectada",
    detected_subzone = "Subzona detectada",
    use_zone = "Usar zona detectada",
    map_hint = "Haz clic en el mapa o ingresa coordenadas para detectar la zona de crecimiento.",
    outside_zone = "Las coordenadas estan fuera del mapa disponible de zonas. Selecciona la zona manualmente o verifica las coordenadas.",
    initial_age = "Edad inicial",
    final_age = "Edad final",
    dominant_height = "Altura dominante",
    diameter_distribution = "Generar distribucion diametrica",
    trees_ha = "Arboles por hectarea",
    basal_area = "Area basal",
    run_stand = "Ejecutar simulacion de rodal",
    run_tree = "Ejecutar simulacion de arboles",
    run_comp = "Ejecutar compatibilidad",
    use_example = "Usar parcela de ejemplo",
    upload_csv = "Cargar CSV de arboles",
    csv_hint = "Columnas requeridas: ID, SPECIES, DBH, HT, SS, FT. Columna opcional de raleo: FT.thin, donde 1 mantiene el arbol y 0 lo extrae en la edad de raleo.",
    plot_area = "Area de parcela",
    comp_method = "Metodo de compatibilidad",
    series = "Serie de simulacion",
    stand_table = "Tabla de rodal",
    tree_list = "Lista de arboles",
    product_table = "Volumenes por producto",
    product_spec = "Especificacion de productos",
    product_spec_hint = "Editar como CSV con columnas Product, Dmin, Length. Productos por defecto: aserrable 24 cm / 3.7 m, pulpable 10 cm / 2.44 m, residual.",
    thinning = "Raleo",
    use_thinning = "Aplicar raleo",
    thinning_age = "Edad de raleo",
    thinning_ba = "Remocion de area basal",
    thinning_tree_note = "Si el CSV incluye FT.thin, se usa directamente: 1 mantiene el arbol y 0 lo extrae en la edad de raleo. Si no viene FT.thin, la app remueve arboles desde DAP menores hacia arriba hasta aproximar el porcentaje objetivo de area basal removida.",
    comp_tree_note = "La compatibilidad requiere un CSV de parcela de arboles individuales. Carga una parcela antes de ejecutar PY o PG.",
    comp_tree_required = "Carga un CSV de parcela de arboles individuales para ejecutar compatibilidad.",
    hd_used = "La altura dominante es",
    hd_required = "No fue posible calcular la altura dominante desde la parcela cargada. Revisa DAP, HT y el factor de expansion de la parcela (FT).",
    warnings = "Advertencias",
    model_warnings = "Advertencias de uso del modelo",
    no_warnings = "Sin advertencias.",
    no_model_warnings = "Las entradas estan dentro de los principales rangos practicos revisados por la app.",
    final_age_error = "La edad final debe ser mayor o igual a la edad inicial.",
    af90 = "La edad final supera 90 anos. Se recomienda limitar las estimaciones de crecimiento a rodales menores de 90 anos.",
    long_projection = "El periodo de proyeccion supera 10 anos. Interpreta los resultados con cautela como proyeccion larga.",
    calibration = "Algunas entradas de rodal estan fuera de rangos observados de validacion; interpreta los resultados como extrapolacion.",
    dbh_range = "Algunos DAP estan fuera del rango 5-90 cm usado por las clases diametricas de Nothopack.",
    no_ddist = "No hay distribucion diametrica para esta simulacion.",
    no_tree = "No hay lista de arboles para esta simulacion."
  )
)

txt$en$about_text <- "NOTHOPACK is a growth and yield simulator for second-growth RORACO forests dominated by Rauli, Roble and Coigue in southern Chile. The simulator includes inventory processing, whole-stand simulation, individual-tree simulation, stand-tree compatibility and thinning. It was developed from FONDEF D97I1065 and subsequent work by Universidad Austral de Chile, CIEP and collaborators."

tr <- function(lang, key) txt[[lang]][[key]]

load_zones <- function() {
  shp <- file.path(app_dir, "growth_zones", "zoni_Project.shp")
  if (!file.exists(shp)) return(NULL)
  sf::st_make_valid(sf::st_read(shp, quiet = TRUE))
}

detect_growth_zone <- function(lon, lat, zones) {
  if (is.null(zones) || is.na(lon) || is.na(lat)) return(NULL)
  pt <- sf::st_as_sf(data.frame(lon = lon, lat = lat),
                     coords = c("lon", "lat"), crs = 4326)
  pt <- sf::st_transform(pt, sf::st_crs(zones))
  hit <- sf::st_join(pt, zones, join = sf::st_within, left = FALSE)
  if (nrow(hit) == 0) return(NULL)
  list(zone = as.integer(hit$zone[1]), subzone = as.character(hit$Subzone[1]))
}

run_with_warnings <- function(expr) {
  warnings <- character()
  value <- withCallingHandlers(
    expr,
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  list(value = value, warnings = unique(warnings))
}

format_warnings <- function(warnings, lang, hd_value = NA_real_) {
  if (length(warnings) == 0) return(tr(lang, "no_warnings"))
  hd_message <- if (!is.na(hd_value)) {
    paste0(round(hd_value, 2), " m")
  } else {
    NA_character_
  }
  if (lang == "es") {
    warnings <- gsub(
      "Some tree heights were estimated using model fitted with data \\(across all species\\)",
      "Algunas alturas fueron estimadas con un modelo ajustado usando los datos disponibles de la parcela.",
      warnings
    )
    warnings <- gsub(
      "Verify that these are good estimates of total height\\.",
      "Verifica que esas estimaciones sean razonables para la altura total.",
      warnings
    )
    warnings <- gsub(
      "Sociological Status \\(SS\\) was completed for all \\(or some\\) trees in plot if missing\\.",
      "El estatus sociologico (SS) fue completado para todos o algunos arboles cuando estaba ausente.",
      warnings
    )
    warnings <- gsub(
      "Dominant height \\(HD\\) missing, using the one obtained from the HT tree data",
      if (!is.na(hd_message)) {
        paste0("Faltaba la altura dominante (HD); se uso la altura dominante inicial recalculada desde la parcela: ", hd_message, ".")
      } else {
        "Faltaba la altura dominante (HD); se uso la estimada desde las alturas HT de la parcela."
      },
      warnings
    )
    warnings <- gsub(
      "Initial and final age of simulations are identical \\(AD=AF\\)",
      "La edad inicial y final son identicas (AD = AF).",
      warnings
    )
  } else if (!is.na(hd_message)) {
    warnings <- gsub(
      "Dominant height \\(HD\\) missing, using the one obtained from the HT tree data",
      paste0("Dominant height (HD) was missing; the initial dominant height recalculated from the plot was used: ", hd_message, "."),
      warnings
    )
  }
  paste(warnings, collapse = "\n")
}

species_stand_table <- function(result, lang) {
  tab <- result$sp.table
  tab$Species <- if (lang == "es") {
    c("Rauli", "Roble", "Coigue", "Otras", "Total")
  } else {
    c("Rauli", "Roble", "Coigue", "Other", "Total")
  }
  tab[, c("Species", "N", "BA", "QD", "VTHA")]
}

as_total_ddist <- function(ddist) {
  if (length(ddist) == 1 && is.na(ddist)) return(data.frame())
  out <- as.data.frame(ddist[5, , , drop = FALSE][1, , ])
  out[] <- lapply(out, as.numeric)
  out
}

default_products <- function(lang = "en") {
  data.frame(
    Product = c("SL", "PW", "RES"),
    Desc = c("Saw-log", "Pulpwood", "Residual"),
    Dmin = c(24, 10, 0),
    Length = c(3.7, 2.44, 99),
    stringsAsFactors = FALSE
  )
}

product_spec_text <- function(lang = "en") {
  prod <- default_products(lang)
  prod <- prod[, c("Product", "Dmin", "Length")]
  paste(c(
    paste(names(prod), collapse = ","),
    apply(prod, 1, function(x) paste(x, collapse = ","))
  ), collapse = "\n")
}

parse_product_spec <- function(text, lang = "en") {
  if (is.null(text) || !nzchar(trimws(text))) return(default_products(lang))
  prod <- tryCatch(
    utils::read.csv(text = text, stringsAsFactors = FALSE),
    error = function(e) default_products(lang)
  )
  required <- c("Product", "Dmin", "Length")
  if (!all(required %in% names(prod))) return(default_products(lang))
  prod <- prod[, required]
  prod$Product <- trimws(as.character(prod$Product))
  prod$Dmin <- as.numeric(prod$Dmin)
  prod$Length <- as.numeric(prod$Length)
  prod <- prod[nzchar(prod$Product) & !is.na(prod$Dmin) & !is.na(prod$Length), ]
  if (nrow(prod) == 0) return(default_products(lang))
  desc_map <- c(SL = "Sawlog", PW = "Pulpwood", RES = "Residual")
  prod$Desc <- ifelse(prod$Product %in% names(desc_map), desc_map[prod$Product], prod$Product)
  prod[, c("Product", "Desc", "Dmin", "Length")]
}

add_product_volumes <- function(sim, prod.list) {
  if (is.null(sim$tree.list) || length(sim$tree.list) == 1 && is.na(sim$tree.list)) {
    sim$product.table <- data.frame()
    return(sim)
  }
  prod <- prod.list
  sim$tree.list <- VPRODmodule(
    tree.list = sim$tree.list,
    ZONE = sim$ZONE,
    prod.list = prod,
    T_model = sim$T_model %||% 2
  )
  prod_cols <- paste0("VOLP_", prod$Product)
  volumes <- vapply(prod_cols, function(col) {
    sum(sim$tree.list[[col]] * sim$tree.list$FT, na.rm = TRUE)
  }, numeric(1))
  sim$product.table <- data.frame(
    Product = prod$Product,
    Description = prod$Desc,
    Dmin_cm = prod$Dmin,
    Length_m = prod$Length,
    Volume_m3_ha = as.numeric(volumes),
    stringsAsFactors = FALSE
  )
  sim
}

tree_thinning_vector <- function(tree.list, target_ba_percent) {
  ft_keep <- rep(1, nrow(tree.list))
  if (is.null(tree.list) || nrow(tree.list) == 0 || is.na(target_ba_percent) ||
      target_ba_percent <= 0) {
    return(ft_keep)
  }
  ba <- (pi / 4) * (tree.list$DBH / 100)^2 * tree.list$FT
  target <- sum(ba, na.rm = TRUE) * target_ba_percent / 100
  ord <- order(tree.list$DBH, na.last = NA)
  removed <- 0
  for (i in ord) {
    if (removed >= target) break
    ft_keep[i] <- 0
    removed <- removed + ba[i]
  }
  ft_keep
}

resolve_tree_thinning_vector <- function(processed_tree_list, original_tree_list,
                                         target_ba_percent) {
  if ("FT.thin" %in% names(original_tree_list) &&
      any(!is.na(original_tree_list$FT.thin))) {
    ft <- original_tree_list$FT.thin
    ft[is.na(ft)] <- 1L
    return(as.integer(ft))
  }
  tree_thinning_vector(processed_tree_list, target_ba_percent)
}

dominant_height_100ha <- function(tree.list) {
  if (is.null(tree.list) || nrow(tree.list) == 0 ||
      !all(c("DBH", "HT", "FT") %in% names(tree.list))) {
    return(NA_real_)
  }
  dat <- tree.list[!is.na(tree.list$DBH) & !is.na(tree.list$HT) &
                     !is.na(tree.list$FT) & tree.list$FT > 0, ]
  if (nrow(dat) == 0) return(NA_real_)
  dat <- dat[order(dat$DBH, decreasing = TRUE), ]
  target <- 100
  used_ft <- numeric(nrow(dat))
  remaining <- target
  for (i in seq_len(nrow(dat))) {
    if (remaining <= 0) break
    used_ft[i] <- min(dat$FT[i], remaining)
    remaining <- remaining - used_ft[i]
  }
  if (sum(used_ft) == 0) return(NA_real_)
  stats::weighted.mean(dat$HT, used_ft, na.rm = TRUE)
}

read_tree_csv <- function(path) {
  dat <- read.csv(path, stringsAsFactors = FALSE)
  raw_names <- names(dat)
  names(dat) <- toupper(names(dat))
  thin_idx <- match(TRUE, tolower(raw_names) %in% c("ft.thin", "ft_thin", "ftthin"))
  if (!is.na(thin_idx)) {
    names(dat)[thin_idx] <- "FT.thin"
  }
  required <- c("ID", "SPECIES", "DBH", "HT", "SS", "FT")
  missing <- setdiff(required, names(dat))
  if (length(missing) > 0) {
    stop(paste("Missing columns:", paste(missing, collapse = ", ")), call. = FALSE)
  }
  keep <- required
  if ("FT.thin" %in% names(dat)) {
    dat$FT.thin <- as.integer(dat$FT.thin)
    dat$FT.thin[!dat$FT.thin %in% c(0L, 1L)] <- NA_integer_
    keep <- c(keep, "FT.thin")
  }
  dat[, keep]
}

reference_cities <- data.frame(
  city = c("Concepcion", "Temuco", "Valdivia", "Osorno", "Puerto Montt", "Coyhaique"),
  lon = c(-73.05, -72.59, -73.25, -73.13, -72.94, -72.07),
  lat = c(-36.83, -38.74, -39.82, -40.57, -41.47, -45.57),
  stringsAsFactors = FALSE
)

variable_dictionary <- function(lang) {
  variable <- c("ZONE", "Subzone", "AD", "AF", "AGE", "HD", "SI", "DOM.SP",
                "NHA", "QD", "BA", "NHAN", "NHA99", "BAN",
                "BA99", "PBAN", "PNHAN", "SDIP", "VTOT", "SPECIES",
                "DBH", "HT", "SS", "FT", "DBH0", "VIND", "VTHA",
                "DDist", "VOLP_SL", "VOLP_PW", "VOLP_RES",
                "ATHIN", "BARp", "QD_ba", "FT.thin")
  units <- c("-", "-", "years", "years", "years", "m", "m", "-",
             "trees/ha", "cm", "m<sup>2</sup>/ha",
             "trees/ha", "trees/ha", "m<sup>2</sup>/ha", "m<sup>2</sup>/ha",
             "0-1", "0-1", "%", "m<sup>3</sup>/ha", "-",
             "cm", "m", "1-4", "trees/ha", "cm", "m<sup>3</sup>/tree",
             "m<sup>3</sup>/ha", "-", "m<sup>3</sup>/tree",
             "m<sup>3</sup>/tree", "m<sup>3</sup>/tree",
             "years", "%", "-", "0/1")
  if (lang == "es") {
    units[3:5] <- "anos"
    units[32] <- "anos"
    units[9] <- units[12] <- units[13] <- units[24] <- "arboles/ha"
    units[26] <- "m<sup>3</sup>/arbol"
    meaning <- c("Zona de crecimiento", "Subzona de crecimiento",
                 "Edad inicial", "Edad final",
                 "Edad", "Altura dominante", "Indice de sitio",
                 "Especie dominante", "Arboles por hectarea",
                 "Diametro cuadratico", "Area basal total",
                 "Arboles Nothofagus por hectarea",
                 "Arboles de otras especies por hectarea",
                 "Area basal de Nothofagus", "Area basal de otras especies",
                 "Proporcion de area basal en Nothofagus",
                 "Proporcion de arboles Nothofagus",
                 "Porcentaje del indice de densidad del rodal",
                 "Volumen total", "Codigo de especie",
                 "Diametro a la altura del pecho", "Altura total",
                 "Estatus sociologico", "Factor de expansion",
                 "DAP inicial de referencia", "Volumen individual",
                 "Volumen por hectarea", "Distribucion diametrica",
                 "Volumen individual aserrable",
                 "Volumen individual pulpable",
                 "Volumen individual residual",
                 "Edad en que se aplica el raleo",
                 "Porcentaje de area basal removida en raleo de rodal",
                 "Relacion de diametro cuadratico antes/despues del raleo",
                 "Decision de raleo por arbol: 1 queda, 0 se extrae")
  } else {
    meaning <- c("Growth zone", "Growth subzone",
                 "Initial age", "Final age",
                 "Age", "Dominant height", "Site index",
                 "Dominant species", "Trees per hectare",
                 "Quadratic diameter", "Total basal area",
                 "Nothofagus trees per hectare",
                 "Other species trees per hectare", "Nothofagus basal area",
                 "Other species basal area",
                 "Proportion of basal area in Nothofagus",
                 "Proportion of Nothofagus trees",
                 "Stand density index percentage", "Total volume",
                 "Species code", "Diameter at breast height", "Total height",
                 "Sociological status", "Expansion factor",
                 "Initial reference DBH", "Individual tree volume",
                 "Volume per hectare", "Diameter distribution",
                 "Individual saw-log volume",
                 "Individual pulpwood volume",
                 "Individual residual volume",
                 "Age at which thinning is applied",
                 "Percentage of basal area removed in stand thinning",
                 "Quadratic diameter ratio before/after thinning",
                 "Tree thinning decision: 1 remains, 0 is removed")
  }
  data.frame(Variable = variable, Meaning = meaning, Units = units,
             stringsAsFactors = FALSE)
}

dictionary_ui <- function(lang) {
  d <- variable_dictionary(lang)
  tags$table(
    class = "dict-table",
    tags$thead(tags$tr(
      tags$th("Variable"),
      tags$th(if (lang == "es") "Significado" else "Meaning"),
      tags$th(if (lang == "es") "Unidad" else "Unit")
    )),
    tags$tbody(lapply(seq_len(nrow(d)), function(i) {
      tags$tr(tags$td(d$Variable[i]), tags$td(d$Meaning[i]),
              tags$td(HTML(d$Units[i])))
    }))
  )
}

stand_cautions <- function(lang, ad, af, hd, n, ba) {
  msg <- character()
  if (!is.na(af) && af > 90) msg <- c(msg, paste0(tr(lang, "af90"), " AF = ", af, "."))
  if (!is.na(ad) && !is.na(af) && (af - ad) > 10) {
    msg <- c(msg, paste0(tr(lang, "long_projection"), " AF - AD = ", af - ad, "."))
  }
  total_n <- sum(n, na.rm = TRUE)
  total_ba <- sum(ba, na.rm = TRUE)
  qd <- NA_real_
  if (total_n > 0 && total_ba > 0) {
    qd <- sqrt((total_ba / total_n) / (pi / 4) * 10000)
  }
  outside <- character()
  if (!is.na(ad) && (ad < 25 || ad > 51)) outside <- c(outside, paste0("AD = ", ad, " (25-51)"))
  if (!is.na(hd) && (hd < 20.8 || hd > 51.6)) outside <- c(outside, paste0("HD = ", round(hd, 2), " (20.8-51.6 m)"))
  if (total_n < 60 || total_n > 3560) outside <- c(outside, paste0("NHA = ", round(total_n, 1), " (60-3560 trees/ha)"))
  if (total_ba < 2.7 || total_ba > 68.8) outside <- c(outside, paste0("BA = ", round(total_ba, 2), " (2.7-68.8 m2/ha)"))
  if (!is.na(qd) && (qd < 10.9 || qd > 43.1)) outside <- c(outside, paste0("QD = ", round(qd, 2), " (10.9-43.1 cm)"))
  if (length(outside) > 0) msg <- c(msg, paste0(tr(lang, "calibration"), " ", paste(outside, collapse = "; "), "."))
  unique(msg)
}

tree_cautions <- function(lang, ad, af, tree_data) {
  msg <- character()
  if (!is.na(af) && af > 90) msg <- c(msg, paste0(tr(lang, "af90"), " AF = ", af, "."))
  if (!is.na(ad) && !is.na(af) && (af - ad) > 10) {
    msg <- c(msg, paste0(tr(lang, "long_projection"), " AF - AD = ", af - ad, "."))
  }
  if (!is.null(tree_data) &&
      any(tree_data$DBH <= 5 | tree_data$DBH > 90, na.rm = TRUE)) {
    range_dbh <- range(tree_data$DBH, na.rm = TRUE)
    msg <- c(msg, paste0(tr(lang, "dbh_range"), " DBH min-max = ",
                         round(range_dbh[1], 2), "-", round(range_dbh[2], 2), " cm."))
  }
  unique(msg)
}

zone_badge <- function(zone, subzone, lang) {
  sub <- if (!is.null(subzone) && !is.na(subzone)) {
    paste0(" | ", tr(lang, "detected_subzone"), ": ", subzone)
  } else {
    ""
  }
  div(
    class = "zone-badge",
    strong(tr(lang, "selected_zone")),
    br(),
    paste0(tr(lang, "growth_zone"), ": ", zone, sub)
  )
}

plot_simulation_matrix <- function(data_sim, lang) {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par), add = TRUE)
  par(mfrow = c(1, 3), mar = c(4.2, 4.2, 2.2, 1), oma = c(0, 0, 0, 0))

  xlab <- if (lang == "es") "Edad" else "Age"
  metrics <- list(
    NHA = list(y = data_sim$NHA, ylab = if (lang == "es") "NHA (arboles/ha)" else "NHA (trees/ha)", col = "#2f6f4e"),
    BA = list(y = data_sim$BA, ylab = expression(BA~(m^2/ha)), col = "#507c92"),
    VTOT = list(y = data_sim$VTOT, ylab = expression(VTOT~(m^3/ha)), col = "#8a6f2a")
  )

  for (nm in names(metrics)) {
    m <- metrics[[nm]]
    plot(data_sim$AGE, m$y, type = "b", pch = 19, col = m$col,
         xlab = xlab, ylab = m$ylab, main = nm)
    grid(col = "#d8ddd7")
  }
}

write_result_csv <- function(result, file) {
  utils::write.csv(result$value$data.sim, file, row.names = FALSE)
}

write_stand_zip <- function(result, file, lang) {
  tmpdir <- tempfile("nothopack_stand_")
  dir.create(tmpdir)
  on.exit(unlink(tmpdir, recursive = TRUE), add = TRUE)

  sim_file <- file.path(tmpdir, "stand_simulation_series.csv")
  table_file <- file.path(tmpdir, "stand_table_by_species.csv")
  utils::write.csv(result$value$data.sim, sim_file, row.names = FALSE)
  utils::write.csv(species_stand_table(result$value, lang), table_file, row.names = FALSE)

  files <- c(sim_file, table_file)
  if (isTRUE(result$value$ddiam) && "DDist" %in% names(result$value)) {
    ddist <- as_total_ddist(result$value$DDist)
    if (nrow(ddist) > 0) {
      ddist_file <- file.path(tmpdir, "stand_generated_diameter_distribution.csv")
      utils::write.csv(ddist, ddist_file, row.names = FALSE)
      files <- c(files, ddist_file)
    }
  }

  oldwd <- getwd()
  on.exit(setwd(oldwd), add = TRUE)
  setwd(tmpdir)
  utils::zip(zipfile = file, files = basename(files), flags = "-q")
}

write_tree_zip <- function(result, file, lang) {
  tmpdir <- tempfile("nothopack_tree_")
  dir.create(tmpdir)
  on.exit(unlink(tmpdir, recursive = TRUE), add = TRUE)

  sim_file <- file.path(tmpdir, "tree_simulation_series.csv")
  table_file <- file.path(tmpdir, "tree_stand_table_by_species.csv")
  tree_file <- file.path(tmpdir, "tree_projected_list.csv")
  product_file <- file.path(tmpdir, "tree_product_volumes.csv")
  utils::write.csv(result$value$data.sim, sim_file, row.names = FALSE)
  utils::write.csv(species_stand_table(result$value, lang), table_file, row.names = FALSE)
  utils::write.csv(result$value$tree.list, tree_file, row.names = FALSE)
  utils::write.csv(result$value$product.table, product_file, row.names = FALSE)

  oldwd <- getwd()
  on.exit(setwd(oldwd), add = TRUE)
  setwd(tmpdir)
  utils::zip(zipfile = file, files = basename(c(sim_file, table_file, tree_file, product_file)), flags = "-q")
}

write_comp_zip <- function(result, file) {
  tmpdir <- tempfile("nothopack_comp_")
  dir.create(tmpdir)
  on.exit(unlink(tmpdir, recursive = TRUE), add = TRUE)

  sim_file <- file.path(tmpdir, "compatibility_simulation_series.csv")
  table_file <- file.path(tmpdir, "compatibility_stand_table_by_species.csv")
  tree_file <- file.path(tmpdir, "compatibility_projected_tree_list.csv")
  product_file <- file.path(tmpdir, "compatibility_product_volumes.csv")
  utils::write.csv(result$value$comp$data.sim, sim_file, row.names = FALSE)
  utils::write.csv(result$value$comp$sp.table, table_file, row.names = FALSE)
  utils::write.csv(result$value$comp$tree.list, tree_file, row.names = FALSE)
  utils::write.csv(result$value$comp$product.table, product_file, row.names = FALSE)

  oldwd <- getwd()
  on.exit(setwd(oldwd), add = TRUE)
  setwd(tmpdir)
  utils::zip(zipfile = file, files = basename(c(sim_file, table_file, tree_file, product_file)), flags = "-q")
}

write_result_png <- function(result, file, lang) {
  grDevices::png(file, width = 1800, height = 600, res = 150)
  on.exit(grDevices::dev.off(), add = TRUE)
  plot_simulation_matrix(result$value$data.sim, lang)
}

plot_compatibility_matrix <- function(comp_value, lang) {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par), add = TRUE)
  par(mfrow = c(1, 3), mar = c(4.2, 4.2, 2.2, 1), oma = c(0, 0, 0, 0))

  series <- list(
    Stand = comp_value$stand$data.sim,
    Tree = comp_value$tree$data.sim
  )
  comp_series <- comp_value$comp$data.sim
  if (nrow(comp_series) == 1) {
    comp_series$AGE <- max(comp_value$stand$data.sim$AGE, na.rm = TRUE)
    initial <- comp_value$tree$data.sim[1, names(comp_series), drop = FALSE]
    comp_series <- rbind(initial, comp_series)
  }
  series$Compatibility <- comp_series
  labels <- if (lang == "es") c("Rodal", "Arbol individual", "Compatibilidad") else names(series)
  cols <- c("#2f6f4e", "#507c92", "#8a6f2a")
  pchs <- c(19, 17, 15)
  xlab <- if (lang == "es") "Edad" else "Age"
  metrics <- list(
    NHA = list(col = "NHA", ylab = if (lang == "es") "NHA (arboles/ha)" else "NHA (trees/ha)"),
    BA = list(col = "BA", ylab = expression(BA~(m^2/ha))),
    VTOT = list(col = "VTOT", ylab = expression(VTOT~(m^3/ha)))
  )

  for (nm in names(metrics)) {
    yvals <- unlist(lapply(series, function(x) x[[metrics[[nm]]$col]]))
    xvals <- unlist(lapply(series, function(x) x$AGE))
    plot(range(xvals, na.rm = TRUE), range(yvals, na.rm = TRUE), type = "n",
         xlab = xlab, ylab = metrics[[nm]]$ylab, main = nm)
    grid(col = "#d8ddd7")
    for (i in seq_along(series)) {
      lines(series[[i]]$AGE, series[[i]][[metrics[[nm]]$col]], type = "b",
            pch = pchs[i], col = cols[i], lwd = 2)
    }
    if (nm == "NHA") {
      legend("topright", legend = labels, col = cols, pch = pchs, lwd = 2,
             bty = "n", cex = 0.8)
    }
  }
}

about_ui <- function(lang) {
  feature_items <- if (lang == "es") {
    c("Procesamiento de inventarios de rodal y parcelas con arboles individuales",
      "Simulacion a nivel de rodal",
      "Simulacion de arboles individuales",
      "Compatibilidad entre modelos de rodal y arbol",
      "Raleo y actualizacion de inventarios",
      "Advertencias de extrapolacion y rangos de uso")
  } else {
    c("Inventory processing for stand and individual-tree plot data",
      "Whole-stand simulation",
      "Individual-tree simulation",
      "Compatibility between stand and tree models",
      "Thinning and inventory updating",
      "Extrapolation and model-use warnings")
  }

  use_items <- if (lang == "es") {
    c("Selecciona el idioma y define la zona de crecimiento en la pestana Ubicacion, usando coordenadas o seleccion manual.",
      "Ejecuta la simulacion de rodal cuando solo tengas informacion agregada por especie.",
      "Ejecuta la simulacion de arboles individuales cuando tengas una lista con ID, SPECIES, DBH, HT, SS y FT.",
      "Usa Compatibilidad para comparar PY y PG, que ajustan las predicciones de arboles a las proyecciones de rodal.",
      "Revisa advertencias de uso del modelo y descarga resultados como CSV o PNG desde cada pestana.")
  } else {
    c("Choose the language and define the growth zone in the Location tab using coordinates or manual selection.",
      "Run the stand simulation when only species-level stand summaries are available.",
      "Run the individual-tree simulation when a tree list with ID, SPECIES, DBH, HT, SS and FT is available.",
      "Use Compatibility to compare PY and PG, which adjust tree-level predictions to stand-level projections.",
      "Review model-use warnings and download results as CSV or PNG from each simulation tab.")
  }

  publication_items <- list(
    list(
      label = "Gezan, S. y P. Moreno. 1999. Establecimiento y medicion de una red de parcelas permanentes para Renovales de Roble (Nothofagus obliqua), Rauli (Nothofagus alpina) y Coihue (Nothofagus dombeyi). Revista Bosque Nativo, 22: 9-11.",
      href = NA_character_
    ),
    list(
      label = "Moreno P. 2001. Proposicion preliminar de curvas de indice de sitio para renovales de rauli. Tesis Ingeniero Forestal. Universidad de Chile, Chile.",
      href = NA_character_
    ),
    list(
      label = "Gezan, S., Moreno P. y A. Ortega. 2009. Modelos fustales para renovales de roble, rauli y coigue en Chile. Bosque 30(2): 61-69.",
      href = "https://doi.org/10.4067/S0717-92002009000200001"
    ),
    list(
      label = "Moreno P.C., Palmas S., Escobedo F.J., Cropper W.P. y Gezan S.A. 2017. Individual-Tree Diameter Growth Models for Mixed Nothofagus Second Growth Forests in Southern Chile. Forests 8: 506.",
      href = "https://doi.org/10.3390/f8120506"
    ),
    list(
      label = "Palmas S., Moreno P.C., Cropper W.P., Ortega A. y Gezan S.A. 2020. Stand-Level Components of a Growth and Yield Model for Nothofagus Mixed Forests from Southern Chile. Forests 11: 810.",
      href = "https://doi.org/10.3390/f11080810"
    ),
    list(
      label = "Gezan S.A., Moreno P.C., Palmas S. y A. Ortega. 2021. NOTHOPACK: A Growth and Yield Simulator for Nothofagus Second Growth Forests. Version 1.0. Universidad Austral de Chile, Valdivia, Chile.",
      href = "https://github.com/sgezan"
    ),
    list(
      label = "Moreno-Meynard P., Palmas S. y Gezan S.A. 2021. Prediction Comparison of Stand Parameters and Two Ecosystem Services through New Growth and Yield Model System for Mixed Nothofagus Forests in Southern Chile. Forests 12: 1236.",
      href = "https://doi.org/10.3390/f12091236"
    )
  )
  div(
    class = "about-grid",
    div(
      class = "panel-card",
      h3(tr(lang, "about")),
      p(tr(lang, "about_text")),
      h4(tr(lang, "how_to_use")),
      tags$ol(lapply(use_items, tags$li)),
      h4(tr(lang, "authors")),
      tags$ul(
        tags$li("Salvador A. Gezan"),
        tags$li("Paulo Moreno Meynard"),
        tags$li("Sebastian Palmas"),
        tags$li("Alicia Ortega")
      ),
      h4(tr(lang, "institutions")),
      tags$ul(
        tags$li("Universidad Austral de Chile"),
        tags$li("Centro de Investigacion en Ecosistemas de la Patagonia (CIEP)"),
        tags$li("VSN International")
      ),
      h4(tr(lang, "features")),
      tags$ul(lapply(feature_items, tags$li))
    ),
    div(
      class = "panel-card logo-panel",
      img(src = "ciep_logo.png", class = "logo-img", alt = "CIEP"),
      img(src = "uach_logo.png", class = "logo-img logo-img-small", alt = "Universidad Austral de Chile"),
      h4(tr(lang, "publications")),
      tags$ul(class = "pub-list", lapply(publication_items, function(x) {
        label <- if (is.na(x$href)) x$label else paste(x$label, x$href)
        tags$li(label)
      }))
    )
  )
}

ui <- fluidPage(
  tags$head(tags$style(HTML("
    body { background: #f6f7f4; color: #1f2823; }
    .container-fluid { max-width: 1220px; }
    .title-row { display: flex; justify-content: space-between; gap: 16px; align-items: center; margin-top: 16px; margin-bottom: 10px; }
    .subtitle { color: #59645d; margin-top: -6px; margin-bottom: 12px; }
    .panel-card { background: #ffffff; border: 1px solid #d8ddd7; border-radius: 6px; padding: 14px; margin-bottom: 12px; }
    .nav-tabs { margin-bottom: 14px; }
    .btn-primary { background-color: #2f6f4e; border-color: #2f6f4e; }
    table { font-size: 13px; }
    pre { background: #ffffff; border-color: #d8ddd7; }
    .caution { background: #fff8e5; border-left: 4px solid #c28300; padding: 10px 12px; margin: 8px 0 14px 0; }
    .okbox { background: #edf7ef; border-left: 4px solid #2f6f4e; padding: 10px 12px; margin: 8px 0 14px 0; }
    .small-note { color: #5b665f; font-size: 12px; }
    .zone-badge { background: #edf7ef; border: 1px solid #bed6c4; border-radius: 6px; padding: 10px 12px; margin-bottom: 12px; }
    .download-row { display: flex; gap: 8px; flex-wrap: wrap; margin: 8px 0 12px 0; }
    .about-grid { display: grid; grid-template-columns: minmax(0, 2fr) minmax(220px, 1fr); gap: 16px; }
    .logo-panel { display: flex; flex-direction: column; gap: 20px; align-items: center; justify-content: flex-start; }
    .logo-img { max-width: 240px; width: 100%; height: auto; }
    .logo-img-small { max-width: 150px; }
    .pub-list { align-self: stretch; padding-left: 18px; }
    .pub-list li { margin-bottom: 8px; }
    .dict-table { width: 100%; border-collapse: collapse; background: #fff; }
    .dict-table th, .dict-table td { border: 1px solid #d8ddd7; padding: 6px 8px; vertical-align: top; }
    .dict-table th { background: #eef1ec; }
  "))),
  div(
    class = "title-row",
    div(h2(textOutput("app_title", inline = TRUE)),
        div(class = "subtitle", textOutput("app_subtitle", inline = TRUE))),
    div(style = "min-width: 220px;",
        selectInput("lang", "Language / Idioma",
                    choices = c("English" = "en", "Espanol" = "es"),
                    selected = "en"))
  ),
  tabsetPanel(
    tabPanel(title = textOutput("tab_about", inline = TRUE),
      uiOutput("about_panel")
    ),
    tabPanel(title = textOutput("tab_location", inline = TRUE),
      sidebarLayout(
        sidebarPanel(width = 4,
          div(class = "panel-card",
            radioButtons("zone_mode", NULL,
                         choices = c("Estimate from coordinates" = "coords",
                                     "Select manually" = "manual"),
                         selected = "coords"),
            numericInput("lon", "Longitude", -72.5, min = -180, max = 180,
                         step = 0.0001),
            numericInput("lat", "Latitude", -39.8, min = -90, max = 90,
                         step = 0.0001),
            selectInput("manual_zone", "Growth zone",
                        choices = c("1", "2", "3", "4"), selected = "1",
                        selectize = FALSE),
            actionButton("apply_zone", "Use detected zone",
                         class = "btn-primary")
          )
        ),
        mainPanel(width = 8,
          div(class = "panel-card", strong(textOutput("location_status")),
              br(), span(class = "small-note", textOutput("map_hint"))),
          plotOutput("zone_map", height = 520, click = "zone_map_click")
        )
      )
    ),
    tabPanel(title = textOutput("tab_stand", inline = TRUE),
      sidebarLayout(
        sidebarPanel(width = 4,
          div(class = "panel-card",
            uiOutput("selected_zone_stand"),
            numericInput("stand_ad", "Initial age", 28, min = 1,
                         step = 1),
            numericInput("stand_af", "Final age", 40, min = 1,
                         step = 1),
            numericInput("stand_hd", "Dominant height (m)", 18.5, min = 0,
                         step = 0.1),
            checkboxInput("stand_ddiam", "Generate diameter distribution",
                          FALSE),
            h4(textOutput("stand_trees_ha", inline = TRUE)),
            numericInput("stand_n1", "Rauli", 464, min = 0, step = 1),
            numericInput("stand_n2", "Roble", 23, min = 0, step = 1),
            numericInput("stand_n3", "Coigue", 16, min = 0, step = 1),
            numericInput("stand_n4", "Other", 48, min = 0, step = 1),
            h4(HTML("Basal area (m<sup>2</sup>/ha)")),
            numericInput("stand_ba1", "Rauli", 36.5, min = 0, step = 0.1),
            numericInput("stand_ba2", "Roble", 2.8, min = 0, step = 0.1),
            numericInput("stand_ba3", "Coigue", 1.6, min = 0, step = 0.1),
            numericInput("stand_ba4", "Other", 2.4, min = 0, step = 0.1),
            h4(textOutput("stand_thinning_title", inline = TRUE)),
            checkboxInput("stand_use_thinning", "Apply thinning", FALSE),
            numericInput("stand_athin", "Thinning age", 30, min = 1, step = 1),
            numericInput("stand_barp", "Basal area removal (%)", 10,
                         min = 0, max = 90, step = 1),
            actionButton("run_stand", "Run stand simulation",
                         class = "btn-primary")
          )
        ),
        mainPanel(width = 8,
          uiOutput("stand_caution"),
          h4(textOutput("stand_series_title", inline = TRUE)),
          plotOutput("stand_plot", height = 300),
          div(class = "download-row",
              downloadButton("download_stand_csv", "ZIP"),
              downloadButton("download_stand_png", "PNG")),
          tableOutput("stand_series"),
          h4(textOutput("stand_table_title", inline = TRUE)),
          tableOutput("stand_table"),
          h4(textOutput("stand_warnings_title", inline = TRUE)),
          verbatimTextOutput("stand_warnings")
        )
      )
    ),
    tabPanel(title = textOutput("tab_tree", inline = TRUE),
      sidebarLayout(
        sidebarPanel(width = 4,
          div(class = "panel-card",
            uiOutput("selected_zone_tree"),
            numericInput("tree_ad", "Initial age", 28, min = 1,
                         step = 1),
            numericInput("tree_af", "Final age", 33, min = 1,
                         step = 1),
            numericInput("tree_area", "Plot area (m2)", 500, min = 1,
                         step = 10),
            uiOutput("tree_example_control"),
            fileInput("tree_file", "Upload tree-list CSV", accept = ".csv"),
            span(class = "small-note", textOutput("csv_hint")),
            h4(textOutput("tree_product_spec_title", inline = TRUE)),
            span(class = "small-note", textOutput("product_spec_hint")),
            textAreaInput("tree_product_spec", NULL,
                          value = product_spec_text("en"),
                          rows = 5, width = "100%"),
            h4(textOutput("tree_thinning_title", inline = TRUE)),
            checkboxInput("tree_use_thinning", "Apply thinning", FALSE),
            numericInput("tree_athin", "Thinning age", 30, min = 1, step = 1),
            numericInput("tree_barp", "Basal area removal (%)", 10,
                         min = 0, max = 90, step = 1),
            span(class = "small-note", textOutput("tree_thinning_note")),
            br(), br(),
            actionButton("run_tree", "Run tree simulation",
                         class = "btn-primary")
          )
        ),
        mainPanel(width = 8,
          uiOutput("tree_caution"),
          h4(textOutput("tree_series_title", inline = TRUE)),
          plotOutput("tree_plot", height = 300),
          div(class = "download-row",
              downloadButton("download_tree_csv", "ZIP"),
              downloadButton("download_tree_png", "PNG")),
          tableOutput("tree_series"),
          h4(textOutput("tree_stand_table_title", inline = TRUE)),
          tableOutput("tree_stand_table"),
          h4(textOutput("tree_list_title", inline = TRUE)),
          tableOutput("tree_list"),
          h4(textOutput("tree_product_title", inline = TRUE)),
          tableOutput("tree_product_table"),
          h4(textOutput("tree_warnings_title", inline = TRUE)),
          verbatimTextOutput("tree_warnings")
        )
      )
    ),
    tabPanel(title = textOutput("tab_comp", inline = TRUE),
      sidebarLayout(
        sidebarPanel(width = 4,
          div(class = "panel-card",
            uiOutput("selected_zone_comp"),
            numericInput("comp_ad", "Initial age", 28, min = 1,
                         step = 1),
            numericInput("comp_af", "Final age", 45, min = 1,
                         step = 1),
            numericInput("comp_area", "Plot area (m2)", 500, min = 1,
                         step = 10),
            fileInput("comp_file", "Upload tree-list CSV", accept = ".csv"),
            span(class = "small-note", textOutput("comp_csv_hint")),
            span(class = "small-note", textOutput("comp_tree_note")),
            radioButtons("comp_type", "Compatibility method", c("PY", "PG"),
                         selected = "PY", inline = TRUE),
            h4(textOutput("comp_product_spec_title", inline = TRUE)),
            span(class = "small-note", textOutput("product_spec_hint_comp")),
            textAreaInput("comp_product_spec", NULL,
                          value = product_spec_text("en"),
                          rows = 5, width = "100%"),
            actionButton("run_comp", "Run compatibility",
                         class = "btn-primary")
          )
        ),
        mainPanel(width = 8,
          div(class = "panel-card", h4(textOutput("compat_info_title", inline = TRUE)), textOutput("compat_text")),
          uiOutput("comp_caution"),
          plotOutput("comp_plot", height = 300),
          div(class = "download-row",
              downloadButton("download_comp_csv", "ZIP"),
              downloadButton("download_comp_png", "PNG")),
          h4(textOutput("comp_tree_title", inline = TRUE)),
          tableOutput("comp_tree_table"),
          h4(textOutput("comp_stand_title", inline = TRUE)),
          tableOutput("comp_stand_table"),
          h4(textOutput("comp_result_title", inline = TRUE)),
          div(class = "small-note", textOutput("comp_hd_used")),
          tableOutput("comp_result_table"),
          h4(textOutput("comp_product_title", inline = TRUE)),
          tableOutput("comp_product_table"),
          h4(textOutput("comp_warnings_title", inline = TRUE)),
          verbatimTextOutput("comp_warnings")
        )
      )
    ),
    tabPanel(title = textOutput("tab_dictionary", inline = TRUE),
      div(class = "panel-card", uiOutput("dictionary_table"))
    )
  )
)

server <- function(input, output, session) {
  zones <- load_zones()
  active_zone <- reactiveVal(1L)
  active_subzone <- reactiveVal(NA_character_)
  lang <- reactive(input$lang %||% "en")
  t <- function(key) tr(lang(), key)

  output$app_title <- renderText(t("app_title"))
  output$app_subtitle <- renderText(t("app_subtitle"))
  output$tab_about <- renderText(t("about"))
  output$tab_location <- renderText(t("location"))
  output$tab_stand <- renderText(t("stand"))
  output$tab_tree <- renderText(t("tree"))
  output$tab_comp <- renderText(t("compatibility"))
  output$tab_dictionary <- renderText(t("dictionary"))
  output$stand_trees_ha <- renderText(t("trees_ha"))
  output$tree_example_control <- renderUI({
    if (is.null(input$tree_file)) {
      checkboxInput("tree_use_example", t("use_example"), TRUE)
    } else {
      tag <- checkboxInput("tree_use_example", t("use_example"), FALSE)
      tag$children[[1]]$attribs$disabled <- "disabled"
      tag
    }
  })
  output$csv_hint <- renderText(t("csv_hint"))
  output$comp_csv_hint <- renderText(t("csv_hint"))
  output$product_spec_hint <- renderText(t("product_spec_hint"))
  output$product_spec_hint_comp <- renderText(t("product_spec_hint"))
  output$tree_thinning_note <- renderText(t("thinning_tree_note"))
  output$comp_tree_note <- renderText(t("comp_tree_note"))
  output$map_hint <- renderText(t("map_hint"))
  output$about_panel <- renderUI(about_ui(lang()))
  output$compat_info_title <- renderText(t("compat_info"))
  output$compat_text <- renderText(t("compat_text"))

  observe({
    l <- lang()
    updateRadioButtons(
      session, "zone_mode",
      choices = setNames(c("coords", "manual"),
                         c(tr(l, "estimate_zone"), tr(l, "manual_zone")))
    )
    updateNumericInput(session, "lon", label = tr(l, "longitude"))
    updateNumericInput(session, "lat", label = tr(l, "latitude"))
    updateSelectInput(session, "manual_zone", label = tr(l, "growth_zone"),
                      choices = c("1", "2", "3", "4"))
    updateActionButton(session, "apply_zone", label = tr(l, "use_zone"))
    updateNumericInput(session, "stand_ad", label = tr(l, "initial_age"))
    updateNumericInput(session, "stand_af", label = tr(l, "final_age"))
    updateNumericInput(session, "stand_hd",
                       label = paste0(tr(l, "dominant_height"), " (m)"))
    updateCheckboxInput(session, "stand_ddiam",
                         label = tr(l, "diameter_distribution"))
    updateCheckboxInput(session, "stand_use_thinning", label = tr(l, "use_thinning"))
    updateNumericInput(session, "stand_athin", label = tr(l, "thinning_age"))
    updateNumericInput(session, "stand_barp",
                       label = paste0(tr(l, "thinning_ba"), " (%)"))
    updateActionButton(session, "run_stand", label = tr(l, "run_stand"))
    updateNumericInput(session, "tree_ad", label = tr(l, "initial_age"))
    updateNumericInput(session, "tree_af", label = tr(l, "final_age"))
    updateNumericInput(session, "tree_area",
                       label = paste0(tr(l, "plot_area"), " (m2)"))
    updateCheckboxInput(session, "tree_use_example",
                         label = tr(l, "use_example"))
    updateActionButton(session, "run_tree", label = tr(l, "run_tree"))
    updateTextAreaInput(session, "tree_product_spec",
                        label = NULL)
    updateCheckboxInput(session, "tree_use_thinning", label = tr(l, "use_thinning"))
    updateNumericInput(session, "tree_athin", label = tr(l, "thinning_age"))
    updateNumericInput(session, "tree_barp",
                       label = paste0(tr(l, "thinning_ba"), " (%)"))
    updateNumericInput(session, "comp_ad", label = tr(l, "initial_age"))
    updateNumericInput(session, "comp_af", label = tr(l, "final_age"))
    updateNumericInput(session, "comp_area",
                       label = paste0(tr(l, "plot_area"), " (m2)"))
    updateRadioButtons(session, "comp_type", label = tr(l, "comp_method"))
    updateTextAreaInput(session, "comp_product_spec",
                        label = NULL)
    updateActionButton(session, "run_comp", label = tr(l, "run_comp"))
  })

  observeEvent(input$zone_map_click, {
    updateNumericInput(session, "lon", value = round(input$zone_map_click$x, 6))
    updateNumericInput(session, "lat", value = round(input$zone_map_click$y, 6))
  })

  observeEvent(input$tree_file, {
    updateCheckboxInput(session, "tree_use_example", value = FALSE)
  })

  zone_detection <- reactive({
    if (identical(input$zone_mode, "manual")) {
      return(list(zone = input$manual_zone, subzone = NA_character_))
    }
    detect_growth_zone(input$lon, input$lat, zones)
  })

  observeEvent(input$apply_zone, {
    z <- zone_detection()
    if (!is.null(z) && !is.na(z$zone)) {
      active_zone(as.integer(z$zone))
      active_subzone(z$subzone)
    }
  })

  output$selected_zone_stand <- renderUI(zone_badge(active_zone(), active_subzone(), lang()))
  output$selected_zone_tree <- renderUI(zone_badge(active_zone(), active_subzone(), lang()))
  output$selected_zone_comp <- renderUI(zone_badge(active_zone(), active_subzone(), lang()))

  output$location_status <- renderText({
    z <- zone_detection()
    if (is.null(z)) return(t("outside_zone"))
    subzone <- if (!is.na(z$subzone)) {
      paste("-", t("detected_subzone"), z$subzone)
    } else {
      ""
    }
    paste(t("detected_zone"), z$zone, subzone)
  })

  output$zone_map <- renderPlot({
    if (is.null(zones)) {
      plot.new()
      text(0.5, 0.5, "Growth-zone shapefile not found")
      return()
    }
    z <- zone_detection()
    bbox <- sf::st_bbox(zones)
    xlim <- c(bbox["xmin"] - 0.4, bbox["xmax"] + 0.4)
    ylim <- c(bbox["ymin"] - 0.4, bbox["ymax"] + 0.4)
    plot.new()
    plot.window(xlim = xlim, ylim = ylim, asp = 1)
    rect(xlim[1], ylim[1], xlim[2], ylim[2], col = "#eef4f6", border = NA)
    if (requireNamespace("maps", quietly = TRUE)) {
      maps::map("world", regions = c("Chile", "Argentina"),
                xlim = xlim, ylim = ylim, add = TRUE,
                col = "#b2b9b1", fill = TRUE, bg = NA)
      maps::map("world", regions = c("Chile", "Argentina"),
                xlim = xlim, ylim = ylim, add = TRUE,
                col = "#7d887f", fill = FALSE)
    }
    plot(sf::st_geometry(zones), col = "#dfe8d8cc", border = "#5f6f63",
         lwd = 1, add = TRUE)
    axis(1)
    axis(2)
    box()
    title(xlab = "Longitude", ylab = "Latitude")
    cent <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(zones)))
    text(cent, labels = paste0("Z", zones$zone), cex = 0.8, col = "#1f2823")
    city_in <- reference_cities$lon >= xlim[1] & reference_cities$lon <= xlim[2] &
      reference_cities$lat >= ylim[1] & reference_cities$lat <= ylim[2]
    points(reference_cities$lon[city_in], reference_cities$lat[city_in],
           pch = 21, bg = "#ffffff", col = "#3e4a43", cex = 0.8)
    text(reference_cities$lon[city_in], reference_cities$lat[city_in],
         labels = reference_cities$city[city_in], pos = 4, cex = 0.7,
         col = "#3e4a43")
    if (!is.null(z) && !is.na(z$zone)) {
      plot(sf::st_geometry(zones[zones$zone == z$zone, ]), add = TRUE,
           col = "#82b36680", border = "#1f6b3a", lwd = 3)
    }
    if (!is.na(input$lon) && !is.na(input$lat)) {
      points(input$lon, input$lat, pch = 21, bg = "#c0392b",
             col = "white", cex = 1.5)
    }
  })

  tree_data <- reactive({
    if (isTRUE(input$tree_use_example) || is.null(input$tree_file)) {
      return(plot_example)
    }
    tryCatch(read_tree_csv(input$tree_file$datapath),
             error = function(e) validate(need(FALSE, conditionMessage(e))))
  })

  comp_tree_data <- reactive({
    validate(need(!is.null(input$comp_file), t("comp_tree_required")))
    tryCatch(read_tree_csv(input$comp_file$datapath),
             error = function(e) validate(need(FALSE, conditionMessage(e))))
  })

  tree_product_spec <- reactive(parse_product_spec(input$tree_product_spec, lang()))
  comp_product_spec <- reactive(parse_product_spec(input$comp_product_spec, lang()))

  caution_ui <- function(messages) {
    if (length(messages) == 0) {
      return(div(class = "okbox", strong(t("model_warnings")), br(),
                 t("no_model_warnings")))
    }
    div(class = "caution", strong(t("model_warnings")),
        tags$ul(lapply(messages, tags$li)))
  }

  output$stand_caution <- renderUI({
    caution_ui(stand_cautions(
      lang(), input$stand_ad, input$stand_af, input$stand_hd,
      c(input$stand_n1, input$stand_n2, input$stand_n3, input$stand_n4),
      c(input$stand_ba1, input$stand_ba2, input$stand_ba3, input$stand_ba4)
    ))
  })

  output$tree_caution <- renderUI({
    caution_ui(tree_cautions(lang(), input$tree_ad, input$tree_af, tree_data()))
  })

  output$comp_caution <- renderUI({
    caution_ui(stand_cautions(
      lang(), input$comp_ad, input$comp_af, NA_real_,
      c(60, 780, 0, 80), c(1.086, 38.915, 0, 0.313)
    ))
  })

  stand_result <- eventReactive(input$run_stand, {
    validate(need(input$stand_af >= input$stand_ad, t("final_age_error")))
    run_with_warnings({
      stand_input <- input_module(
        ZONE = active_zone(),
        AD = input$stand_ad,
        AF = input$stand_af,
        HD = input$stand_hd,
        N = c(input$stand_n1, input$stand_n2, input$stand_n3, input$stand_n4),
        BA = c(input$stand_ba1, input$stand_ba2, input$stand_ba3,
               input$stand_ba4),
        type = "stand",
        ddiam = input$stand_ddiam,
        V_model = 1,
        ATHIN = if (isTRUE(input$stand_use_thinning)) input$stand_athin else NA,
        BARp = if (isTRUE(input$stand_use_thinning)) input$stand_barp else NA,
        QD_ba = if (isTRUE(input$stand_use_thinning)) 1 else NA
      )
      core_module(input = stand_input)
    })
  }, ignoreInit = FALSE)

  tree_result <- eventReactive(input$run_tree, {
    validate(need(input$tree_af >= input$tree_ad, t("final_age_error")))
    run_with_warnings({
      tree_input <- input_module(
        ZONE = active_zone(),
        AD = input$tree_ad,
        AF = input$tree_af,
        type = "tree",
        area = input$tree_area,
        tree.list = tree_data(),
        T_model = 2
      )
      tree_hd <- dominant_height_100ha(tree_input$tree.list)
      if (!is.na(tree_hd)) tree_input$HD <- tree_hd
      if (isTRUE(input$tree_use_thinning)) {
        tree_input$ATHIN <- input$tree_athin
        tree_input$FT.thin <- resolve_tree_thinning_vector(
          processed_tree_list = tree_input$tree.list,
          original_tree_list = tree_data(),
          target_ba_percent = input$tree_barp
        )
      }
      add_product_volumes(core_module(input = tree_input), tree_product_spec())
    })
  }, ignoreInit = FALSE)

  comp_result <- eventReactive(input$run_comp, {
    validate(need(input$comp_af >= input$comp_ad, t("final_age_error")))
    run_with_warnings({
      tree_input <- input_module(
        ZONE = active_zone(),
        AD = input$comp_ad,
        AF = input$comp_af,
        type = "tree",
        area = input$comp_area,
        tree.list = comp_tree_data(),
        T_model = 2,
        ddiam = FALSE
      )
      comp_hd <- dominant_height_100ha(tree_input$tree.list)
      validate(need(!is.na(comp_hd), t("hd_required")))
      tree_input$HD <- comp_hd
      sim_tree <- add_product_volumes(core_module(input = tree_input), comp_product_spec())
      stand_input <- input_module(
        ZONE = active_zone(),
        AD = input$comp_ad,
        HD = comp_hd,
        AF = input$comp_af,
        N = c(60, 780, 0, 80),
        BA = c(1.086, 38.915, 0, 0.313),
        type = "stand",
        ddiam = FALSE
      )
      sim_stand <- core_module(input = stand_input)
      sim_tree$comptype <- input$comp_type
      sim_tree$type <- "comp"
      sim_comp <- add_product_volumes(comp_module(sim.tree = sim_tree, sim.stand = sim_stand),
                                      comp_product_spec())
      list(tree = sim_tree, stand = sim_stand, comp = sim_comp,
           hd_used = comp_hd)
    })
  }, ignoreInit = FALSE)

  output$stand_series_title <- renderText(t("series"))
  output$stand_table_title <- renderText(t("stand_table"))
  output$stand_thinning_title <- renderText(t("thinning"))
  output$stand_warnings_title <- renderText(t("warnings"))
  output$tree_series_title <- renderText(t("series"))
  output$tree_stand_table_title <- renderText(t("stand_table"))
  output$tree_list_title <- renderText(t("tree_list"))
  output$tree_product_spec_title <- renderText(t("product_spec"))
  output$tree_product_title <- renderText(t("product_table"))
  output$tree_thinning_title <- renderText(t("thinning"))
  output$tree_warnings_title <- renderText(t("warnings"))
  output$comp_tree_title <- renderText(t("tree"))
  output$comp_stand_title <- renderText(t("stand"))
  output$comp_result_title <- renderText(t("compatibility"))
  output$comp_product_spec_title <- renderText(t("product_spec"))
  output$comp_product_title <- renderText(t("product_table"))
  output$comp_warnings_title <- renderText(t("warnings"))

  output$stand_plot <- renderPlot({
    plot_simulation_matrix(stand_result()$value$data.sim, lang())
  })
  output$stand_series <- renderTable(stand_result()$value$data.sim, digits = 3)
  output$stand_table <- renderTable({
    species_stand_table(stand_result()$value, lang())
  }, digits = 3)
  output$stand_warnings <- renderText({
    format_warnings(stand_result()$warnings, lang())
  })
  output$download_stand_csv <- downloadHandler(
    filename = function() paste0("nothopack_stand_", Sys.Date(), ".zip"),
    content = function(file) write_stand_zip(stand_result(), file, lang())
  )
  output$download_stand_png <- downloadHandler(
    filename = function() paste0("nothopack_stand_", Sys.Date(), ".png"),
    content = function(file) write_result_png(stand_result(), file, lang())
  )

  output$tree_plot <- renderPlot({
    plot_simulation_matrix(tree_result()$value$data.sim, lang())
  })
  output$tree_series <- renderTable(tree_result()$value$data.sim, digits = 3)
  output$tree_stand_table <- renderTable({
    species_stand_table(tree_result()$value, lang())
  }, digits = 3)
  output$tree_list <- renderTable(head(tree_result()$value$tree.list, 20),
                                  digits = 3)
  output$tree_product_table <- renderTable(tree_result()$value$product.table,
                                           digits = 3)
  output$tree_warnings <- renderText({
    format_warnings(tree_result()$warnings, lang())
  })
  output$download_tree_csv <- downloadHandler(
    filename = function() paste0("nothopack_tree_", Sys.Date(), ".zip"),
    content = function(file) write_tree_zip(tree_result(), file, lang())
  )
  output$download_tree_png <- downloadHandler(
    filename = function() paste0("nothopack_tree_", Sys.Date(), ".png"),
    content = function(file) write_result_png(tree_result(), file, lang())
  )

  output$comp_plot <- renderPlot({
    plot_compatibility_matrix(comp_result()$value, lang())
  })
  output$comp_tree_table <- renderTable({
    species_stand_table(comp_result()$value$tree, lang())
  }, digits = 3)
  output$comp_stand_table <- renderTable({
    species_stand_table(comp_result()$value$stand, lang())
  }, digits = 3)
  output$comp_result_table <- renderTable({
    species_stand_table(comp_result()$value$comp, lang())
  }, digits = 3)
  output$comp_hd_used <- renderText({
    paste0(t("hd_used"), ": ", round(comp_result()$value$hd_used, 2), " m")
  })
  output$comp_product_table <- renderTable(comp_result()$value$comp$product.table,
                                           digits = 3)
  output$comp_warnings <- renderText({
    format_warnings(comp_result()$warnings, lang(), comp_result()$value$hd_used)
  })
  output$download_comp_csv <- downloadHandler(
    filename = function() paste0("nothopack_compatibility_", Sys.Date(), ".zip"),
    content = function(file) write_comp_zip(comp_result(), file)
  )
  output$download_comp_png <- downloadHandler(
    filename = function() paste0("nothopack_compatibility_", Sys.Date(), ".png"),
    content = function(file) {
      grDevices::png(file, width = 1800, height = 600, res = 150)
      on.exit(grDevices::dev.off(), add = TRUE)
      plot_compatibility_matrix(comp_result()$value, lang())
    }
  )

  output$dictionary_table <- renderUI(dictionary_ui(lang()))
}

shinyApp(ui, server)
