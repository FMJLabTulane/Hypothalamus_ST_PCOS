#!/usr/bin/env Rscript

# CODING COMPENDIUM ####
# ============================================================
# Author:
#   Fahd Qadir | QLab
#
# Paper:
#   "Enter name of paper here"
#
# Original code date:
#   03/23/2022
#
# Environment revision:
#   10/26/2026
#
# Purpose:
#   1. Install missing analysis packages when requested.
#   2. Verify and load the current analysis environment.
#   3. Configure a separate legacy R 4.3.3 reader.
#   4. Convert a legacy .qs object to .qs2.
#   5. Load the object into the current R environment.
#
# Architecture:
#   Current R:
#     Analysis packages and qs2.
#
#   Separate R 4.3.3:
#     Isolated qs reader; not used for analysis.
#
# Safety:
#   - Does not install legacy qs into the current R library.
#   - Does not replace the current R installation.
#   - Does not overwrite original .qs files.
#   - Does not overwrite existing .qs2 outputs.
#
# Run:
#   Prefer saving this script and running source("script.R").
#   Installation should be performed in a fresh R session.
# ============================================================


# 00_CONFIGURATION ####
# ============================================================
# CURRENT MACHINE:
#   Your analysis packages and legacy reader are installed.
#   Leave installation switches FALSE for normal use.
#
# FRESH MACHINE:
#   Set RUN_INSTALL <- TRUE.
#   Set ALLOW_LEGACY_SETUP <- TRUE.
#
# Windows installers open interactively during fresh setup.
# Complete each installer before continuing.
# ============================================================

RUN_INSTALL        <- FALSE
RUN_VERIFY         <- TRUE
RUN_LOAD           <- TRUE
RUN_CONVERSION     <- TRUE

# Fresh setup only:
# Change to TRUE to permit installing R 4.3.3 / Rtools43 and
# building the isolated legacy reader if they are missing.
ALLOW_LEGACY_SETUP <- FALSE

# Use an existing QS2 copy instead of reconverting.
# Existing QS2 copies are not checked for source-file changes.
REUSE_EXISTING_QS2  <- TRUE

# Set TRUE to load a few common object-class namespaces before
# reading the transferred object. These packages are already
# included in the analysis manifest below.
LOAD_OBJECT_CLASSES <- TRUE

options(
  repos = c(CRAN = "https://cloud.r-project.org"),
  timeout = 1800,
  Ncpus = 4
)

set.seed(1234)


# 00A_INPUT_AND_OUTPUT ####
# ------------------------------------------------------------

input_file <- paste0(
  "E:/ST_hypo_study/Bioinformatics Core/",
  "visium_analysis_output/objects/",
  "merged_filt_KNDy_reclassified.qs"
)

converted_file <- paste0(
  tools::file_path_sans_ext(input_file),
  ".qs2"
)

# The transfer is an uncompressed RDS.
# Change this to another EXISTING folder if C: has limited space.
TRANSFER_TEMP_DIR <- tempdir()

# Example:
# TRANSFER_TEMP_DIR <- "E:/QLab_Temp"


# 01_PACKAGE_MANIFEST ####
# ============================================================
# qs is deliberately excluded from the current R environment.
# It is handled only by the isolated legacy reader.
# ============================================================

cran_pkgs <- c(
  # Core single-cell analysis
  "Seurat", "SeuratObject", "harmony", "Signac",
  "SoupX", "leiden",
  
  # Serialization and file access
  "qs2", "arrow", "hdf5r",
  
  # Visualization
  "ggplot2", "ggrepel", "cowplot", "patchwork",
  "viridis", "viridisLite", "RColorBrewer", "circlize",
  "ggridges", "plotly", "clustree",
  "ggvenn", "ggVennDiagram", "ragg",
  
  # Data manipulation
  "dplyr", "tidyr", "readr", "tidyverse",
  "data.table", "stringr", "Matrix",
  
  # Computing and development
  "future", "R.utils", "devtools", "remotes",
  "pkgbuild", "reticulate", "Rcpp",
  
  # Profiling and Monocle dependencies
  "gprofiler2", "lme4", "ggrastr"
)

bioc_pkgs <- c(
  # Single-cell infrastructure and QC
  "SingleCellExperiment", "SpatialExperiment",
  "SummarizedExperiment", "scDblFinder",
  "DropletUtils", "glmGamPoi", "dittoSeq",
  
  # Differential expression
  "DESeq2", "limma", "edgeR", "MAST",
  
  # Annotation
  "EnsDb.Hsapiens.v86", "GenomeInfoDb",
  "org.Hs.eg.db", "AnnotationHub", "MeSHDbi", "Rsamtools",
  
  # Enrichment
  "GOSemSim", "clusterProfiler", "DOSE",
  "escape", "EnrichmentBrowser",
  
  # Visualization
  "ComplexHeatmap", "Nebulosa", "EnhancedVolcano",
  
  # Chromatin and motifs
  "JASPAR2020", "TFBSTools",
  "BSgenome.Hsapiens.UCSC.hg38",
  "motifmatchr", "chromVAR",
  
  # Computing infrastructure
  "BiocParallel", "sparseMatrixStats", "BiocGenerics",
  "DelayedArray", "DelayedMatrixStats",
  "S4Vectors", "batchelor", "HDF5Array"
)

# Installation order: BPCells before monocle3.
github_pkgs <- c(
  BPCells        = "bnprks/BPCells/r",
  monocle3       = "cole-trapnell-lab/monocle3",
  DoubletFinder  = "chris-mcginnis-ucsf/DoubletFinder",
  Pando          = "quadbio/Pando",
  cicero         = "cole-trapnell-lab/cicero-release",
  SeuratWrappers = "satijalab/seurat-wrappers"
)

github_refs <- c(
  cicero = "monocle3"
)

all_pkgs <- unique(c(
  cran_pkgs,
  bioc_pkgs,
  names(github_pkgs)
))

# Packages attached to the analysis search path.
# Supporting infrastructure remains available by namespace.
load_pkgs <- c(
  "ggplot2", "ggrepel", "leiden", "stringr", "hdf5r",
  "SoupX", "Rcpp", "cowplot", "Matrix", "ggridges",
  "dplyr", "tidyverse", "data.table", "reticulate",
  "Seurat", "monocle3", "harmony", "Signac",
  "scDblFinder", "EnsDb.Hsapiens.v86", "GenomeInfoDb",
  "plotly", "clustree", "patchwork", "future",
  "DoubletFinder", "EnhancedVolcano", "glmGamPoi",
  "GOSemSim", "org.Hs.eg.db", "AnnotationHub", "MeSHDbi",
  "clusterProfiler", "DOSE", "dittoSeq", "escape",
  "EnrichmentBrowser", "viridisLite", "viridis",
  "ComplexHeatmap", "circlize", "Nebulosa",
  "DropletUtils", "ggvenn", "ggVennDiagram",
  "devtools", "R.utils", "qs2", "JASPAR2020",
  "TFBSTools", "BSgenome.Hsapiens.UCSC.hg38",
  "motifmatchr", "chromVAR", "cicero",
  "BiocParallel", "DESeq2", "limma", "edgeR",
  "SingleCellExperiment", "SpatialExperiment",
  "Pando", "SeuratWrappers", "ragg", "gprofiler2",
  "arrow", "MAST"
)


# 02_PROCESS_AND_PACKAGE_HELPERS ####
# ============================================================
# Namespace checks use separate R processes to avoid attaching
# packages to the main session before installation.
# ============================================================

find_rscript <- function(r_home = R.home()) {
  
  executable <- if (.Platform$OS.type == "windows") {
    "Rscript.exe"
  } else {
    "Rscript"
  }
  
  candidates <- unique(c(
    file.path(r_home, "bin", executable),
    file.path(r_home, "bin", "x64", executable)
  ))
  
  candidates <- candidates[file.exists(candidates)]
  
  if (length(candidates) == 0L) {
    stop("Rscript executable not found under: ", r_home)
  }
  
  normalizePath(
    candidates[[1L]],
    winslash = "/",
    mustWork = TRUE
  )
}


run_r_script <- function(
    rscript,
    script,
    arguments = character(),
    log_file
) {
  
  status <- suppressWarnings(
    system2(
      command = rscript,
      args = c(
        "--vanilla",
        shQuote(script),
        vapply(arguments, shQuote, character(1))
      ),
      stdout = log_file,
      stderr = log_file
    )
  )
  
  list(
    status = as.integer(status),
    log = if (file.exists(log_file)) {
      readLines(log_file, warn = FALSE)
    } else {
      character()
    }
  )
}


package_load_error <- function(pkg) {
  
  script <- tempfile(fileext = ".R")
  log_file <- tempfile(fileext = ".log")
  
  on.exit(unlink(c(script, log_file)), add = TRUE)
  
  library_expression <- paste(
    capture.output(dput(.libPaths())),
    collapse = "\n"
  )
  
  writeLines(
    c(
      paste0(
        ".libPaths(",
        library_expression,
        ", include.site = FALSE)"
      ),
      sprintf(
        paste0(
          "tryCatch({",
          "loadNamespace(%s); quit(status = 0L)",
          "}, error = function(e) {",
          "cat(conditionMessage(e), '\\n');",
          "quit(status = 1L)",
          "})"
        ),
        encodeString(pkg, quote = "\"")
      )
    ),
    script
  )
  
  result <- tryCatch(
    run_r_script(
      rscript = find_rscript(),
      script = script,
      log_file = log_file
    ),
    error = function(e) e
  )
  
  if (inherits(result, "error")) {
    return(conditionMessage(result))
  }
  
  if (identical(result$status, 0L)) {
    return(NA_character_)
  }
  
  details <- paste(result$log, collapse = " | ")
  
  if (!nzchar(details)) {
    details <- "Namespace check failed without an error message."
  }
  
  details
}


find_unavailable <- function(pkgs) {
  
  errors <- vapply(pkgs, package_load_error, character(1))
  pkgs[!is.na(errors)]
}


attempt_install <- function(label, expression) {
  
  cat("\n", label, "\n", sep = "")
  
  tryCatch(
    {
      force(expression)
      invisible(TRUE)
    },
    error = function(e) {
      message("Installation error: ", conditionMessage(e))
      invisible(FALSE)
    }
  )
}


# 03_INSTALL_CURRENT_ANALYSIS_PACKAGES ####
# ============================================================
# Disabled by default because your packages already installed.
#
# Fresh setup:
#   Set RUN_INSTALL <- TRUE.
#
# Only missing or non-loadable packages are targeted.
# No Bioconductor release number is hard-coded.
# ============================================================

install_analysis_packages <- function() {
  
  bootstrap <- c("BiocManager", "remotes", "pkgbuild")
  needed <- find_unavailable(bootstrap)
  
  if (length(needed) > 0L) {
    install.packages(needed)
  }
  
  options(repos = BiocManager::repositories())
  
  cat(
    "\nBioconductor release:",
    as.character(BiocManager::version()),
    "\n"
  )
  
  missing_bioc <- find_unavailable(bioc_pkgs)
  
  if (length(missing_bioc) > 0L) {
    attempt_install(
      "Installing missing Bioconductor packages",
      BiocManager::install(
        missing_bioc,
        ask = FALSE,
        update = FALSE,
        force = TRUE
      )
    )
  }
  
  missing_cran <- find_unavailable(cran_pkgs)
  
  if (length(missing_cran) > 0L) {
    attempt_install(
      "Installing missing CRAN packages",
      BiocManager::install(
        missing_cran,
        ask = FALSE,
        update = FALSE,
        force = TRUE
      )
    )
  }
  
  missing_github <- find_unavailable(names(github_pkgs))
  
  if (length(missing_github) > 0L) {
    
    if (
      .Platform$OS.type == "windows" &&
      !pkgbuild::has_build_tools(debug = TRUE)
    ) {
      stop(
        "Working build tools for the CURRENT R installation ",
        "are required for GitHub packages."
      )
    }
    
    for (pkg in missing_github) {
      
      arguments <- list(
        repo = unname(github_pkgs[[pkg]]),
        upgrade = "never",
        dependencies = NA,
        build_vignettes = FALSE,
        force = TRUE
      )
      
      if (pkg %in% names(github_refs)) {
        arguments$ref <- unname(github_refs[[pkg]])
      }
      
      attempt_install(
        paste("Installing", pkg),
        do.call(remotes::install_github, arguments)
      )
    }
  }
  
  invisible(TRUE)
}


# 04_VERIFY_CURRENT_ANALYSIS_PACKAGES ####
# ============================================================

verify_analysis_packages <- function() {
  
  cat("\n============================================\n")
  cat("QLab: PACKAGE VERIFICATION\n")
  cat("============================================\n")
  
  errors <- vapply(
    all_pkgs,
    package_load_error,
    character(1)
  )
  
  versions <- vapply(
    seq_along(all_pkgs),
    function(i) {
      if (is.na(errors[[i]])) {
        as.character(utils::packageVersion(all_pkgs[[i]]))
      } else {
        NA_character_
      }
    },
    character(1)
  )
  
  result <- data.frame(
    Package = all_pkgs,
    Version = versions,
    Status = ifelse(is.na(errors), "OK", "FAILED"),
    Error = unname(errors),
    stringsAsFactors = FALSE
  )
  
  for (i in seq_len(nrow(result))) {
    
    cat(sprintf(
      "[%-6s] %-35s %s\n",
      result$Status[[i]],
      result$Package[[i]],
      ifelse(is.na(result$Version[[i]]), "", result$Version[[i]])
    ))
    
    if (result$Status[[i]] != "OK") {
      cat("         ", result$Error[[i]], "\n", sep = "")
    }
  }
  
  result
}


# 05_LOAD_CURRENT_ANALYSIS_ENVIRONMENT ####
# ============================================================

load_analysis_environment <- function() {
  
  cat("\nLoading QLab analysis libraries...\n")
  
  suppressPackageStartupMessages({
    for (pkg in load_pkgs) {
      library(pkg, character.only = TRUE)
    }
  })
  
  # Retains your original setting.
  # Removes the future globals-size guard; does not add RAM.
  options(future.globals.maxSize = Inf)
  
  set.seed(1234)
  
  cat("Requested analysis libraries loaded.\n")
  cat("Use explicit prefixes where functions are masked,\n")
  cat("for example dplyr::select() and dplyr::filter().\n")
  
  invisible(TRUE)
}


# 06_LEGACY_READER_CONFIGURATION ####
# ============================================================
# Reconstructed on EVERY run.
#
# This avoids depending on helper functions or variables left
# over from a previous R session.
#
# Existing installation:
#   Reuse the old on-disk library if it exists.
#
# Fresh installation:
#   Use the new QLab-named library.
#
# Do not add this legacy library to the current .libPaths().
# ============================================================

legacy_configuration <- function() {
  
  if (.Platform$OS.type != "windows") {
    stop("The legacy-reader setup below is configured for Windows.")
  }
  
  local_appdata <- Sys.getenv("LOCALAPPDATA")
  
  if (!nzchar(local_appdata)) {
    stop("Windows LOCALAPPDATA was not found.")
  }
  
  qlab_root <- file.path(
    local_appdata,
    "QLab_QS_Converter"
  )
  
  # Compatibility path for the reader already installed earlier.
  existing_library <- file.path(
    local_appdata,
    "FMJ_QS_Converter",
    "library",
    "4.3"
  )
  
  new_library <- file.path(
    qlab_root,
    "library",
    "4.3"
  )
  
  library_path <- if (dir.exists(existing_library)) {
    existing_library
  } else {
    new_library
  }
  
  setup_dir <- file.path(qlab_root, "setup")
  
  dir.create(setup_dir, recursive = TRUE, showWarnings = FALSE)
  
  list(
    r_home = file.path(
      local_appdata,
      "Programs",
      "R",
      "R-4.3.3"
    ),
    library = library_path,
    setup_dir = setup_dir
  )
}


# 07_FRESH_SETUP_HELPERS ####
# ============================================================
# Retained for a fresh machine.
# These are NOT called unless ALLOW_LEGACY_SETUP is TRUE and
# the legacy reader is missing or fails its check.
# ============================================================

download_installer <- function(url, destination) {
  
  if (
    file.exists(destination) &&
    !is.na(file.info(destination)$size) &&
    file.info(destination)$size > 0
  ) {
    return(invisible(destination))
  }
  
  download.file(
    url,
    destfile = destination,
    mode = "wb",
    method = "libcurl"
  )
  
  if (
    !file.exists(destination) ||
    is.na(file.info(destination)$size) ||
    file.info(destination)$size == 0
  ) {
    stop("Installer download failed: ", destination)
  }
  
  invisible(destination)
}


wait_for_installer <- function() {
  
  if (!interactive()) {
    stop("Fresh legacy setup requires an interactive R session.")
  }
  
  invisible(readline(
    "\nFinish the Windows installer, then press Enter here: "
  ))
}


# 08_TEST_LEGACY_READER ####
# ============================================================
# Confirms R 4.3.x, qs availability, and a basic round trip.
# All checks run in the separate older R process.
# ============================================================

probe_legacy_reader <- function(config, rscript) {
  
  script <- tempfile(fileext = ".R")
  log_file <- tempfile(fileext = ".log")
  
  on.exit(unlink(c(script, log_file)), add = TRUE)
  
  writeLines(
    c(
      'args <- commandArgs(trailingOnly = TRUE)',
      '.libPaths(c(args[[1]], .Library), include.site = FALSE)',
      'cat("Reader:", R.version.string, "\\n")',
      'if (getRversion() < "4.3.0" || getRversion() >= "4.4.0") {',
      '  stop("The configured legacy reader must be R 4.3.x.")',
      '}',
      'loadNamespace("qs")',
      'cat("qs:", as.character(packageVersion("qs")), "\\n")',
      'f <- tempfile(fileext = ".qs")',
      'x <- list(numbers = 1:5, label = "QLab")',
      'qs::qsave(x, f)',
      'y <- qs::qread(f, use_alt_rep = FALSE)',
      'stopifnot(identical(x, y))',
      'unlink(f)',
      'cat("Legacy reader test passed.\\n")'
    ),
    script
  )
  
  run_r_script(
    rscript = rscript,
    script = script,
    arguments = config$library,
    log_file = log_file
  )
}


# 09_CONFIGURE_OR_INSTALL_LEGACY_READER ####
# ============================================================
# Existing reader:
#   Locate and test it; skip all installation.
#
# Fresh setup:
#   Permit installation by setting ALLOW_LEGACY_SETUP <- TRUE.
#
# Installation prompts:
#   R 4.3.3:
#     Use the exact destination printed below.
#     Do not replace R 4.6.1.
#     Leave file-association/registry options unchecked.
#
#   Rtools43:
#     Use C:\rtools43.
#     Do not remove Rtools45.
# ============================================================

prepare_legacy_reader <- function(allow_setup = FALSE) {
  
  config <- legacy_configuration()
  
  rscript <- tryCatch(
    find_rscript(config$r_home),
    error = function(e) NULL
  )
  
  if (is.null(rscript)) {
    
    if (!allow_setup) {
      stop(
        "Legacy R 4.3.3 was not found. ",
        "For fresh setup, set ALLOW_LEGACY_SETUP <- TRUE."
      )
    }
    
    if (!interactive()) {
      stop("Fresh legacy setup must run interactively.")
    }
    
    installer <- file.path(
      config$setup_dir,
      "R-4.3.3-win.exe"
    )
    
    download_installer(
      paste0(
        "https://cran.rstudio.com/bin/windows/base/old/",
        "4.3.3/R-4.3.3-win.exe"
      ),
      installer
    )
    
    cat("\nInstall R 4.3.3 into:\n", config$r_home, "\n")
    cat("Do not replace your current R installation.\n")
    cat("Leave registry/file-association options unchecked.\n")
    
    system2(
      installer,
      args = c(
        "/CURRENTUSER",
        paste0(
          '/DIR="',
          chartr("/", "\\", config$r_home),
          '"'
        )
      ),
      wait = FALSE
    )
    
    wait_for_installer()
    
    rscript <- find_rscript(config$r_home)
  }
  
  test <- probe_legacy_reader(config, rscript)
  
  if (test$status == 0L) {
    cat(paste(test$log, collapse = "\n"), "\n")
    return(list(config = config, rscript = rscript))
  }
  
  if (!allow_setup) {
    stop(
      "Legacy reader did not pass its check:\n",
      paste(test$log, collapse = "\n"),
      "\nSet ALLOW_LEGACY_SETUP <- TRUE only if repair/setup is needed.",
      call. = FALSE
    )
  }
  
  rtools_make <- "C:/rtools43/usr/bin/make.exe"
  
  if (!file.exists(rtools_make)) {
    
    installer <- file.path(
      config$setup_dir,
      "rtools43-5976-5975.exe"
    )
    
    cat("\nDownloading the Rtools43 installer...\n")
    
    download_installer(
      paste0(
        "https://cran.r-project.org/bin/windows/Rtools/",
        "rtools43/files/rtools43-5976-5975.exe"
      ),
      installer
    )
    
    cat("\nInstall Rtools43 into C:\\rtools43.\n")
    cat("Windows may request administrator approval.\n")
    
    shell.exec(installer)
    wait_for_installer()
    
    if (!file.exists(rtools_make)) {
      stop("Rtools43 was not found at C:/rtools43.")
    }
  }
  
  dir.create(
    config$library,
    recursive = TRUE,
    showWarnings = FALSE
  )
  
  script <- file.path(
    config$setup_dir,
    "install_legacy_packages.R"
  )
  
  log_file <- file.path(
    config$setup_dir,
    "install_legacy_packages.log"
  )
  
  writeLines(
    c(
      'args <- commandArgs(trailingOnly = TRUE)',
      'legacy_lib <- args[[1]]',
      '.libPaths(c(legacy_lib, .Library), include.site = FALSE)',
      'options(',
      '  repos = c(CRAN = "https://cloud.r-project.org"),',
      '  timeout = 1800, Ncpus = 2',
      ')',
      'Sys.setenv(',
      '  RTOOLS43_HOME = "C:/rtools43",',
      '  PATH = paste(',
      '    "C:/rtools43/x86_64-w64-mingw32.static.posix/bin",',
      '    "C:/rtools43/usr/bin",',
      '    Sys.getenv("PATH"),',
      '    sep = .Platform$path.sep',
      '  )',
      ')',
      'cat("Installing under:", R.version.string, "\\n")',
      'for (pkg in c("remotes", "Rcpp", "RApiSerialize", "BH", "RcppParallel")) {',
      '  if (!requireNamespace(pkg, quietly = TRUE)) {',
      '    install.packages(pkg, lib = legacy_lib, type = "source")',
      '  }',
      '  if (!requireNamespace(pkg, quietly = TRUE)) {',
      '    stop("Dependency failed: ", pkg)',
      '  }',
      '}',
      'remotes::install_version(',
      '  "stringfish", version = "0.15.8",',
      '  lib = legacy_lib, type = "source",',
      '  upgrade = "never", dependencies = NA, force = TRUE',
      ')',
      'remotes::install_version(',
      '  "qs", version = "0.27.3",',
      '  lib = legacy_lib, type = "source",',
      '  upgrade = "never", dependencies = NA, force = TRUE',
      ')',
      'loadNamespace("qs")',
      'cat("Legacy qs installation completed.\\n")'
    ),
    script
  )
  
  cat("\nBuilding isolated legacy packages...\n")
  cat("Installation log:", log_file, "\n")
  
  install_result <- run_r_script(
    rscript = rscript,
    script = script,
    arguments = config$library,
    log_file = log_file
  )
  
  if (install_result$status != 0L) {
    
    cat(
      paste(tail(install_result$log, 100), collapse = "\n"),
      "\n"
    )
    
    stop("Legacy installation failed. Full log: ", log_file)
  }
  
  test <- probe_legacy_reader(config, rscript)
  
  cat(paste(test$log, collapse = "\n"), "\n")
  
  if (test$status != 0L) {
    stop("Legacy reader did not pass its final test.")
  }
  
  list(config = config, rscript = rscript)
}


# 10_DEFINE_QS_TO_QS2_CONVERTER ####
# ============================================================
# Self-contained configuration:
#   The reader is located from disk when needed.
#   No run_legacy_script() helper from another session is needed.
#
# The temporary transfer file is uncompressed RDS.
#
# Failure logs:
#   Retained in the QLab setup directory.
#
# Validation:
#   Checks readability and class, not element-wise equality.
# ============================================================

convert_qs_to_qs2 <- function(
    input,
    output = NULL,
    temp_dir = TRANSFER_TEMP_DIR,
    allow_setup = ALLOW_LEGACY_SETUP
) {
  
  if (!requireNamespace("qs2", quietly = TRUE)) {
    stop("qs2 must be installed in the current R environment.")
  }
  
  input <- normalizePath(
    input,
    winslash = "/",
    mustWork = TRUE
  )
  
  if (tolower(tools::file_ext(input)) != "qs") {
    stop("Input must have a .qs extension.")
  }
  
  if (is.null(output)) {
    output <- paste0(
      tools::file_path_sans_ext(input),
      ".qs2"
    )
  }
  
  output_directory <- normalizePath(
    dirname(output),
    winslash = "/",
    mustWork = TRUE
  )
  
  output <- file.path(output_directory, basename(output))
  
  if (file.exists(output)) {
    stop("Output already exists; nothing overwritten:\n", output)
  }
  
  temp_dir <- normalizePath(
    temp_dir,
    winslash = "/",
    mustWork = TRUE
  )
  
  reader <- prepare_legacy_reader(allow_setup = allow_setup)
  
  worker <- tempfile(tmpdir = temp_dir, fileext = ".R")
  transfer <- tempfile(tmpdir = temp_dir, fileext = ".rds")
  
  worker_log <- tempfile(
    pattern = "conversion_",
    tmpdir = reader$config$setup_dir,
    fileext = ".log"
  )
  
  staged_output <- tempfile(
    pattern = "QLab_qs2_",
    tmpdir = output_directory,
    fileext = ".qs2"
  )
  
  on.exit(
    unlink(c(worker, transfer, staged_output)),
    add = TRUE
  )
  
  writeLines(
    c(
      'args <- commandArgs(trailingOnly = TRUE)',
      '.libPaths(c(args[[1]], .Library), include.site = FALSE)',
      'cat("Reader:", R.version.string, "\\n")',
      'object <- qs::qread(args[[2]], use_alt_rep = FALSE)',
      'saveRDS(object, file = args[[3]], compress = FALSE)',
      'cat("Legacy transfer completed.\\n")'
    ),
    worker
  )
  
  message("1/4 Reading legacy QS using background R 4.3.3...")
  
  result <- run_r_script(
    rscript = reader$rscript,
    script = worker,
    arguments = c(reader$config$library, input, transfer),
    log_file = worker_log
  )
  
  if (
    result$status != 0L ||
    !file.exists(transfer)
  ) {
    stop(
      "Legacy reader failed:\n",
      paste(result$log, collapse = "\n"),
      "\nLog retained at: ", worker_log,
      call. = FALSE
    )
  }
  
  message("2/4 Loading transfer in current R...")
  
  object <- readRDS(transfer)
  expected_class <- class(object)
  
  message("3/4 Saving QS2 copy...")
  
  qs2::qs_save(object, staged_output)
  
  rm(object)
  invisible(gc())
  
  message("4/4 Verifying QS2 readability...")
  
  checked <- qs2::qs_read(staged_output)
  
  if (!identical(class(checked), expected_class)) {
    stop(
      "Converted object class does not match the transferred object. ",
      "Original QS was not modified."
    )
  }
  
  rm(checked)
  invisible(gc())
  
  if (file.exists(output)) {
    stop("Output appeared during conversion; nothing overwritten:\n", output)
  }
  
  if (!file.rename(staged_output, output)) {
    stop("Could not finalize QS2 output:\n", output)
  }
  
  unlink(worker_log)
  
  message("Conversion complete:\n", output)
  message("Original QS file preserved.")
  
  invisible(output)
}


# 11_DEFINE_READ_WRAPPER ####
# ============================================================
# If QS2 exists:
#   Read directly without requiring the older R process.
#
# If QS2 does not exist:
#   Configure the reader, convert, then read.
#
# Existing output is never overwritten.
# ============================================================

read_legacy_qs <- function(
    input,
    output = NULL,
    temp_dir = TRANSFER_TEMP_DIR,
    reuse_existing = REUSE_EXISTING_QS2,
    allow_setup = ALLOW_LEGACY_SETUP
) {
  
  if (!requireNamespace("qs2", quietly = TRUE)) {
    stop("qs2 is not available in the current R environment.")
  }
  
  if (tolower(tools::file_ext(input)) != "qs") {
    stop("Input must have a .qs extension.")
  }
  
  if (is.null(output)) {
    output <- paste0(
      tools::file_path_sans_ext(input),
      ".qs2"
    )
  }
  
  if (file.exists(output)) {
    
    if (!reuse_existing) {
      stop(
        "A QS2 output already exists. Choose another output path ",
        "or set REUSE_EXISTING_QS2 <- TRUE."
      )
    }
    
    message("Using existing QS2 copy:\n", output)
    
  } else {
    
    output <- convert_qs_to_qs2(
      input = input,
      output = output,
      temp_dir = temp_dir,
      allow_setup = allow_setup
    )
  }
  
  message("Loading object into current R...")
  
  qs2::qs_read(output)
}


# 12_MAIN_WORKFLOW ####
# ============================================================
# The workflow is wrapped in one function so that a failure
# stops later steps and prevents false success messages.
#
# Functions above are defined before package verification.
# This avoids the previous missing-helper problem.
# ============================================================

run_qlab_compendium <- function() {
  
  cat("\n============================================\n")
  cat("QLab: ANALYSIS ENVIRONMENT AND QS CONVERSION\n")
  cat("============================================\n")
  cat(R.version.string, "\n")
  cat("Platform:", R.version$platform, "\n")
  cat("Current library paths:\n")
  print(.libPaths())
  
  verification <- NULL
  object <- NULL
  
  if (RUN_INSTALL) {
    install_analysis_packages()
  }
  
  if (RUN_VERIFY) {
    
    verification <- verify_analysis_packages()
    
    failed <- verification$Package[
      verification$Status != "OK"
    ]
    
    if (length(failed) > 0L) {
      stop(
        "Current analysis packages failed verification:\n",
        paste(failed, collapse = ", "),
        "\nReview the errors above. No conversion was attempted.",
        call. = FALSE
      )
    }
  }
  
  if (RUN_LOAD) {
    load_analysis_environment()
  }
  
  if (RUN_CONVERSION) {
    
    if (LOAD_OBJECT_CLASSES) {
      
      # Ensure common class definitions are available in the
      # CURRENT session before deserializing a Seurat object.
      for (pkg in c("Matrix", "SeuratObject", "Seurat")) {
        loadNamespace(pkg)
      }
    }
    
    object <- read_legacy_qs(
      input = input_file,
      output = converted_file,
      temp_dir = TRANSFER_TEMP_DIR,
      reuse_existing = REUSE_EXISTING_QS2,
      allow_setup = ALLOW_LEGACY_SETUP
    )
    
    cat("\nQLab: object successfully loaded\n")
    cat("Current R:", R.version.string, "\n")
    cat(
      "Object class:",
      paste(class(object), collapse = ", "),
      "\n"
    )
    cat("QS2 file:", converted_file, "\n")
  }
  
  list(
    verification = verification,
    object = object,
    converted_file = if (RUN_CONVERSION) converted_file else NULL,
    session_info = utils::sessionInfo()
  )
}


# 13_RUN_AND_ASSIGN_OUTPUTS ####
# ============================================================
# Run this script from a fresh normal > prompt.
#
# If currently inside Browse[1]>, type Q by itself first.
#
# The outer local() block prevents assignments below from
# continuing when the workflow fails.
# ============================================================

local({
  
  result <- run_qlab_compendium()
  
  assign(
    "qlab_results",
    result,
    envir = .GlobalEnv
  )
  
  assign(
    "verification",
    result$verification,
    envir = .GlobalEnv
  )
  
  if (RUN_CONVERSION) {
    
    assign(
      "merged_filt_KNDy_reclassified",
      result$object,
      envir = .GlobalEnv
    )
  }
})


# 14_SUBSEQUENT_USE ####
# ============================================================
# Once converted, load QS2 directly in future sessions:
#
merged_filt_KNDy_reclassified <- qs2::qs_read(
  paste0(
    "E:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/objects/",
    "merged_filt_KNDy_reclassified.qs2"
  )
)

#Convert another legacy file using the functions above:
# 
# another_object <- read_legacy_qs(
#   input = "E:/Data/another_object.qs"
# )

#Use another existing temporary directory if C: is low on space:
# 
# another_object <- read_legacy_qs(
#   input = "E:/Data/another_object.qs",
#   temp_dir = "E:/QLab_Temp"
# )

#Optional alias for downstream code:

obj <- merged_filt_KNDy_reclassified

#Inspect recorded package/environment information:

qlab_results$session_info
#verification

#Keep original QS files until converted objects have been
#checked in the actual downstream analysis.
# ============================================================
# END OF COMPENDIUM ####

# Spatial analysis
#!/usr/bin/env Rscript
# =============================================================================
# STEP 1: Environment Setup & Validation (CORRECTED)
# =============================================================================
# Purpose: Load libraries, configure environment, validate input paths
# Updated with ACTUAL discovered paths from your data
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║           STEP 1: ENVIRONMENT SETUP & VALIDATION                   ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# =============================================================================
# 1.1 LOAD LIBRARIES
# =============================================================================

cat("→ Loading required libraries...\n")

required_packages <- c(
  "Seurat",
  "SeuratObject", 
  "harmony",
  "ggplot2",
  "patchwork",
  "dplyr",
  "future",
  "qs2"
)

# Check and load packages
for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop(sprintf("Package '%s' is not installed. Install with: install.packages('%s')", pkg, pkg))
  }
  suppressPackageStartupMessages(library(pkg, character.only = TRUE))
  cat(sprintf("  ✓ %s (%s)\n", pkg, packageVersion(pkg)))
}

cat("\n")

# =============================================================================
# 1.2 CONFIGURE ENVIRONMENT
# =============================================================================

cat("→ Configuring environment...\n")

# Parallel processing setup
n_cores <- 8  # Adjust based on your system
plan("multicore", workers = n_cores)
options(future.globals.maxSize = 16 * 1024^3)  # 16 GB
cat(sprintf("  ✓ Parallel processing: %d cores\n", n_cores))

# Reproducibility
set.seed(42)
cat("  ✓ Random seed: 42\n")

# Plotting defaults
theme_set(theme_minimal())
cat("  ✓ ggplot2 theme set\n")

cat("\n")

# =============================================================================
# 1.3 DEFINE PATHS (CORRECTED FOR YOUR DATA)
# =============================================================================

cat("→ Defining paths...\n")

# Base directory
base_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core"

# CORRECTED: Using 8μm binned outputs with proper sample names
sample_dirs <- c(
  "sample_979_984" = file.path(base_dir, "sample_979_984/binned_outputs_fahd_q/square_008um"),
  "sample_992_986" = file.path(base_dir, "sample_992_986/binned_outputs_fahd_q/square_008um"),
  "sample_993_987" = file.path(base_dir, "sample_993_987/binned_outputs_fahd_q/square_008um"),
  "sample_TL_982" = file.path(base_dir, "sample_TL_982/binned_outputs_fahd_q/square_008um")
)

# Output directory
output_dir <- "visium_analysis_output"

cat(sprintf("  Base directory: %s\n", base_dir))
cat(sprintf("  Output directory: %s\n", output_dir))
cat(sprintf("  Number of samples: %d\n", length(sample_dirs)))
cat(sprintf("  Resolution: 8μm binned\n"))

cat("\n")

# =============================================================================
# 1.4 VALIDATE PATHS
# =============================================================================

cat("→ Validating input paths...\n\n")

all_valid <- TRUE

# Check base directory
if (!dir.exists(base_dir)) {
  cat("  ✗ Base directory NOT FOUND:", base_dir, "\n")
  all_valid <- FALSE
} else {
  cat("  ✓ Base directory exists\n")
}

# Check each sample directory
for (smp_name in names(sample_dirs)) {
  smp_path <- sample_dirs[[smp_name]]
  
  cat(sprintf("\n  Checking: %s\n", smp_name))
  cat(sprintf("    Path: %s\n", smp_path))
  
  # Check directory exists
  if (!dir.exists(smp_path)) {
    cat("    ✗ Directory NOT FOUND\n")
    all_valid <- FALSE
    next
  }
  cat("    ✓ Directory exists\n")
  
  # Check required files (UPDATED for tissue_positions_list.csv)
  required_files <- list(
    "H5 matrix" = file.path(smp_path, "filtered_feature_bc_matrix.h5"),
    "Spatial coords" = file.path(smp_path, "spatial", "tissue_positions_list.csv"),
    "Scale factors" = file.path(smp_path, "spatial", "scalefactors_json.json"),
    "Image" = file.path(smp_path, "spatial", "tissue_lowres_image.png")
  )
  
  for (file_desc in names(required_files)) {
    file_path <- required_files[[file_desc]]
    if (file.exists(file_path)) {
      file_size <- file.size(file_path)
      cat(sprintf("    ✓ %s (%.2f MB)\n", file_desc, file_size / 1024^2))
    } else {
      cat(sprintf("    ✗ %s NOT FOUND\n", file_desc))
      if (file_desc %in% c("H5 matrix", "Spatial coords")) {
        all_valid <- FALSE  # Critical files
      }
    }
  }
}

cat("\n")

# =============================================================================
# 1.5 CREATE OUTPUT DIRECTORIES
# =============================================================================

if (all_valid) {
  cat("→ Creating output directories...\n")
  
  subdirs <- c(
    "plots",
    "objects", 
    "tables",
    "logs"
  )
  
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  
  for (subdir in subdirs) {
    subdir_path <- file.path(output_dir, subdir)
    dir.create(subdir_path, showWarnings = FALSE, recursive = TRUE)
    cat(sprintf("  ✓ %s/\n", subdir))
  }
  
  cat("\n")
}

# =============================================================================
# 1.6 SUMMARY
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                        VALIDATION SUMMARY                          ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

if (all_valid) {
  cat("  ✓ All validations PASSED\n")
  cat("  ✓ Ready to proceed to Step 2\n\n")
  
  cat("Sample information:\n")
  cat(sprintf("  - %d samples detected\n", length(sample_dirs)))
  cat(sprintf("  - Resolution: 8μm binned spatial data\n"))
  cat(sprintf("  - Coordinate format: tissue_positions_list.csv\n\n"))
  
  cat("Next step:\n")
  cat("  source('step2_inspect_data.R')\n\n")
  
  # Save environment for next steps
  save(
    base_dir,
    sample_dirs,
    output_dir,
    n_cores,
    file = file.path(output_dir, "logs", "step1_environment.RData")
  )
  cat("  ✓ Environment saved to: logs/step1_environment.RData\n\n")
  
} else {
  cat("  ✗ VALIDATION FAILED\n\n")
  cat("Issues found:\n")
  cat("  - Check that base_dir path is correct\n")
  cat("  - Ensure all sample directories exist\n")
  cat("  - Verify SpaceRanger outputs are complete\n\n")
  cat("Fix the issues above and re-run this script.\n\n")
  stop("Validation failed - cannot proceed")
}

#!/usr/bin/env Rscript
# =============================================================================
# STEP 2: Inspect Data Structure (CORRECTED)
# =============================================================================
# Purpose: Examine coordinate files (tissue_positions_list.csv format)
# This helps diagnose coordinate issues before loading
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║              STEP 2: DATA STRUCTURE INSPECTION                     ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# Load environment from Step 1
load("visium_analysis_output/logs/step1_environment.RData")
cat("✓ Loaded environment from Step 1\n\n")

# =============================================================================
# 2.1 INSPECT COORDINATE FILES
# =============================================================================

inspect_coordinates <- function(data_dir, sample_name) {
  cat("\n")
  cat("═══════════════════════════════════════════════════════════════════\n")
  cat(sprintf("  Sample: %s\n", sample_name))
  cat("═══════════════════════════════════════════════════════════════════\n")
  
  # Check for both possible coordinate file formats
  coords_csv <- file.path(data_dir, "spatial", "tissue_positions.csv")
  coords_list <- file.path(data_dir, "spatial", "tissue_positions_list.csv")
  
  coords_file <- if (file.exists(coords_list)) {
    cat("\n→ Format: tissue_positions_list.csv (binned/HD format)\n")
    coords_list
  } else if (file.exists(coords_csv)) {
    cat("\n→ Format: tissue_positions.csv (standard Visium)\n")
    coords_csv
  } else {
    cat("\n✗ No coordinate file found!\n")
    return(list(sample = sample_name, status = "FAILED"))
  }
  
  # Read first few lines raw
  cat("\n→ Raw file preview (first 5 lines):\n")
  raw_lines <- readLines(coords_file, n = 5)
  for (i in seq_along(raw_lines)) {
    cat(sprintf("  Line %d: %s\n", i, raw_lines[i]))
  }
  
  # Determine if file has header
  first_line <- raw_lines[1]
  has_header <- grepl("barcode|in_tissue", first_line, ignore.case = TRUE)
  
  cat(sprintf("\n→ Header detected: %s\n", ifelse(has_header, "YES", "NO")))
  
  # Read coordinates
  cat("\n→ Reading coordinates...\n")
  
  coords <- tryCatch({
    if (has_header) {
      read.csv(coords_file, header = TRUE, stringsAsFactors = FALSE)
    } else {
      # tissue_positions_list.csv format (no header, no row names)
      read.csv(coords_file, header = FALSE, stringsAsFactors = FALSE,
               col.names = c("barcode", "in_tissue", "array_row", "array_col", 
                             "imagerow", "imagecol"))
    }
  }, error = function(e) {
    cat("  ✗ Failed to read coordinates\n")
    cat(sprintf("  Error: %s\n", e$message))
    return(NULL)
  })
  
  if (is.null(coords)) {
    return(list(sample = sample_name, coords = NULL, status = "FAILED"))
  }
  
  cat("  ✓ Successfully read coordinates\n")
  cat(sprintf("  Rows: %d\n", nrow(coords)))
  cat(sprintf("  Columns: %s\n", paste(colnames(coords), collapse = ", ")))
  
  # Analyze column types
  cat("\n→ Column types:\n")
  for (col in colnames(coords)) {
    cat(sprintf("  %-15s: %s\n", col, class(coords[[col]])))
  }
  
  # Show first few rows
  cat("\n→ First 3 rows:\n")
  print(head(coords, 3))
  
  # Check coordinate columns
  cat("\n→ Coordinate column analysis:\n")
  
  coord_cols <- c("imagerow", "imagecol", "array_row", "array_col")
  
  for (col in coord_cols) {
    if (col %in% colnames(coords)) {
      is_numeric <- is.numeric(coords[[col]])
      has_na <- any(is.na(coords[[col]]))
      has_text <- any(grepl("[a-zA-Z]", as.character(coords[[col]]), perl = TRUE))
      
      cat(sprintf("  %s:\n", col))
      cat(sprintf("    Is numeric: %s\n", ifelse(is_numeric, "YES ✓", "NO ✗")))
      cat(sprintf("    Contains NA: %s\n", ifelse(has_na, "YES ⚠", "NO ✓")))
      cat(sprintf("    Contains text: %s\n", ifelse(has_text, "YES ✗", "NO ✓")))
      
      if (is_numeric) {
        cat(sprintf("    Range: [%.2f, %.2f]\n", 
                    min(coords[[col]], na.rm = TRUE),
                    max(coords[[col]], na.rm = TRUE)))
      } else {
        cat("    ⚠️ ISSUE: Column is not numeric!\n")
        cat(sprintf("    Sample values: %s\n", 
                    paste(head(coords[[col]], 5), collapse = ", ")))
      }
    }
  }
  
  # Summary stats
  cat("\n→ Dataset summary:\n")
  cat(sprintf("  Total spots: %d\n", nrow(coords)))
  
  if ("in_tissue" %in% colnames(coords)) {
    in_tissue <- as.numeric(coords$in_tissue)
    in_tissue_count <- sum(in_tissue == 1, na.rm = TRUE)
    cat(sprintf("  In-tissue spots: %d (%.1f%%)\n", 
                in_tissue_count, 
                100 * in_tissue_count / nrow(coords)))
  }
  
  # Return diagnostics
  return(list(
    sample = sample_name,
    coords = coords,
    file_format = basename(coords_file),
    has_header = has_header,
    status = "OK"
  ))
}

# =============================================================================
# 2.2 RUN INSPECTION ON ALL SAMPLES
# =============================================================================

cat("\n")
cat("═══════════════════════════════════════════════════════════════════\n")
cat("  INSPECTING ALL SAMPLES\n")
cat("═══════════════════════════════════════════════════════════════════\n")

inspection_results <- list()

for (smp_name in names(sample_dirs)) {
  result <- inspect_coordinates(
    data_dir = sample_dirs[[smp_name]],
    sample_name = smp_name
  )
  inspection_results[[smp_name]] <- result
}

# =============================================================================
# 2.3 SUMMARY & RECOMMENDATIONS
# =============================================================================

cat("\n\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                      INSPECTION SUMMARY                            ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

all_ok <- all(sapply(inspection_results, function(x) x$status == "OK"))

if (all_ok) {
  cat("✓ All samples inspected successfully\n\n")
  
  # Check file format consistency
  formats <- unique(sapply(inspection_results, function(x) x$file_format))
  cat(sprintf("Coordinate file format(s): %s\n", paste(formats, collapse = ", ")))
  
  # Check for coordinate issues
  issues_found <- FALSE
  
  for (smp_name in names(inspection_results)) {
    result <- inspection_results[[smp_name]]
    coords <- result$coords
    
    if (!is.null(coords)) {
      non_numeric <- !is.numeric(coords$imagerow) || !is.numeric(coords$imagecol)
      
      if (non_numeric) {
        cat(sprintf("\n⚠️  %s has NON-NUMERIC coordinates\n", smp_name))
        cat("   → Will require forced numeric coercion in Step 3\n")
        issues_found <- TRUE
      }
    }
  }
  
  if (!issues_found) {
    cat("\n✓ No coordinate issues detected\n")
    cat("✓ All coordinates are properly formatted\n")
  }
  
  # Sample statistics
  cat("\n→ Sample statistics:\n")
  for (smp_name in names(inspection_results)) {
    result <- inspection_results[[smp_name]]
    if (!is.null(result$coords)) {
      n_spots <- nrow(result$coords)
      n_in_tissue <- sum(as.numeric(result$coords$in_tissue) == 1, na.rm = TRUE)
      cat(sprintf("  %s: %d spots (%d in-tissue)\n", 
                  smp_name, n_spots, n_in_tissue))
    }
  }
  
  cat("\nNext step:\n")
  cat("  source('step3_load_single_sample.R')\n\n")
  
  # Save inspection results
  save(
    inspection_results,
    file = file.path(output_dir, "logs", "step2_inspection.RData")
  )
  cat("✓ Inspection results saved to: logs/step2_inspection.RData\n\n")
  
} else {
  cat("✗ Issues detected during inspection\n\n")
  
  failed_samples <- names(inspection_results)[
    sapply(inspection_results, function(x) x$status == "FAILED")
  ]
  
  cat("Failed samples:\n")
  for (smp in failed_samples) {
    cat(sprintf("  - %s\n", smp))
  }
  
  cat("\nRecommendations:\n")
  cat("  1. Check that coordinate files exist in spatial/ subdirectory\n")
  cat("  2. Verify SpaceRanger output completed successfully\n")
  cat("  3. Check file permissions\n\n")
}

#!/usr/bin/env Rscript
# =============================================================================
# STEP 3: Load Single Sample (Test) - BINNED HD FORMAT
# =============================================================================
# Purpose: Test loading with ONE sample using correct column names
# Handles tissue_positions_list.csv with pxl_row_in_fullres/pxl_col_in_fullres
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║              STEP 3: LOAD SINGLE SAMPLE (TEST)                     ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# Load environment
load("visium_analysis_output/logs/step1_environment.RData")
load("visium_analysis_output/logs/step2_inspection.RData")

suppressPackageStartupMessages({
  library(Seurat)
  library(SeuratObject)
  library(ggplot2)
  library(Matrix)
  library(hdf5r)
})

cat("✓ Loaded environment and libraries\n\n")

# =============================================================================
# 3.1 SAFE LOADER FOR BINNED HD FORMAT
# =============================================================================

load_binned_spatial <- function(data_dir, sample_name, verbose = TRUE) {
  
  if (verbose) {
    cat("\n═══════════════════════════════════════════════════════════════════\n")
    cat(sprintf("  Loading: %s\n", sample_name))
    cat("═══════════════════════════════════════════════════════════════════\n\n")
  }
  
  # Step 1: Load H5 matrix
  if (verbose) cat("→ Step 1: Loading count matrix from H5...\n")
  
  h5_file <- file.path(data_dir, "filtered_feature_bc_matrix.h5")
  h5 <- H5File$new(h5_file, mode = "r")
  
  # Read gene names and check for duplicates
  gene_names <- h5[["matrix/features/name"]][]
  barcodes <- h5[["matrix/barcodes"]][]
  
  counts <- sparseMatrix(
    i = as.numeric(h5[["matrix/indices"]][]) + 1,
    p = as.numeric(h5[["matrix/indptr"]][]),
    x = as.numeric(h5[["matrix/data"]][]),
    dims = as.numeric(h5[["matrix/shape"]][])
  )
  h5$close_all()
  
  # Handle duplicate gene names by making them unique
  if (any(duplicated(gene_names))) {
    n_dup <- sum(duplicated(gene_names))
    if (verbose) cat(sprintf("  ⚠️ Found %d duplicate gene names, making unique...\n", n_dup))
    gene_names <- make.unique(gene_names, sep = "_")
  }
  
  # Set dimnames
  rownames(counts) <- gene_names
  colnames(counts) <- barcodes
  
  if (verbose) {
    cat(sprintf("  ✓ Loaded matrix: %d genes × %d barcodes\n", nrow(counts), ncol(counts)))
  }
  
  # Step 2: Load coordinates (binned HD format)
  if (verbose) cat("\n→ Step 2: Loading spatial coordinates...\n")
  
  coords_file <- file.path(data_dir, "spatial", "tissue_positions_list.csv")
  
  coords <- read.csv(coords_file, header = TRUE, stringsAsFactors = FALSE)
  
  if (verbose) {
    cat(sprintf("  ✓ Read %d spots\n", nrow(coords)))
    cat(sprintf("  Columns: %s\n", paste(colnames(coords), collapse = ", ")))
  }
  
  # Step 3: Rename columns to Seurat standard format
  if (verbose) cat("\n→ Step 3: Standardizing column names...\n")
  
  # Binned HD format uses: pxl_row_in_fullres, pxl_col_in_fullres
  # Seurat expects: imagerow, imagecol (or pxl_row_in_fullres works too)
  
  if ("pxl_row_in_fullres" %in% colnames(coords)) {
    coords$imagerow <- coords$pxl_row_in_fullres
    coords$imagecol <- coords$pxl_col_in_fullres
    if (verbose) cat("  ✓ Created imagerow/imagecol from pxl_*_in_fullres\n")
  }
  
  # Ensure numeric types
  numeric_cols <- c("in_tissue", "array_row", "array_col", "imagerow", "imagecol")
  for (col in numeric_cols) {
    if (col %in% colnames(coords)) {
      coords[[col]] <- as.numeric(coords[[col]])
    }
  }
  
  if (verbose) cat("  ✓ All coordinates are numeric\n")
  
  # Step 4: Filter to in-tissue spots only
  if (verbose) cat("\n→ Step 4: Filtering to in-tissue spots...\n")
  
  in_tissue_barcodes <- coords$barcode[coords$in_tissue == 1]
  
  # Match barcodes between matrix and coordinates
  common_barcodes <- intersect(colnames(counts), in_tissue_barcodes)
  
  if (verbose) {
    cat(sprintf("  Matrix barcodes: %d\n", ncol(counts)))
    cat(sprintf("  In-tissue coords: %d\n", length(in_tissue_barcodes)))
    cat(sprintf("  Common barcodes: %d\n", length(common_barcodes)))
  }
  
  # Filter both
  counts <- counts[, common_barcodes]
  coords <- coords[match(common_barcodes, coords$barcode), ]
  rownames(coords) <- coords$barcode
  
  if (verbose) {
    cat(sprintf("  ✓ Filtered to %d in-tissue spots\n", ncol(counts)))
  }
  
  # Step 5: Create Seurat object
  if (verbose) cat("\n→ Step 5: Creating Seurat object...\n")
  
  obj <- CreateSeuratObject(
    counts = counts,
    assay = "Spatial",
    project = sample_name,
    min.cells = 0,
    min.features = 0
  )
  
  # Add spatial metadata
  meta_cols <- c("in_tissue", "array_row", "array_col", "imagerow", "imagecol")
  for (col in meta_cols) {
    if (col %in% colnames(coords)) {
      obj@meta.data[[col]] <- coords[colnames(obj), col]
    }
  }
  
  # Add sample metadata
  obj$sample_id <- sample_name
  obj$sample_folder <- basename(data_dir)
  
  if (verbose) {
    cat(sprintf("  ✓ Created object: %d genes × %d spots\n", nrow(obj), ncol(obj)))
  }
  
  # Step 6: Load images (optional, may fail for binned data)
  if (verbose) cat("\n→ Step 6: Loading tissue image...\n")
  
  tryCatch({
    img <- Read10X_Image(
      image.dir = file.path(data_dir, "spatial"),
      filter.matrix = TRUE
    )
    DefaultAssay(img) <- "Spatial"
    obj@images[[sample_name]] <- img
    
    if (verbose) cat("  ✓ Image loaded successfully\n")
  }, error = function(e) {
    if (verbose) {
      cat("  ⚠️ Could not load image (this is normal for binned data)\n")
      cat(sprintf("     Error: %s\n", e$message))
    }
  })
  
  return(obj)
}

# =============================================================================
# 3.2 TEST LOAD FIRST SAMPLE
# =============================================================================

cat("Testing loader with first sample...\n")

# Get first sample
test_sample_name <- names(sample_dirs)[1]
test_sample_dir <- sample_dirs[[1]]

cat(sprintf("\nTest sample: %s\n", test_sample_name))
cat(sprintf("Path: %s\n", test_sample_dir))

# Attempt load
test_obj <- tryCatch({
  load_binned_spatial(
    data_dir = test_sample_dir,
    sample_name = test_sample_name,
    verbose = TRUE
  )
}, error = function(e) {
  cat("\n✗ LOADING FAILED!\n")
  cat(sprintf("Error: %s\n", e$message))
  cat("\nFull error traceback:\n")
  traceback()
  return(NULL)
})

# =============================================================================
# 3.3 VALIDATE LOADED OBJECT
# =============================================================================

if (!is.null(test_obj)) {
  cat("\n\n")
  cat("╔════════════════════════════════════════════════════════════════════╗\n")
  cat("║                    LOAD VALIDATION                                 ║\n")
  cat("╚════════════════════════════════════════════════════════════════════╝\n\n")
  
  cat("→ Object structure:\n")
  cat(sprintf("  Class: %s\n", class(test_obj)[1]))
  cat(sprintf("  Dimensions: %d genes × %d spots\n", nrow(test_obj), ncol(test_obj)))
  cat(sprintf("  Assays: %s\n", paste(names(test_obj@assays), collapse = ", ")))
  cat(sprintf("  Images: %s\n", 
              ifelse(length(test_obj@images) > 0, 
                     paste(names(test_obj@images), collapse = ", "), 
                     "None")))
  
  cat("\n→ Metadata columns:\n")
  meta_cols <- colnames(test_obj@meta.data)
  for (col in meta_cols) {
    cat(sprintf("  - %s (%s)\n", col, class(test_obj@meta.data[[col]])))
  }
  
  cat("\n→ Coordinate validation:\n")
  if ("imagerow" %in% colnames(test_obj@meta.data)) {
    cat(sprintf("  imagerow class: %s ✓\n", class(test_obj@meta.data$imagerow)))
    cat(sprintf("  imagecol class: %s ✓\n", class(test_obj@meta.data$imagecol)))
    cat(sprintf("  imagerow range: [%.1f, %.1f]\n", 
                min(test_obj@meta.data$imagerow, na.rm = TRUE),
                max(test_obj@meta.data$imagerow, na.rm = TRUE)))
    cat(sprintf("  imagecol range: [%.1f, %.1f]\n", 
                min(test_obj@meta.data$imagecol, na.rm = TRUE),
                max(test_obj@meta.data$imagecol, na.rm = TRUE)))
    
    if (is.numeric(test_obj@meta.data$imagerow)) {
      cat("  ✓ Coordinates are NUMERIC - ready for analysis!\n")
    } else {
      cat("  ✗ Coordinates are NOT numeric!\n")
    }
  } else {
    cat("  ✗ imagerow/imagecol columns missing!\n")
  }
  
  # Calculate QC metrics
  cat("\n→ Calculating QC metrics...\n")
  
  test_obj[["percent.mt"]] <- PercentageFeatureSet(test_obj, pattern = "^MT-|^mt-|^Mt-")
  test_obj[["percent.ribo"]] <- PercentageFeatureSet(test_obj, pattern = "^RP[SL]|^Rp[sl]")
  
  cat("  ✓ QC metrics calculated\n")
  
  # Generate QC plot
  cat("\n→ Generating QC violin plot...\n")
  
  p <- VlnPlot(
    test_obj,
    features = c("nCount_Spatial", "nFeature_Spatial", "percent.mt"),
    ncol = 3,
    pt.size = 0
  ) + plot_annotation(title = sprintf("QC Metrics: %s", test_sample_name))
  
  plot_file <- file.path(output_dir, "plots", "step3_test_qc.png")
  ggsave(plot_file, plot = p, width = 12, height = 4, dpi = 150)
  
  cat(sprintf("  ✓ Saved to: %s\n", plot_file))
  
  # Try spatial plot with coordinates
  if ("imagerow" %in% colnames(test_obj@meta.data)) {
    cat("\n→ Generating spatial coordinate plot...\n")
    
    spatial_df <- data.frame(
      imagerow = test_obj$imagerow,
      imagecol = test_obj$imagecol,
      nCount = test_obj$nCount_Spatial
    )
    
    sp <- ggplot(spatial_df, aes(x = imagecol, y = imagerow, color = log10(nCount))) +
      geom_point(size = 0.1, alpha = 0.5) +
      scale_color_viridis_c() +
      coord_fixed() +
      theme_minimal() +
      labs(
        title = sprintf("Spatial Distribution: %s", test_sample_name),
        subtitle = sprintf("%d spots", nrow(spatial_df)),
        color = "log10(UMI)"
      ) +
      theme(
        panel.grid = element_blank(),
        axis.title = element_blank()
      )
    
    spatial_file <- file.path(output_dir, "plots", "step3_test_spatial.png")
    ggsave(spatial_file, plot = sp, width = 8, height = 8, dpi = 150)
    
    cat(sprintf("  ✓ Saved to: %s\n", spatial_file))
  }
  
  # Summary statistics
  cat("\n→ Summary statistics:\n")
  cat(sprintf("  Median UMI/spot: %.0f\n", median(test_obj$nCount_Spatial)))
  cat(sprintf("  Median genes/spot: %.0f\n", median(test_obj$nFeature_Spatial)))
  cat(sprintf("  Median %%MT: %.1f%%\n", median(test_obj$percent.mt)))
  
  # Save test object
  cat("\n→ Saving test object...\n")
  saveRDS(test_obj, file = file.path(output_dir, "objects", "step3_test_object.rds"))
  cat(sprintf("  ✓ Saved to: objects/step3_test_object.rds\n"))
  
  cat("\n\n")
  cat("╔════════════════════════════════════════════════════════════════════╗\n")
  cat("║                      TEST SUCCESSFUL!                              ║\n")
  cat("╚════════════════════════════════════════════════════════════════════╝\n\n")
  
  cat("✓ Single sample loaded successfully\n")
  cat("✓ Coordinates are properly formatted\n")
  cat("✓ QC plots generated\n\n")
  
  cat("Next steps:\n")
  cat("  1. Review QC plots in: visium_analysis_output/plots/\n")
  cat("  2. If everything looks good, proceed to Step 4\n")
  cat("  3. source('step4_load_all_samples.R')\n\n")
  
} else {
  cat("\n\n")
  cat("╔════════════════════════════════════════════════════════════════════╗\n")
  cat("║                      TEST FAILED                                   ║\n")
  cat("╚════════════════════════════════════════════════════════════════════╝\n\n")
  
  cat("The test loading failed. Please review the error above.\n\n")
}

# Testing
# ---- Load image via a temp spatial folder (no writes to source) ----
suppressPackageStartupMessages({
  library(Seurat)
  library(jsonlite)
})

src_sp <- file.path(test_sample_dir, "spatial")
tmp_sp <- file.path(output_dir, paste0("tmp_spatial_", test_sample_name))
dir.create(tmp_sp, recursive = TRUE, showWarnings = FALSE)

# 1) Copy the needed assets
files_to_copy <- c("tissue_lowres_image.png", "scalefactors_json.json")
for (f in files_to_copy) {
  ok <- file.copy(file.path(src_sp, f), file.path(tmp_sp, f), overwrite = TRUE)
  if (!ok) stop("Couldn't copy ", f, " from: ", src_sp)
}

# 2) Read positions robustly from source
pos_path <- file.path(src_sp, "tissue_positions_list.csv")
raw1 <- readLines(pos_path, n = 1L)
sep  <- if (grepl("\t", raw1)) "\t" else ","
pos  <- read.table(
  pos_path, header = TRUE, sep = sep, quote = "\"",
  comment.char = "", stringsAsFactors = FALSE, check.names = FALSE
)

# Coerce & filter
need <- c("barcode","in_tissue","array_row","array_col","pxl_row_in_fullres","pxl_col_in_fullres")
stopifnot(all(need %in% names(pos)))
pos$barcode <- as.character(pos$barcode)
pos$in_tissue <- as.integer(pos$in_tissue)
pos$array_row <- as.integer(pos$array_row)
pos$array_col <- as.integer(pos$array_col)
pos$pxl_row_in_fullres <- as.numeric(pos$pxl_row_in_fullres)
pos$pxl_col_in_fullres <- as.numeric(pos$pxl_col_in_fullres)
pos <- pos[pos$in_tissue == 1L, , drop = FALSE]

# Optional: shift negatives to start at (0,0) if present
r_off <- if (any(pos$pxl_row_in_fullres < 0, na.rm = TRUE)) -min(pos$pxl_row_in_fullres, na.rm = TRUE) else 0
c_off <- if (any(pos$pxl_col_in_fullres < 0, na.rm = TRUE)) -min(pos$pxl_col_in_fullres, na.rm = TRUE) else 0
if (r_off > 0 || c_off > 0) {
  pos$pxl_row_in_fullres <- pos$pxl_row_in_fullres + r_off
  pos$pxl_col_in_fullres <- pos$pxl_col_in_fullres + c_off
}

# Keep only barcodes that exist in your Seurat object
barcodes_keep <- intersect(colnames(test_obj), pos$barcode)
stopifnot(length(barcodes_keep) > 0)
pos <- pos[match(barcodes_keep, pos$barcode), need, drop = FALSE]

# 3) Write a Seurat-friendly **headerless, comma-separated** positions file to TEMP
tmp_pos <- file.path(tmp_sp, "tissue_positions_list.csv")
write.table(pos, file = tmp_pos, sep = ",", row.names = FALSE, col.names = FALSE, quote = TRUE)

# 4) Load the image from TEMP (do not require a matrix next to it)
img <- Read10X_Image(
  image.dir = tmp_sp,
  image.name = "tissue_lowres_image.png",
  filter.matrix = FALSE
)
DefaultAssay(img) <- "Spatial"

# 5) Attach to your object
test_obj@images[[test_sample_name]] <- img

# 6) Quick proof: SpatialFeaturePlot
p_sp <- SpatialFeaturePlot(test_obj, features = "nCount_Spatial", images = test_sample_name, pt.size.factor = 1.0)
ggsave(file.path(output_dir, "plots", "step3_test_spatialfeature.png"), p_sp, width = 6, height = 6, dpi = 150)

cat("✓ Image loaded and attached via temp folder\n")
cat("  Saved plot: visium_analysis_output/plots/step3_test_spatialfeature.png\n")

# 7) Clean up temp (uncomment to auto-delete)
unlink(tmp_sp, recursive = TRUE, force = TRUE)

#!/usr/bin/env Rscript
# =============================================================================
# STANDALONE STEP 4: Load ALL binned-HD samples into Seurat + attach images
# =============================================================================
# - Reads filtered_feature_bc_matrix.h5
# - Reads tissue_positions_list.csv (with pxl_row_in_fullres/pxl_col_in_fullres)
# - Attaches image via TEMP spatial dir (no writes to source)
# - NO coordinate shifting (preserves original full-res pixels)
# - Saves: per-sample RDS, spatial PNG, summary CSV, merged RDS
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(SeuratObject)
  library(ggplot2)
  library(Matrix)
  library(hdf5r)
  library(jsonlite)
  library(qs)         # for optional qs save at the end
})

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║        STANDALONE: LOAD ALL SAMPLES (BINNED HD + IMAGES)           ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# -----------------------------------------------------------------------------
# 0) Configure your paths here (absolute, so working dir doesn't matter)
# -----------------------------------------------------------------------------
base_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core"

sample_dirs <- c(
  "sample_979_984" = file.path(base_dir, "sample_979_984/binned_outputs_fahd_q/square_008um"),
  "sample_992_986" = file.path(base_dir, "sample_992_986/binned_outputs_fahd_q/square_008um"),
  "sample_993_987" = file.path(base_dir, "sample_993_987/binned_outputs_fahd_q/square_008um"),
  "sample_TL_982"  = file.path(base_dir, "sample_TL_982/binned_outputs_fahd_q/square_008um")
)

# Output root (absolute under base_dir)
output_dir <- file.path(base_dir, "visium_analysis_output")
for (sub in c("", "plots", "objects", "tables", "logs")) {
  dir.create(file.path(output_dir, sub), recursive = TRUE, showWarnings = FALSE)
}
cat("✓ Output directory: ", output_dir, "\n\n", sep = "")

# -----------------------------------------------------------------------------
# 1) Loader for binned-HD Visium data (H5 + positions → Seurat object)
# -----------------------------------------------------------------------------
load_binned_spatial <- function(data_dir, sample_name, verbose = TRUE) {
  if (verbose) {
    cat("\n────────────────────────────────────────────────────────────────────\n")
    cat(sprintf("  Loading counts for: %s\n", sample_name))
    cat("────────────────────────────────────────────────────────────────────\n")
  }
  # -- H5 counts
  h5_file <- file.path(data_dir, "filtered_feature_bc_matrix.h5")
  if (!file.exists(h5_file)) stop("H5 not found: ", h5_file)
  h5 <- H5File$new(h5_file, mode = "r")
  
  gene_names <- h5[["matrix/features/name"]][]
  barcodes   <- h5[["matrix/barcodes"]][]
  
  counts <- sparseMatrix(
    i    = as.numeric(h5[["matrix/indices"]][]) + 1,
    p    = as.numeric(h5[["matrix/indptr"]][]),
    x    = as.numeric(h5[["matrix/data"]][]),
    dims = as.numeric(h5[["matrix/shape"]][]))
  h5$close_all()
  
  # Make duplicate gene names unique (Seurat-friendly)
  if (any(duplicated(gene_names))) {
    n_dup <- sum(duplicated(gene_names))
    if (verbose) cat(sprintf("  ⚠ Found %d duplicate gene names, making unique…\n", n_dup))
    gene_names <- make.unique(gene_names, sep = "_")
  }
  rownames(counts) <- gene_names
  colnames(counts) <- barcodes
  if (verbose) cat(sprintf("  ✓ Matrix: %d genes × %d barcodes\n", nrow(counts), ncol(counts)))
  
  # -- Coordinates (binned-HD with full-res pixel columns)
  coords_file <- file.path(data_dir, "spatial", "tissue_positions_list.csv")
  if (!file.exists(coords_file)) stop("Positions not found: ", coords_file)
  
  # robust read (tab or comma)
  raw1 <- readLines(coords_file, n = 1L)
  sep  <- if (grepl("\t", raw1)) "\t" else ","
  coords <- read.table(coords_file, header = TRUE, sep = sep, quote = "\"",
                       comment.char = "", stringsAsFactors = FALSE, check.names = FALSE)
  
  need_cols <- c("barcode","in_tissue","array_row","array_col","pxl_row_in_fullres","pxl_col_in_fullres")
  if (!all(need_cols %in% names(coords))) {
    stop("Positions missing columns: ", paste(setdiff(need_cols, names(coords)), collapse = ", "))
  }
  
  # Standardize types / create imagerow,imagecol for metadata convenience
  coords$barcode   <- as.character(coords$barcode)
  coords$in_tissue <- as.integer(coords$in_tissue)
  coords$array_row <- as.numeric(coords$array_row)
  coords$array_col <- as.numeric(coords$array_col)
  coords$imagerow  <- as.numeric(coords$pxl_row_in_fullres)
  coords$imagecol  <- as.numeric(coords$pxl_col_in_fullres)
  
  # Filter to in-tissue and intersect with barcodes present in counts
  in_tissue_barcodes <- coords$barcode[coords$in_tissue == 1L]
  keep <- intersect(colnames(counts), in_tissue_barcodes)
  if (!length(keep)) stop("No overlapping in-tissue barcodes between counts and coordinates.")
  
  counts <- counts[, keep, drop = FALSE]
  coords <- coords[match(keep, coords$barcode), , drop = FALSE]
  rownames(coords) <- coords$barcode
  if (verbose) cat(sprintf("  ✓ In-tissue spots: %d\n", ncol(counts)))
  
  # -- Build Seurat object
  obj <- CreateSeuratObject(
    counts = counts,
    assay  = "Spatial",
    project = sample_name,
    min.cells = 0,
    min.features = 0
  )
  for (col in c("in_tissue","array_row","array_col","imagerow","imagecol")) {
    obj@meta.data[[col]] <- coords[colnames(obj), col]
  }
  obj$sample_id     <- sample_name
  obj$sample_folder <- basename(data_dir)
  if (verbose) cat(sprintf("  ✓ Seurat object: %d genes × %d spots\n", nrow(obj), ncol(obj)))
  
  obj
}

# -----------------------------------------------------------------------------
# 2) Attach image via TEMP spatial folder (no writes, NO coordinate shifting)
# -----------------------------------------------------------------------------
attach_visium_image_temp <- function(obj, sample_dir, sample_name,
                                     image_pref = c("lowres","hires"),
                                     outdir = output_dir) {
  image_pref <- match.arg(image_pref)
  stopifnot(inherits(obj, "Seurat"))
  
  sp_src <- file.path(sample_dir, "spatial")
  if (!dir.exists(sp_src)) stop("Spatial folder not found: ", sp_src)
  
  tmp_sp <- file.path(outdir, paste0("tmp_spatial_", sample_name))
  dir.create(tmp_sp, recursive = TRUE, showWarnings = FALSE)
  
  png_name <- if (image_pref == "hires" && file.exists(file.path(sp_src, "tissue_hires_image.png"))) {
    "tissue_hires_image.png"
  } else { "tissue_lowres_image.png" }
  
  # Copy required assets
  for (f in c(png_name, "scalefactors_json.json")) {
    src <- file.path(sp_src, f); dst <- file.path(tmp_sp, f)
    if (!file.exists(src)) stop("Missing spatial file: ", src)
    if (!file.copy(src, dst, overwrite = TRUE)) stop("Copy failed: ", src)
  }
  
  # Read positions EXACTLY as provided (keep original full-res pixels)
  pos_path <- file.path(sp_src, "tissue_positions_list.csv")
  raw1 <- readLines(pos_path, n = 1L)
  sep  <- if (grepl("\t", raw1)) "\t" else ","
  pos  <- read.table(pos_path, header = TRUE, sep = sep, quote = "\"",
                     comment.char = "", stringsAsFactors = FALSE, check.names = FALSE)
  
  need <- c("barcode","in_tissue","array_row","array_col","pxl_row_in_fullres","pxl_col_in_fullres")
  if (!all(need %in% names(pos))) stop("Positions missing columns: ", paste(setdiff(need, names(pos)), collapse = ", "))
  
  pos$barcode   <- as.character(pos$barcode)
  pos$in_tissue <- as.integer(pos$in_tissue)
  pos <- pos[pos$in_tissue == 1L, need, drop = FALSE]
  
  keep <- intersect(colnames(obj), pos$barcode)
  if (!length(keep)) stop("No overlapping barcodes between object and positions for ", sample_name)
  pos  <- pos[match(keep, pos$barcode), need, drop = FALSE]
  
  # Write headerless CSV that Read10X_Image expects (no shifting)
  tmp_pos <- file.path(tmp_sp, "tissue_positions_list.csv")
  write.table(pos, file = tmp_pos, sep = ",", row.names = FALSE, col.names = FALSE, quote = TRUE)
  
  # Load image from TEMP and attach
  img <- Read10X_Image(image.dir = tmp_sp, image.name = png_name, filter.matrix = FALSE)
  DefaultAssay(img) <- "Spatial"
  obj@images[[sample_name]] <- img
  
  # Clean up temp
  unlink(tmp_sp, recursive = TRUE, force = TRUE)
  obj
}

# (Optional) tiny alignment sanity checker (prints coord ranges vs image size)
check_alignment <- function(sample_dir, which = c("lowres","hires")) {
  which <- match.arg(which)
  sp <- file.path(sample_dir, "spatial")
  scal <- jsonlite::fromJSON(file.path(sp, "scalefactors_json.json"))
  imgfile <- if (which == "hires" && file.exists(file.path(sp,"tissue_hires_image.png"))) {
    file.path(sp, "tissue_hires_image.png")
  } else {
    file.path(sp, "tissue_lowres_image.png")
  }
  img <- png::readPNG(imgfile)
  imh <- dim(img)[1]; imw <- dim(img)[2]
  pos_path <- file.path(sp, "tissue_positions_list.csv")
  sep  <- if (grepl("\t", readLines(pos_path, 1L))) "\t" else ","
  pos  <- read.table(pos_path, header = TRUE, sep = sep, quote = "\"",
                     comment.char = "", stringsAsFactors = FALSE, check.names = FALSE)
  sf <- if (which == "hires") scal$tissue_hires_scalef else scal$tissue_lowres_scalef
  r <- range(pos$pxl_row_in_fullres * sf, na.rm = TRUE)
  c <- range(pos$pxl_col_in_fullres * sf, na.rm = TRUE)
  cat(sprintf("[%s] rows: [%.1f, %.1f] (image height %d)\n", which, r[1], r[2], imh))
  cat(sprintf("[%s] cols: [%.1f, %.1f] (image width  %d)\n", which, c[1], c[2], imw))
}

# -----------------------------------------------------------------------------
# 3) Validate inputs once (so failure is clear)
# -----------------------------------------------------------------------------
cat("→ Validating sample folders & required files…\n")
all_ok <- TRUE
for (smp in names(sample_dirs)) {
  sd <- sample_dirs[[smp]]
  reqs <- c(
    file.path(sd, "filtered_feature_bc_matrix.h5"),
    file.path(sd, "spatial", "tissue_positions_list.csv"),
    file.path(sd, "spatial", "scalefactors_json.json"),
    file.path(sd, "spatial", "tissue_lowres_image.png")
  )
  missing <- reqs[!file.exists(reqs)]
  if (length(missing)) {
    all_ok <- FALSE
    cat("  ✗ Missing for", smp, ":\n    - ", paste(missing, collapse = "\n    - "), "\n", sep = "")
  } else {
    cat("  ✓", smp, "OK\n")
  }
}
if (!all_ok) stop("Fix missing files above and rerun.\n")

# -----------------------------------------------------------------------------
# 4) Load all → attach images → save
# -----------------------------------------------------------------------------
all_objs <- list()
failed   <- list()

for (smp in names(sample_dirs)) {
  cat("\n────────────────────────────────────────────────────────────────────\n")
  cat(sprintf("Loading sample: %s\n", smp))
  cat("────────────────────────────────────────────────────────────────────\n")
  
  smp_dir <- sample_dirs[[smp]]
  
  obj <- tryCatch({
    load_binned_spatial(smp_dir, smp, verbose = TRUE)
  }, error = function(e) {
    cat("  ✗ Loader failed for", smp, "\n   Error:", e$message, "\n")
    NULL
  })
  if (is.null(obj)) { failed[[smp]] <- "Load failed"; next }
  
  obj <- tryCatch({
    attach_visium_image_temp(obj, smp_dir, smp, image_pref = "lowres", outdir = output_dir)
  }, error = function(e) {
    cat("  ⚠ Image attach failed for", smp, "\n   Error:", e$message, "\n")
    obj
  })
  
  out_rds <- file.path(output_dir, "objects", paste0(smp, "_seurat.rds"))
  saveRDS(obj, out_rds)
  cat("  ✓ Saved object:", out_rds, "\n")
  
  if (smp %in% names(obj@images)) {
    p <- SpatialFeaturePlot(obj, features = "nCount_Spatial", images = smp, pt.size.factor = 1.0)
    out_png <- file.path(output_dir, "plots", paste0("spatial_", smp, "_nCount.png"))
    ggsave(out_png, p, width = 6, height = 6, dpi = 150)
    cat("  ✓ Saved spatial plot:", out_png, "\n")
  } else {
    cat("  (No image attached for", smp, "— spatial plot skipped)\n")
  }
  
  all_objs[[smp]] <- obj
}

# -----------------------------------------------------------------------------
# 5) Summary CSV
# -----------------------------------------------------------------------------
cat("\n\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                             SUMMARY                                ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

summary_df <- do.call(rbind, lapply(names(all_objs), function(smp) {
  obj <- all_objs[[smp]]
  data.frame(
    sample         = smp,
    genes          = nrow(obj),
    spots          = ncol(obj),
    image_attached = smp %in% names(obj@images),
    stringsAsFactors = FALSE
  )
}))
print(summary_df)
write.csv(summary_df, file.path(output_dir, "tables", "step4_load_summary.csv"), row.names = FALSE)
cat("✓ Wrote summary: ", file.path(output_dir, "tables", "step4_load_summary.csv"), "\n", sep = "")

if (length(failed)) {
  cat("\nFailed samples:\n")
  for (nm in names(failed)) cat(" -", nm, ":", failed[[nm]], "\n")
} else {
  cat("\n✓ All samples loaded (see summary above)\n")
}

# -----------------------------------------------------------------------------
# 6) Optional merged object + sanitize image keys (alnum + underscore)
# -----------------------------------------------------------------------------
sanitize_image_keys <- function(obj) {
  for (nm in Images(obj)) {
    # keys must be [A-Za-z0-9]+_ ; remove anything not alnum from name
    Key(obj@images[[nm]]) <- paste0(gsub("[^A-Za-z0-9]", "", nm), "_")
  }
  obj
}

if (length(all_objs) >= 2) {
  cat("\n→ Building merged object across samples…\n")
  merged <- Reduce(function(x, y) merge(x, y, add.cell.ids = c(x@project.name, y@project.name)), all_objs)
  merged <- sanitize_image_keys(merged)
  #saveRDS(merged, file.path(output_dir, "objects", "step4_merged_object.rds"))
  qsave(merged, file.path(output_dir, "objects", "step4_merged_object.qs"))
  cat("  ✓ Saved merged object (.rds & .qs)\n")
  
  # quick sanity plots for all images
  for (nm in Images(merged)) {
    p <- SpatialFeaturePlot(merged, features = "nCount_Spatial", images = nm, pt.size.factor = 1.0)
    ggsave(file.path(output_dir, "plots", paste0("spatial_merged_", nm, "_nCount.png")), p, width = 6, height = 6, dpi = 150)
  }
  
  # quick peek
  print(Images(merged))
  print(sapply(Images(merged), function(nm) Key(merged@images[[nm]])))
}

cat("\n✓ Done.\n")


#!/usr/bin/env Rscript
# =============================================================================
# STEP 5: Comprehensive QC Analysis (CORRECTED GENE PATTERNS)
# =============================================================================
# Purpose: QC all samples + merged object before integration
# Corrected for mouse gene nomenclature based on actual data
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(SeuratObject)
  library(ggplot2)
  library(patchwork)
  library(dplyr)
  library(qs)
})

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                  STEP 5: QC ANALYSIS                               ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# =============================================================================
# 5.1 SETUP
# =============================================================================

base_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core"
output_dir <- file.path(base_dir, "visium_analysis_output")

# Load merged object
cat("→ Loading merged object...\n")
merged <- qread(file.path(output_dir, "objects", "step4_merged_object.qs"))
cat(sprintf("  ✓ Loaded: %d genes × %d spots across %d samples\n", 
            nrow(merged), ncol(merged), length(unique(merged$sample_id))))

# =============================================================================
# 5.2 CALCULATE QC METRICS (CORRECTED PATTERNS)
# =============================================================================

cat("\n→ Calculating QC metrics with correct gene patterns...\n")

# Mitochondrial genes: ^mt- (13 genes found)
merged[["percent.mt"]] <- PercentageFeatureSet(merged, pattern = "^mt-")

# Ribosomal genes: ^Rp[ls] - matches Rpl* and Rps* (40 genes found)
merged[["percent.ribo"]] <- PercentageFeatureSet(merged, pattern = "^Rp[ls]")

# Hemoglobin genes: ^Hb[ab] - only Hba and Hbb variants (excludes Hbs1l)
merged[["percent.hb"]] <- PercentageFeatureSet(merged, pattern = "^Hb[ab]")

cat("  ✓ Mitochondrial: ^mt- pattern\n")
cat("  ✓ Ribosomal: ^Rp[ls] pattern\n")
cat("  ✓ Hemoglobin: ^Hb[ab] pattern\n")

# =============================================================================
# 5.3 QC STATISTICS PER SAMPLE
# =============================================================================

cat("\n→ Computing QC statistics per sample...\n\n")

qc_stats <- merged@meta.data %>%
  group_by(sample_id) %>%
  summarise(
    n_spots = n(),
    median_UMI = median(nCount_Spatial),
    mean_UMI = mean(nCount_Spatial),
    median_genes = median(nFeature_Spatial),
    mean_genes = mean(nFeature_Spatial),
    median_pct_mt = median(percent.mt, na.rm = TRUE),
    mean_pct_mt = mean(percent.mt, na.rm = TRUE),
    median_pct_ribo = median(percent.ribo, na.rm = TRUE),
    mean_pct_ribo = mean(percent.ribo, na.rm = TRUE),
    median_pct_hb = median(percent.hb, na.rm = TRUE),
    .groups = "drop"
  )

print(qc_stats, width = Inf)

write.csv(qc_stats, 
          file = file.path(output_dir, "tables", "qc_statistics_per_sample_corrected.csv"),
          row.names = FALSE)

# =============================================================================
# 5.4 VIOLIN PLOTS - QC METRICS BY SAMPLE
# =============================================================================

cat("\n→ Generating QC violin plots...\n")

# Set reasonable y-axis limits for better visualization
p1 <- VlnPlot(merged, features = "nCount_Spatial", group.by = "sample_id", 
              pt.size = 0, log = FALSE) +
  ggtitle("UMI Counts per Spot") +
  theme(legend.position = "none") +
  coord_cartesian(ylim = c(0, quantile(merged$nCount_Spatial, 0.99)))

p2 <- VlnPlot(merged, features = "nFeature_Spatial", group.by = "sample_id",
              pt.size = 0) +
  ggtitle("Genes per Spot") +
  theme(legend.position = "none") +
  coord_cartesian(ylim = c(0, quantile(merged$nFeature_Spatial, 0.99)))

p3 <- VlnPlot(merged, features = "percent.mt", group.by = "sample_id",
              pt.size = 0) +
  ggtitle("% Mitochondrial") +
  theme(legend.position = "none") +
  coord_cartesian(ylim = c(0, min(50, quantile(merged$percent.mt, 0.99, na.rm = TRUE))))

p4 <- VlnPlot(merged, features = "percent.ribo", group.by = "sample_id",
              pt.size = 0) +
  ggtitle("% Ribosomal") +
  theme(legend.position = "none")

p5 <- VlnPlot(merged, features = "percent.hb", group.by = "sample_id",
              pt.size = 0) +
  ggtitle("% Hemoglobin") +
  theme(legend.position = "none")

# 2x2 grid: (p1 p2) / (p3 spacer)
combined_vln <- (p1 | p2 | p3)
combined_vln

ggsave(
  filename = file.path(output_dir, "plots", "qc_violins_by_sample_corrected.png"),
  plot = combined_vln,
  width = 16,
  height = 10,
  dpi = 300
)

cat("  ✓ Saved: qc_violins_by_sample_corrected.png\n")

# =============================================================================
# 5.5 SCATTER PLOTS - CORRELATIONS
# =============================================================================

cat("\n→ Generating QC scatter plots...\n")

# UMI vs Genes
p_scatter1 <- ggplot(merged@meta.data, 
                     aes(x = log10(nCount_Spatial), 
                         y = log10(nFeature_Spatial),
                         color = sample_id)) +
  geom_point(size = 0.1, alpha = 0.3) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.5) +
  theme_minimal() +
  labs(title = "UMI vs Genes per Spot",
       x = "log10(UMI Counts)",
       y = "log10(Gene Counts)",
       color = "Sample") +
  theme(legend.position = "bottom")

# Genes vs %MT
p_scatter2 <- ggplot(merged@meta.data,
                     aes(x = log10(nFeature_Spatial),
                         y = percent.mt,
                         color = sample_id)) +
  geom_point(size = 0.1, alpha = 0.3) +
  geom_smooth(method = "loess", se = FALSE, linewidth = 0.5) +
  theme_minimal() +
  labs(title = "Genes vs % Mitochondrial",
       x = "log10(Gene Counts)",
       y = "% Mitochondrial",
       color = "Sample") +
  theme(legend.position = "bottom")

combined_scatter <- (p_scatter1 | p_scatter2)
#combined_scatter

ggsave(
  filename = file.path(output_dir, "plots", "qc_scatter_plots_corrected.png"),
  plot = combined_scatter,
  width = 14,
  height = 12,
  dpi = 300
)

cat("  ✓ Saved: qc_scatter_plots_corrected.png\n")

# =============================================================================
# 5.6 SPATIAL PLOTS - QC METRICS OVERLAID
# =============================================================================

cat("\n→ Generating spatial QC plots...\n")

for (img_name in Images(merged)) {
  cat(sprintf("  Processing image: %s\n", img_name))
  
  # Get cells for this image
  cells_in_image <- Cells(merged)[merged$sample_id == img_name]
  
  if (length(cells_in_image) == 0) next
  
  # UMI counts
  p1 <- SpatialFeaturePlot(merged, 
                           features = "nCount_Spatial",
                           images = img_name,
                           pt.size.factor = 1.2,
                           alpha = c(0.1, 1)) +
    scale_fill_viridis_c(option = "plasma") +
    ggtitle(paste(img_name, "- UMI Counts"))
  
  # Gene counts
  p2 <- SpatialFeaturePlot(merged,
                           features = "nFeature_Spatial", 
                           images = img_name,
                           pt.size.factor = 1.2,
                           alpha = c(0.1, 1)) +
    scale_fill_viridis_c(option = "viridis") +
    ggtitle(paste(img_name, "- Gene Counts"))
  
  # %MT
  p3 <- SpatialFeaturePlot(merged,
                           features = "percent.mt",
                           images = img_name,
                           pt.size.factor = 1.2,
                           alpha = c(0.1, 1)) +
    scale_fill_gradient2(low = "blue", mid = "white", high = "red", midpoint = 10) +
    ggtitle(paste(img_name, "- % Mitochondrial"))
  
 
  combined_spatial <- (p1 / p2 / p3)
  
  ggsave(
    filename = file.path(output_dir, "plots", sprintf("qc_spatial_%s_corrected.png", img_name)),
    plot = combined_spatial,
    width = 8,
    height = 24,
    dpi = 200
  )
}

cat("  ✓ Saved spatial QC plots for all samples\n")

# =============================================================================
# 5.7 IDENTIFY OUTLIERS
# =============================================================================

cat("\n→ Identifying potential outlier spots...\n")

# Define QC thresholds based on MAD (median absolute deviation)
calculate_outliers <- function(x, n_mad = 3) {
  med <- median(x, na.rm = TRUE)
  mad_val <- mad(x, na.rm = TRUE)
  lower <- med - n_mad * mad_val
  upper <- med + n_mad * mad_val
  x < lower | x > upper
}

merged$outlier_UMI <- calculate_outliers(merged$nCount_Spatial)
merged$outlier_genes <- calculate_outliers(merged$nFeature_Spatial)
merged$outlier_mt <- merged$percent.mt > 20  # Fixed threshold for MT

merged$any_outlier <- merged$outlier_UMI | merged$outlier_genes | merged$outlier_mt

outlier_summary <- merged@meta.data %>%
  group_by(sample_id) %>%
  summarise(
    total_spots = n(),
    outlier_UMI = sum(outlier_UMI),
    outlier_genes = sum(outlier_genes),
    outlier_mt = sum(outlier_mt, na.rm = TRUE),
    any_outlier = sum(any_outlier),
    pct_outliers = 100 * sum(any_outlier) / n(),
    .groups = "drop"
  )

cat("\nOutlier Summary:\n")
print(outlier_summary, width = Inf)

write.csv(outlier_summary,
          file = file.path(output_dir, "tables", "outlier_summary_corrected.csv"),
          row.names = FALSE)

# =============================================================================
# 5.8 RECOMMENDED QC FILTERS
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                  RECOMMENDED QC THRESHOLDS                         ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# Calculate reasonable thresholds
overall_stats <- data.frame(
  metric = c("nCount_Spatial", "nFeature_Spatial", "percent.mt", "percent.ribo"),
  min_threshold = c(
    quantile(merged$nCount_Spatial, 0.01),
    quantile(merged$nFeature_Spatial, 0.01),
    0,
    NA
  ),
  max_threshold = c(
    quantile(merged$nCount_Spatial, 0.99),
    quantile(merged$nFeature_Spatial, 0.99),
    20,
    NA
  ),
  median = c(
    median(merged$nCount_Spatial),
    median(merged$nFeature_Spatial),
    median(merged$percent.mt, na.rm = TRUE),
    median(merged$percent.ribo, na.rm = TRUE)
  )
)

cat("Suggested filtering criteria:\n\n")
print(overall_stats, row.names = FALSE)

cat("\n")
cat("Recommended filter code:\n")
cat("```r\n")
cat(sprintf("merged_filtered <- subset(\n"))
cat(sprintf("  merged,\n"))
cat(sprintf("  subset = nCount_Spatial >= %.0f &\n", overall_stats$min_threshold[1]))
cat(sprintf("           nCount_Spatial <= %.0f &\n", overall_stats$max_threshold[1]))
cat(sprintf("           nFeature_Spatial >= %.0f &\n", overall_stats$min_threshold[2]))
cat(sprintf("           nFeature_Spatial <= %.0f &\n", overall_stats$max_threshold[2]))
cat(sprintf("           percent.mt <= %.1f\n", overall_stats$max_threshold[3]))
cat(sprintf(")\n"))
cat("```\n\n")

write.csv(overall_stats,
          file = file.path(output_dir, "tables", "recommended_qc_thresholds_corrected.csv"),
          row.names = FALSE)

# =============================================================================
# 5.9 SAVE QC-ANNOTATED OBJECT
# =============================================================================

cat("→ Saving QC-annotated merged object...\n")

qsave(merged, file.path(output_dir, "objects", "merged_with_qc_corrected.qs"))

cat("  ✓ Saved: merged_with_qc_corrected.qs\n")

# =============================================================================
# 5.10 SUMMARY
# =============================================================================

cat("\n\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                         QC COMPLETE                                ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

cat("Generated files:\n")
cat("  Tables:\n")
cat("    - qc_statistics_per_sample_corrected.csv\n")
cat("    - outlier_summary_corrected.csv\n")
cat("    - recommended_qc_thresholds_corrected.csv\n\n")
cat("  Plots:\n")
cat("    - qc_violins_by_sample_corrected.png\n")
cat("    - qc_scatter_plots_corrected.png\n")
cat("    - qc_spatial_[sample]_corrected.png (per sample)\n\n")
cat("  Objects:\n")
cat("    - merged_with_qc_corrected.qs\n\n")

cat("Next steps:\n")
cat("  1. Review QC plots in: ", file.path(output_dir, "plots"), "\n", sep = "")
cat("  2. Check recommended thresholds in tables/\n")
cat("  3. If QC looks good, proceed to filtering & integration\n")
cat("  4. source('step6_filter_and_integrate.R')\n\n")



#!/usr/bin/env Rscript
# =============================================================================
# STEP 6: Fast Integration, UMAP & Clustering
# =============================================================================
# Optimized for large datasets (~1.3M spots)
# Uses downsampling tricks and efficient algorithms
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(harmony)
  library(ggplot2)
  library(patchwork)
  library(dplyr)
  library(qs)
  library(future)
})

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║          STEP 6: FAST INTEGRATION & CLUSTERING                     ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# =============================================================================
# 6.1 SETUP & OPTIMIZATION
# =============================================================================

base_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core"
output_dir <- file.path(base_dir, "visium_analysis_output")

# Parallel processing - maximize cores
plan("multicore", workers = 8)
options(future.globals.maxSize = 20 * 1024^3)  # 20GB

cat("→ Loading QC-filtered object...\n")
merged <- qread(file.path(output_dir, "objects", "merged_with_qc_corrected.qs"))
cat(sprintf("  Starting with: %d genes × %d spots\n", nrow(merged), ncol(merged)))

# =============================================================================
# 6.2 QC FILTERING (QUICK)
# =============================================================================
merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\backup_merged_filt.qs)")

# Allocating metadata
library(Seurat)
library(ggplot2)

# Function to manually select regions
assign_regions_interactive <- function(seurat_obj, sample_name) {
  
  # Get cells for this sample
  cells <- colnames(seurat_obj)[seurat_obj$sample_id == sample_name]
  coords <- seurat_obj@meta.data[cells, c("imagecol", "imagerow", "nCount_Spatial")]
  
  # Plot the tissue
  p <- ggplot(coords, aes(x = imagecol, y = imagerow, color = log10(nCount_Spatial))) +
    geom_point(size = 0.5, alpha = 0.8) +
    scale_color_viridis_c() +
    ggtitle(paste("Select regions for:", sample_name)) +
    theme_minimal() +
    coord_fixed()
  
  print(p)
  
  # Manual input of boundaries
  cat("\nLooking at the plot, identify coordinate ranges for each hypothalamus\n")
  cat("Left hypothalamus - from which mouse/treatment?\n")
  
  # Left region
  mouse1 <- readline("Mouse ID (e.g., Mouse1): ")
  treatment1 <- readline("Treatment (ctrl/DHT/DHT+E2/E2): ")
  
  cat("\nCoordinate boundaries for LEFT hypothalamus:\n")
  x_min_1 <- as.numeric(readline("  Min imagecol: "))
  x_max_1 <- as.numeric(readline("  Max imagecol: "))
  y_min_1 <- as.numeric(readline("  Min imagerow: "))
  y_max_1 <- as.numeric(readline("  Max imagerow: "))
  
  # Right region
  cat("\nRight hypothalamus - from which mouse/treatment?\n")
  mouse2 <- readline("Mouse ID (e.g., Mouse2): ")
  treatment2 <- readline("Treatment (ctrl/DHT/DHT+E2/E2): ")
  
  cat("\nCoordinate boundaries for RIGHT hypothalamus:\n")
  x_min_2 <- as.numeric(readline("  Min imagecol: "))
  x_max_2 <- as.numeric(readline("  Max imagecol: "))
  y_min_2 <- as.numeric(readline("  Min imagerow: "))
  y_max_2 <- as.numeric(readline("  Max imagerow: "))
  
  # Assign metadata
  left_cells <- cells[
    coords$imagecol >= x_min_1 & coords$imagecol <= x_max_1 &
      coords$imagerow >= y_min_1 & coords$imagerow <= y_max_1
  ]
  
  right_cells <- cells[
    coords$imagecol >= x_min_2 & coords$imagecol <= x_max_2 &
      coords$imagerow >= y_min_2 & coords$imagerow <= y_max_2
  ]
  
  seurat_obj$mouse_id[left_cells] <- mouse1
  seurat_obj$treatment[left_cells] <- treatment1
  
  seurat_obj$mouse_id[right_cells] <- mouse2
  seurat_obj$treatment[right_cells] <- treatment2
  
  # Verify visually
  cells_annotated <- c(left_cells, right_cells)
  coords_check <- seurat_obj@meta.data[cells_annotated, c("imagecol", "imagerow", "treatment")]
  
  p_check <- ggplot(coords_check, aes(x = imagecol, y = imagerow, color = treatment)) +
    geom_point(size = 0.5) +
    ggtitle(paste("Verification:", sample_name)) +
    theme_minimal() +
    coord_fixed()
  
  print(p_check)
  
  return(seurat_obj)
}

# Initialize metadata columns
merged_filt$mouse_id <- NA
merged_filt$treatment <- NA

# Run for each sample
merged_filt <- assign_regions_interactive(merged_filt, "sample_979_984")
merged_filt <- assign_regions_interactive(merged_filt, "sample_992_986")
merged_filt <- assign_regions_interactive(merged_filt, "sample_993_987")
merged_filt <- assign_regions_interactive(merged_filt, "sample_TL_982")

# Final check
table(merged_filt$treatment, merged_filt$sample_id)
table(merged_filt$mouse_id, merged_filt$treatment)

# Save annotated object
# Remove scale.data to reduce size
merged_filt_backup <- DietSeurat(
  merged_filt,
  counts = TRUE,
  data = TRUE,
  scale.data = FALSE,  # Remove scaled data
  dimreducs = c("pca", "harmony", "umap")
)

#qsave(merged_filt_backup, "backup_merged_filt_sparse.qs")
#qsave(merged_filt, "backup_merged_filt.qs")
str(merged_filt_backup)

# Load your data
merged_filt <- qread("backup_merged_filt_sparse.qs")

# Get variable features
var_features <- merged_filt[["RNA"]]@var.features

# Re-scale (keep this, it's fast)
merged_filt <- ScaleData(merged_filt, features = var_features, verbose =TRUE)

# PCA - REDUCED to 30 dims (much faster, no loss in practice)
merged_filt <- RunPCA(merged_filt, features = var_features, npcs = 30, verbose = TRUE)

# Harmony - FASTER settings
merged_filt <- RunHarmony(
  merged_filt,
  group.by.vars = "sample_id",
  dims.use = 1:30,              # 30 instead of 50
  theta = 1,
  lambda = 1,
  sigma = 0.1,
  nclust = 30,                  # Reduced from 50
  max.iter.harmony = 10,        # Reduced from 15
  max.iter.cluster = 15,        # Reduced from 20
  verbose = TRUE
)

# OR increase limit much higher
options(future.globals.maxSize = 50000 * 1024^2)  # 10GB

# FindNeighbors - MUCH FASTER with sparse graph
merged_filt <- FindNeighbors(
  merged_filt,
  reduction = "harmony",
  dims = 1:30,                  # 30 instead of 50
  k.param = 15,                 # 15 instead of 20 (faster)
  prune.SNN = 1/15,            # Prune weak edges (MAJOR speedup)
  verbose = TRUE
)

# FindClusters - Should be quick now
merged_filt <- FindClusters(
  merged_filt,
  resolution = 0.5,
  algorithm = 1,                # Louvain often faster than Leiden for 1M cells
  verbose = TRUE
)

# UMAP - FAST settings
merged_filt <- RunUMAP(
  merged_filt,
  reduction = "harmony",
  dims = 1:30,                  # 30 dims
  n.neighbors = 15,             # Keep this
  min.dist = 0.3,               # 0.3 instead of 0.01 (faster, still good)
  n.epochs = 200,               # 200 instead of 500 (MUCH faster)
  verbose = TRUE
)

# Save immediately!
#qsave(merged_filt, "merged_filt_clustered.qs", nthreads = 8)
merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")
all_markers <- read.csv(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\DGE\ALLClusters\cluster_markers.csv)")

# Visualize
DimPlot(merged_filt, group.by = "treatment")
DimPlot(merged_filt, group.by = "seurat_clusters", label = TRUE)
DimPlot(merged_filt, split.by = "treatment", group.by = "seurat_clusters")

# Find markers for all clusters
all_markers <- FindAllMarkers(
  merged_filt,
  only.pos = TRUE,
  min.pct = 0.25,
  logfc.threshold = 0.5,
  verbose = TRUE
)

# Save markers
write.csv(all_markers, "cluster_markers.csv", row.names = FALSE)

# Top 5 markers per cluster
top5 <- all_markers %>%
  group_by(cluster) %>%
  top_n(n = 5, wt = avg_log2FC)

print(top5, n=95)

# Visualize top markers
DoHeatmap(merged_filt, features = top5$gene, size = 3, angle = 90) + NoLegend()

FeaturePlot(merged_filt, features = c(
  "Agrp",      # AgRP neurons - ARC hunger neurons
  "Pomc",      # POMC neurons - ARC satiety neurons
  "Npy",       # NPY - co-expressed with AgRP
  "Cartpt",    # CART - co-expressed with POMC
  "Ghrh",      # Growth hormone neurons - ARC
  "Tac1",      # Substance P - some ARC neurons
  "Kiss1",     # Kisspeptin - ARC reproductive neurons
  "Th"         # Tyrosine hydroxylase - dopamine ARC neurons
), ncol = 4)

# Comprehensive hypothalamic marker dotplot
DotPlot(merged_filt, features = c(
  # ARC markers
  "Agrp", "Pomc", "Npy", "Cartpt", "Ghrh", "Kiss1", "Th",
  # LHA markers
  "Hcrt", "Pmch",
  # PVN/SON markers
  "Avp", "Oxt", "Crh", "Trh", "Sim1",
  # VMH markers
  "Nr5a1", "Fezf1",
  # DMH markers
  "Bdnf", "Lepr",
  # Neuronal types
  "Slc17a6", "Gad1", "Gad2",
  # Other key genes
  "Cck", "Pvalb", "Sst", "Vip"
)) + 
  RotatedAxis() +
  ggtitle("Hypothalamic Cell Type Markers")

FeaturePlot(merged_filt, features = "Pomc", order = TRUE, raster=TRUE)
DimPlot(merged_filt, group.by = "seurat_clusters", label = TRUE, raster=TRUE)

# Comprehensive marker dotplot for final annotation
DotPlot(merged_filt, features = c(
  # Neuronal markers
  "Rbfox3", "Snap25", "Syn1",
  # Excitatory vs inhibitory
  "Slc17a6", "Slc17a7", "Gad1", "Gad2", "Slc32a1",
  # Hypothalamic neurons
  "Pomc", "Cartpt", "Agrp", "Npy",
  "Hcrt", "Pmch",
  "Avp", "Oxt", "Crh", "Trh",
  "Cck", "Sst", "Vip", "Pvalb",
  # Glial cells
  "Gja1", "Aqp4", "Aldh1l1", "Gfap",  # Astrocytes
  "Cldn11", "Mag", "Mog", "Mbp",      # Oligodendrocytes
  "Pdgfra", "Cspg4",                  # OPCs
  "Hexb", "C1qa", "Csf1r", "Cx3cr1",  # Microglia
  # Vascular
  "Cldn5", "Pecam1", "Flt1",          # Endothelial
  "Pdgfrb", "Rgs5", "Acta2",          # Pericytes/SMC
  # Other
  "Foxj1", "Ccdc153",                 # Ependymal
  "Ttr", "Ptgds"                      # Choroid plexus
), cluster.idents = TRUE) + 
  RotatedAxis() +
  theme(axis.text.x = element_text(size = 8)) +
  ggtitle("Comprehensive Cell Type Markers")


# Set output directory
output_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/DGE/ALLClusters"

# Identify POMC+ and AGRP+ cells
pomc_cells <- colnames(merged_filt)[GetAssayData(merged_filt, layer = "data")["Pomc",] > 0]
agrp_cells <- colnames(merged_filt)[GetAssayData(merged_filt, layer = "data")["Agrp",] > 0]

cat("POMC+ cells found:", length(pomc_cells), "\n")
cat("AGRP+ cells found:", length(agrp_cells), "\n")

# Base annotations
base_annotations <- c(
  "0" = "Glutamatergic Neurons",
  "1" = "Glutamatergic Neurons",
  "2" = "Oligodendrocytes",
  "3" = "GABAergic Neurons",
  "4" = "CCK+ Neurons",
  "5" = "Astrocytes",
  "6" = "Endothelial Cells",
  "7" = "Glutamatergic Neurons",
  "8" = "Microglia",
  "9" = "Orexin/MCH Neurons (LHA)",
  "10" = "Oligodendrocyte Precursors",
  "11" = "Glutamatergic Neurons",
  "12" = "Glutamatergic Neurons",
  "13" = "Oligodendrocytes",
  "14" = "Parvalbumin+ Interneurons",
  "15" = "Magnocellular Neurons (PVN/SON)",
  "16" = "MCH Neurons (LHA)",
  "17" = "Ependymal Cells",
  "18" = "Choroid Plexus Epithelial"
)

# Create annotation vector
clusters <- as.character(merged_filt$seurat_clusters)
names(clusters) <- colnames(merged_filt)
cell_type_detailed <- base_annotations[clusters]
names(cell_type_detailed) <- names(clusters)

# Override with ARC neurons
cell_type_detailed[pomc_cells] <- "POMC+ Neurons (ARC)"
cell_type_detailed[agrp_cells] <- "AGRP+ Neurons (ARC)"

# Add using AddMetaData
merged_filt <- AddMetaData(merged_filt, metadata = cell_type_detailed, col.name = "cell_type_detailed")

# Check it worked
table(merged_filt$cell_type_detailed)

# Visualize
DimPlot(merged_filt, group.by = "cell_type_detailed", label = TRUE, repel = TRUE, label.size = 2.5, raster = TRUE)

# Save
qsave(merged_filt, file.path(output_dir, "merged_filt_FINAL_annotated.qs"), nthreads = 8)

# Better matte colors - more distinct
nature_colors <- c(
  "AGRP+ Neurons (ARC)" = "#8B4513",           # Saddle brown
  "POMC+ Neurons (ARC)" = "#DC143C",           # Crimson
  "Magnocellular Neurons (PVN/SON)" = "#4169E1", # Royal blue
  "Orexin/MCH Neurons (LHA)" = "#20B2AA",      # Light sea green
  "MCH Neurons (LHA)" = "#00CED1",             # Dark turquoise
  "Glutamatergic Neurons" = "#696969",         # Dim gray
  "GABAergic Neurons" = "#2F4F4F",             # Dark slate gray
  "CCK+ Neurons" = "#FFD700",                  # Gold
  "Parvalbumin+ Interneurons" = "#9370DB",     # Medium purple
  "Astrocytes" = "#FF8C00",                    # Dark orange
  "Oligodendrocytes" = "#9999CC",              # Periwinkle
  "Oligodendrocyte Precursors" = "#87CEEB",    # Sky blue
  "Microglia" = "#5F9EA0",                     # Cadet blue
  "Endothelial Cells" = "#32CD32",             # Lime green
  "Ependymal Cells" = "#6B8E23",               # Olive drab
  "Choroid Plexus Epithelial" = "#8FBC8F"      # Dark sea green
)

# Your exact code with the color scheme
DimPlot(merged_filt, 
        group.by = "cell_type_detailed", 
        cols = nature_colors,
        label = TRUE, 
        repel = TRUE, 
        label.size = 2.5, 
        raster = TRUE)


# Check your metadata column names
colnames(merged_filt@meta.data)

# Look at sample_id values
table(merged_filt$sample_id)

# Check what treatment/condition column you actually have
head(merged_filt@meta.data)


# Check all treatments
table(merged_filt$treatment)
table(merged_filt$sample_id, merged_filt$treatment)

# Set output directory
output_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/DGE/ALLClusters"

# Color scheme
nature_colors <- c(
  "AGRP+ Neurons (ARC)" = "#8B4513",
  "POMC+ Neurons (ARC)" = "#DC143C",
  "Magnocellular Neurons (PVN/SON)" = "#4169E1",
  "Orexin/MCH Neurons (LHA)" = "#20B2AA",
  "MCH Neurons (LHA)" = "#00CED1",
  "Glutamatergic Neurons" = "#696969",
  "GABAergic Neurons" = "#2F4F4F",
  "CCK+ Neurons" = "#FFD700",
  "Parvalbumin+ Interneurons" = "#9370DB",
  "Astrocytes" = "#FF8C00",
  "Oligodendrocytes" = "#9999CC",
  "Oligodendrocyte Precursors" = "#87CEEB",
  "Microglia" = "#5F9EA0",
  "Endothelial Cells" = "#32CD32",
  "Ependymal Cells" = "#6B8E23",
  "Choroid Plexus Epithelial" = "#8FBC8F"
)

# Subset one control sample
ctrl_slice <- subset(merged_filt, subset = sample_id == "sample_992_986")

# Spatial plot
SpatialDimPlot(ctrl_slice, 
               group.by = "cell_type_detailed",
               cols = nature_colors,
               pt.size.factor = 1.8,
               alpha = 1,
               image.alpha = 0.3) +
  ggtitle("Cell Type Mapping - Control") +
  theme(legend.position = "right")

merged_filt@meta.data %>%
  filter(sample_id == "sample_992_986") %>%
  select(mouse_id, treatment) %>%
  distinct()

# Spatial feature plots for POMC and AGRP
p1 <- SpatialFeaturePlot(ctrl_slice, 
                         features = "Pomc",
                         pt.size.factor = 1.8,
                         alpha = c(0.1, 1),
                         image.alpha = 0.3) +
  ggtitle("POMC Expression - Control")

p2 <- SpatialFeaturePlot(ctrl_slice, 
                         features = "Agrp",
                         pt.size.factor = 1.8,
                         alpha = c(0.1, 1),
                         image.alpha = 0.3) +
  ggtitle("AGRP Expression - Control")

# Save
#qsave(merged_filt, r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")
merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")

# Combined plot
p_combined <- p1 | p2
p_combined

# ARC-specific marker genes
arc_genes <- c(
  # ARC hunger neurons
  "Agrp", "Npy", "Pomc"
)

# Remove genes not in dataset
arc_genes_present <- arc_genes[arc_genes %in% rownames(merged_filt)]

cat("Plotting genes:", paste(arc_genes_present, collapse = ", "), "\n")

# Create dotplot
p <- DotPlot(merged_filt, 
             features = arc_genes_present,
             group.by = "cell_type_detailed",
             cols = c("lightgrey", "red"),
             dot.scale = 8,
             cluster.idents = FALSE) +
  RotatedAxis() +
  theme(axis.text.x = element_text(size = 11, face = "italic"),
        axis.text.y = element_text(size = 9),
        legend.position = "right") +
  ggtitle("Arcuate Nucleus Marker Expression") +
  xlab("") + ylab("") 

print(p)

# Save
ggsave(file.path(output_dir, "DotPlot_ARC_Markers.pdf"), 
       plot = p, width = 10, height = 8, dpi = 300)

ggsave(file.path(output_dir, "DotPlot_ARC_Markers.png"), 
       plot = p, width = 10, height = 8, dpi = 300)

cat("\nARC marker dotplot saved\n")


#!/usr/bin/env Rscript
# =============================================================================
# Cell Distribution and UMAP Integration Visualization
# =============================================================================
# Purpose: Visualize cell type distribution across mice/groups and assess 
#          integration quality using UMAP plots
# Compatible with your existing Seurat analysis pipeline
# =============================================================================

library(Seurat)
library(ggplot2)
library(dplyr)
library(patchwork)
library(tidyr)

# =============================================================================
# SETUP: Define paths and color scheme
# =============================================================================

# Output directory
output_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/DGE/ALLClusters"

# Your exact color scheme from the analysis
nature_colors <- c(
  "AGRP+ Neurons (ARC)" = "#8B4513",           # Saddle brown
  "POMC+ Neurons (ARC)" = "#DC143C",           # Crimson
  "Magnocellular Neurons (PVN/SON)" = "#4169E1", # Royal blue
  "Orexin/MCH Neurons (LHA)" = "#20B2AA",      # Light sea green
  "MCH Neurons (LHA)" = "#00CED1",             # Dark turquoise
  "Glutamatergic Neurons" = "#696969",         # Dim gray
  "GABAergic Neurons" = "#2F4F4F",             # Dark slate gray
  "CCK+ Neurons" = "#FFD700",                  # Gold
  "Parvalbumin+ Interneurons" = "#9370DB",     # Medium purple
  "Astrocytes" = "#FF8C00",                    # Dark orange
  "Oligodendrocytes" = "#9999CC",              # Periwinkle
  "Oligodendrocyte Precursors" = "#87CEEB",    # Sky blue
  "Microglia" = "#5F9EA0",                     # Cadet blue
  "Endothelial Cells" = "#32CD32",             # Lime green
  "Ependymal Cells" = "#6B8E23",               # Olive drab
  "Choroid Plexus Epithelial" = "#8FBC8F"      # Dark sea green
)

# Load your integrated object
merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")

# Define treatment order for consistent plotting
# Adjust these names if your data uses different treatment labels
treatment_order <- c("Control", "Ctrl", "control", "ctrl", 
                     "E2", "e2", 
                     "DHT", "dht",
                     "DHT+E2", "DHT_E2", "dht+e2", "dht_e2")

# Get actual treatment values and filter to only those present
actual_treatments <- unique(merged_filt@meta.data$treatment)
treatment_order <- treatment_order[treatment_order %in% actual_treatments]

# If no matches, just use the actual order found
if(length(treatment_order) == 0) {
  treatment_order <- sort(actual_treatments)
  cat("Warning: Using alphabetical treatment order. Adjust 'treatment_order' variable if needed.\n")
}

# =============================================================================
# PART 1: CELL TYPE DISTRIBUTION ACROSS MICE AND GROUPS
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║         PART 1: CELL DISTRIBUTION VISUALIZATION                   ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# -----------------------------------------------------------------------------
# 1A. Cell counts by mouse
# -----------------------------------------------------------------------------

cat("→ Creating cell distribution by mouse...\n")

# Calculate cell counts and add combined label
cell_counts_mouse <- merged_filt@meta.data %>%
  group_by(mouse_id, treatment, cell_type_detailed) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(mouse_id, treatment) %>%
  mutate(percentage = count / sum(count) * 100) %>%
  ungroup() %>%
  mutate(mouse_label = paste0(mouse_id, "\n(", treatment, ")"))

# Create proper ordered factor for mouse labels
mouse_order_df <- cell_counts_mouse %>%
  select(mouse_id, treatment, mouse_label) %>%
  distinct() %>%
  mutate(treatment = factor(treatment, levels = treatment_order)) %>%
  arrange(treatment, mouse_id)

mouse_label_levels <- mouse_order_df$mouse_label

# Apply ordering to main data
cell_counts_mouse <- cell_counts_mouse %>%
  mutate(mouse_label = factor(mouse_label, levels = mouse_label_levels))

# Stacked bar plot - absolute counts
p1_abs <- ggplot(cell_counts_mouse, aes(x = mouse_label, y = count, fill = cell_type_detailed)) +
  geom_bar(stat = "identity", width = 0.7) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "Cell Type Distribution Across Mice (Absolute Counts)",
       x = "Mouse ID (Treatment Group)",
       y = "Number of Cells",
       fill = "Cell Type") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

# Stacked bar plot - percentages
p1_pct <- ggplot(cell_counts_mouse, aes(x = mouse_label, y = percentage, fill = cell_type_detailed)) +
  geom_bar(stat = "identity", width = 0.7) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "Cell Type Distribution Across Mice (Percentage)",
       x = "Mouse ID (Treatment Group)",
       y = "Percentage (%)",
       fill = "Cell Type") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

# Save individual plots
ggsave(file.path(output_dir, "CellDistribution_byMouse_Absolute.pdf"), 
       plot = p1_abs, width = 12, height = 8)
ggsave(file.path(output_dir, "CellDistribution_byMouse_Absolute.png"), 
       plot = p1_abs, width = 12, height = 8, dpi = 300)

ggsave(file.path(output_dir, "CellDistribution_byMouse_Percentage.pdf"), 
       plot = p1_pct, width = 12, height = 8)
ggsave(file.path(output_dir, "CellDistribution_byMouse_Percentage.png"), 
       plot = p1_pct, width = 12, height = 8, dpi = 300)

cat("  ✓ Mouse distribution plots saved\n\n")

# -----------------------------------------------------------------------------
# 1B. Cell counts by treatment group
# -----------------------------------------------------------------------------

cat("→ Creating cell distribution by treatment group...\n")

# Calculate cell counts by treatment
cell_counts_group <- merged_filt@meta.data %>%
  group_by(treatment, cell_type_detailed) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(treatment) %>%
  mutate(percentage = count / sum(count) * 100) %>%
  ungroup() %>%
  mutate(treatment = factor(treatment, levels = treatment_order))

# Stacked bar plot - absolute counts
p2_abs <- ggplot(cell_counts_group, aes(x = treatment, y = count, fill = cell_type_detailed)) +
  geom_bar(stat = "identity", width = 0.6) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "Cell Type Distribution Across Treatment Groups (Absolute Counts)",
       x = "Treatment Group",
       y = "Number of Cells",
       fill = "Cell Type") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 0, hjust = 0.5, size = 11),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

# Stacked bar plot - percentages
p2_pct <- ggplot(cell_counts_group, aes(x = treatment, y = percentage, fill = cell_type_detailed)) +
  geom_bar(stat = "identity", width = 0.6) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "Cell Type Distribution Across Treatment Groups (Percentage)",
       x = "Treatment Group",
       y = "Percentage (%)",
       fill = "Cell Type") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 0, hjust = 0.5, size = 11),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

# Save plots
ggsave(file.path(output_dir, "CellDistribution_byGroup_Absolute.pdf"), 
       plot = p2_abs, width = 10, height = 8)
ggsave(file.path(output_dir, "CellDistribution_byGroup_Absolute.png"), 
       plot = p2_abs, width = 10, height = 8, dpi = 300)

ggsave(file.path(output_dir, "CellDistribution_byGroup_Percentage.pdf"), 
       plot = p2_pct, width = 10, height = 8)
ggsave(file.path(output_dir, "CellDistribution_byGroup_Percentage.png"), 
       plot = p2_pct, width = 10, height = 8, dpi = 300)

cat("  ✓ Treatment group distribution plots saved\n\n")

# -----------------------------------------------------------------------------
# 1C. Heatmap of cell type proportions
# -----------------------------------------------------------------------------

cat("→ Creating proportion heatmap...\n")

# Create matrix for heatmap using ordered mouse labels
prop_matrix <- cell_counts_mouse %>%
  select(mouse_label, cell_type_detailed, percentage) %>%
  distinct() %>%
  pivot_wider(names_from = cell_type_detailed, values_from = percentage, values_fill = 0)

# Convert to matrix (preserving order from factor levels)
prop_mat <- as.matrix(prop_matrix[,-1])
rownames(prop_mat) <- as.character(prop_matrix$mouse_label)

# Heatmap plot
library(pheatmap)
pdf(file.path(output_dir, "CellDistribution_Heatmap.pdf"), width = 12, height = 6)
pheatmap(t(prop_mat),
         color = colorRampPalette(c("white", "red"))(100),
         cluster_rows = FALSE,
         cluster_cols = FALSE,
         display_numbers = TRUE,
         number_format = "%.1f",
         fontsize = 10,
         fontsize_number = 8,
         main = "Cell Type Proportions Across Mice (%)")
dev.off()

cat("  ✓ Heatmap saved\n\n")

# =============================================================================
# PART 2: UMAP VISUALIZATION OF INTEGRATION QUALITY
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║         PART 2: UMAP INTEGRATION QUALITY ASSESSMENT                ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# -----------------------------------------------------------------------------
# 2A. Overall UMAP with cell types (reference)
# -----------------------------------------------------------------------------

cat("→ Creating reference UMAP...\n")

p_ref <- DimPlot(merged_filt, 
                 reduction = "umap",
                 group.by = "cell_type_detailed",
                 cols = nature_colors,
                 label = TRUE,
                 repel = TRUE,
                 label.size = 3,
                 pt.size = 0.5,
                 raster = TRUE) +
  ggtitle("Cell Types - Integrated UMAP") +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        legend.position = "right")

ggsave(file.path(output_dir, "UMAP_CellTypes_Reference.pdf"), 
       plot = p_ref, width = 12, height = 8)
ggsave(file.path(output_dir, "UMAP_CellTypes_Reference.png"), 
       plot = p_ref, width = 12, height = 8, dpi = 300)

cat("  ✓ Reference UMAP saved\n\n")

# -----------------------------------------------------------------------------
# 2B. UMAP split by mouse
# -----------------------------------------------------------------------------

cat("→ Creating UMAP split by mouse...\n")

# Split UMAP by mouse - showing cell types
p_mouse_split <- DimPlot(merged_filt,
                         reduction = "umap",
                         group.by = "cell_type_detailed",
                         split.by = "mouse_id",
                         cols = nature_colors,
                         pt.size = 0.3,
                         ncol = 4,
                         raster = TRUE) +
  ggtitle("Integration Quality - Cell Types by Mouse") +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        strip.text = element_text(face = "bold", size = 10))

ggsave(file.path(output_dir, "UMAP_Integration_byMouse.pdf"), 
       plot = p_mouse_split, width = 16, height = 12)
ggsave(file.path(output_dir, "UMAP_Integration_byMouse.png"), 
       plot = p_mouse_split, width = 16, height = 12, dpi = 300)

# Alternative: Show mouse identity without cell types
p_mouse_id <- DimPlot(merged_filt,
                      reduction = "umap",
                      group.by = "mouse_id",
                      pt.size = 0.5,
                      raster = TRUE) +
  ggtitle("Sample Integration - Mouse Identity") +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        legend.position = "right")

ggsave(file.path(output_dir, "UMAP_MouseIdentity.pdf"), 
       plot = p_mouse_id, width = 10, height = 8)
ggsave(file.path(output_dir, "UMAP_MouseIdentity.png"), 
       plot = p_mouse_id, width = 10, height = 8, dpi = 300)

cat("  ✓ Mouse integration plots saved\n\n")

# -----------------------------------------------------------------------------
# 2C. UMAP split by treatment group
# -----------------------------------------------------------------------------

cat("→ Creating UMAP split by treatment group...\n")

# Split UMAP by treatment - showing cell types
p_treatment_split <- DimPlot(merged_filt,
                             reduction = "umap",
                             group.by = "cell_type_detailed",
                             split.by = "treatment",
                             cols = nature_colors,
                             pt.size = 0.3,
                             ncol = 2,
                             raster = TRUE) +
  ggtitle("Integration Quality - Cell Types by Treatment") +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        strip.text = element_text(face = "bold", size = 12))

ggsave(file.path(output_dir, "UMAP_Integration_byTreatment.pdf"), 
       plot = p_treatment_split, width = 16, height = 8)
ggsave(file.path(output_dir, "UMAP_Integration_byTreatment.png"), 
       plot = p_treatment_split, width = 16, height = 8, dpi = 300)

# Alternative: Show treatment identity
p_treatment_id <- DimPlot(merged_filt,
                          reduction = "umap",
                          group.by = "treatment",
                          pt.size = 0.5,
                          raster = TRUE) +
  ggtitle("Sample Integration - Treatment Groups") +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        legend.position = "right")

ggsave(file.path(output_dir, "UMAP_TreatmentIdentity.pdf"), 
       plot = p_treatment_id, width = 10, height = 8)
ggsave(file.path(output_dir, "UMAP_TreatmentIdentity.png"), 
       plot = p_treatment_id, width = 10, height = 8, dpi = 300)

cat("  ✓ Treatment group integration plots saved\n\n")

# -----------------------------------------------------------------------------
# 2D. Side-by-side comparison
# -----------------------------------------------------------------------------

cat("→ Creating side-by-side comparison plots...\n")

# Combined plot: Cell types + Mouse ID + Treatment
p_combined <- (p_ref | p_mouse_id | p_treatment_id) +
  plot_layout(guides = "collect") &
  theme(legend.position = "bottom")

ggsave(file.path(output_dir, "UMAP_Integration_Comparison.pdf"), 
       plot = p_combined, width = 18, height = 6)
ggsave(file.path(output_dir, "UMAP_Integration_Comparison.png"), 
       plot = p_combined, width = 18, height = 6, dpi = 300)

cat("  ✓ Comparison plots saved\n\n")

# -----------------------------------------------------------------------------
# 2E. Individual mouse UMAPs (faceted)
# -----------------------------------------------------------------------------

cat("→ Creating individual mouse UMAP grid...\n")

# Get unique mice
mice <- unique(merged_filt$mouse_id)

# Create individual plots for each mouse
mouse_plots <- lapply(mice, function(m) {
  subset_obj <- subset(merged_filt, subset = mouse_id == m)
  DimPlot(subset_obj,
          reduction = "umap",
          group.by = "cell_type_detailed",
          cols = nature_colors,
          pt.size = 0.5,
          raster = TRUE) +
    ggtitle(m) +
    theme(plot.title = element_text(face = "bold", hjust = 0.5),
          legend.position = "none")
})

# Combine all mouse plots
p_all_mice <- wrap_plots(mouse_plots, ncol = 2) +
  plot_layout(guides = "collect") &
  theme(legend.position = "bottom")

ggsave(file.path(output_dir, "UMAP_IndividualMice_Grid.pdf"), 
       plot = p_all_mice, width = 14, height = 14)
ggsave(file.path(output_dir, "UMAP_IndividualMice_Grid.png"), 
       plot = p_all_mice, width = 14, height = 14, dpi = 300)

cat("  ✓ Individual mouse grid saved\n\n")

# =============================================================================
# PART 3: SUMMARY STATISTICS
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                    SUMMARY STATISTICS                              ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# Cell counts summary
cat("→ Cell counts by mouse:\n")
print(merged_filt@meta.data %>%
        group_by(mouse_id) %>%
        summarise(n_cells = n()) %>%
        arrange(desc(n_cells)))

cat("\n→ Cell counts by treatment:\n")
print(merged_filt@meta.data %>%
        group_by(treatment) %>%
        summarise(n_cells = n()) %>%
        arrange(desc(n_cells)))

cat("\n→ Cell counts by cell type:\n")
print(merged_filt@meta.data %>%
        group_by(cell_type_detailed) %>%
        summarise(n_cells = n()) %>%
        arrange(desc(n_cells)))

# Save summary table
summary_table <- merged_filt@meta.data %>%
  mutate(treatment = factor(treatment, levels = treatment_order)) %>%
  arrange(treatment, mouse_id) %>%
  group_by(mouse_id, treatment, cell_type_detailed) %>%
  summarise(n_cells = n(), .groups = "drop") %>%
  pivot_wider(names_from = cell_type_detailed, values_from = n_cells, values_fill = 0)

write.csv(summary_table, 
          file.path(output_dir, "CellDistribution_Summary.csv"),
          row.names = FALSE)

cat("\n→ Summary table saved\n")

# =============================================================================
# COMPLETION MESSAGE
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║                    ANALYSIS COMPLETE!                              ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

cat("Generated files:\n")
cat("  Cell Distribution Plots:\n")
cat("    - CellDistribution_byMouse_Absolute.pdf/png\n")
cat("    - CellDistribution_byMouse_Percentage.pdf/png\n")
cat("    - CellDistribution_byGroup_Absolute.pdf/png\n")
cat("    - CellDistribution_byGroup_Percentage.pdf/png\n")
cat("    - CellDistribution_Heatmap.pdf\n")
cat("\n  UMAP Integration Plots:\n")
cat("    - UMAP_CellTypes_Reference.pdf/png\n")
cat("    - UMAP_Integration_byMouse.pdf/png\n")
cat("    - UMAP_Integration_byTreatment.pdf/png\n")
cat("    - UMAP_MouseIdentity.pdf/png\n")
cat("    - UMAP_TreatmentIdentity.pdf/png\n")
cat("    - UMAP_Integration_Comparison.pdf/png\n")
cat("    - UMAP_IndividualMice_Grid.pdf/png\n")
cat("\n  Summary Tables:\n")
cat("    - CellDistribution_Summary.csv\n")
cat("\nAll files saved to:", output_dir, "\n")

#!/usr/bin/env Rscript
# Spatial Cell Segmentation Visualization
library(Seurat)
library(ggplot2)
library(data.table)

output_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/Segmentation"
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")

nature_colors <- c(
  "AGRP+ Neurons (ARC)" = "#8B4513", "POMC+ Neurons (ARC)" = "#DC143C",
  "Magnocellular Neurons (PVN/SON)" = "#4169E1", "Orexin/MCH Neurons (LHA)" = "#20B2AA",
  "MCH Neurons (LHA)" = "#00CED1", "Glutamatergic Neurons" = "#696969",
  "GABAergic Neurons" = "#2F4F4F", "CCK+ Neurons" = "#FFD700",
  "Parvalbumin+ Interneurons" = "#9370DB", "Astrocytes" = "#FF8C00",
  "Oligodendrocytes" = "#9999CC", "Oligodendrocyte Precursors" = "#87CEEB",
  "Microglia" = "#5F9EA0", "Endothelial Cells" = "#32CD32",
  "Ependymal Cells" = "#6B8E23", "Choroid Plexus Epithelial" = "#8FBC8F"
)

# Get all data
all_coords <- data.frame()
for (img in Images(merged_filt)) {
  coords <- GetTissueCoordinates(merged_filt, image = img)
  coords$image_name <- img
  coords$barcode <- rownames(coords)
  all_coords <- rbind(all_coords, coords)
}

meta <- merged_filt@meta.data
meta$barcode <- rownames(meta)
spatial_data <- merge(all_coords, meta, by = "barcode", all.x = TRUE)

if(!"sample_id" %in% colnames(spatial_data)) {
  spatial_data$sample_id <- spatial_data$image_name
}

sample_col <- if("sample_id" %in% colnames(spatial_data)) "sample_id" else "image_name"

# Calculate spacing from 100 random nearest neighbors
calc_spacing <- function(df) {
  set.seed(123)
  n_sample <- min(100, nrow(df))
  idx <- sample(1:nrow(df), n_sample)
  
  dists <- sapply(idx, function(i) {
    d <- sqrt((df$x - df$x[i])^2 + (df$y - df$y[i])^2)
    sort(d)[2]  # Second smallest (first is self)
  })
  
  median(dists)
}

# Plot each sample
for (samp in unique(spatial_data[[sample_col]])) {
  cat("\n=== Processing:", samp, "===\n")
  
  sample_data <- spatial_data[spatial_data[[sample_col]] == samp, ]
  
  # Calculate spacing
  spacing <- calc_spacing(sample_data)
  half_size <- spacing * 0.51
  
  cat("Bins:", nrow(sample_data), "| Spacing:", round(spacing, 4), 
      "| Square half-size:", round(half_size, 4), "\n")
  
  # Create polygons efficiently using data.table
  cat("Creating polygons...\n")
  dt <- as.data.table(sample_data)
  
  polygons <- dt[, .(
    x = c(.SD$x - half_size, .SD$x + half_size, .SD$x + half_size, .SD$x - half_size, .SD$x - half_size),
    y = c(.SD$y - half_size, .SD$y - half_size, .SD$y + half_size, .SD$y + half_size, .SD$y - half_size)
  ), by = .(id = barcode, cell_type = cell_type_detailed)]
  
  cat("Plotting...\n")
  p <- ggplot(polygons, aes(x = x, y = y, group = id, fill = cell_type)) +
    geom_polygon(color = NA) +
    scale_fill_manual(values = nature_colors, na.value = "grey90") +
    coord_equal() +
    theme_void() +
    labs(title = paste("Visium HD 8μm -", samp), fill = "Cell Type") +
    theme(legend.position = "right",
          plot.title = element_text(hjust = 0.5, size = 14))
  
  # Save both PDF and PNG
  ggsave(file.path(output_dir, paste0("Segmented_", samp, ".pdf")), 
         plot = p, width = 14, height = 12)
  ggsave(file.path(output_dir, paste0("Segmented_", samp, ".png")), 
         plot = p, width = 14, height = 12, dpi = 300)
  
  cat("✓ Saved PDF and PNG\n")
}

cat("\n✓ All done!\n")

library(Seurat)
library(ggplot2)

# Setup (assuming these are already defined from your previous run)
# If not, uncomment and set them:
# output_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/Segmentation"
# merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")

output_dir <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/Segmentation"

# Get coordinates for sample 992
coords_992 <- GetTissueCoordinates(merged_filt, image = "sample_992_986")
coords_992$barcode <- rownames(coords_992)

# Get Pomc expression
pomc_data <- FetchData(merged_filt, vars = "Pomc", cells = rownames(coords_992))
pomc_data$barcode <- rownames(pomc_data)

# Merge
sample_992 <- merge(coords_992, pomc_data, by = "barcode")

cat("Bins:", nrow(sample_992), "\n")
cat("Pomc range:", min(sample_992$Pomc), "to", max(sample_992$Pomc), "\n")

# Function
calc_bin_spacing <- function(df) {
  idx <- sample(1:nrow(df), min(500, nrow(df)))
  dists <- sapply(idx, function(i) {
    d <- sqrt((df$x - df$x[i])^2 + (df$y - df$y[i])^2)
    sort(d)[2]
  })
  median(dists)
}

bin_spacing <- calc_bin_spacing(sample_992)
half_size <- bin_spacing * 0.52

cat("Creating polygons...\n")
polygons <- do.call(rbind, lapply(1:nrow(sample_992), function(i) {
  data.frame(
    x = sample_992$x[i] + c(-half_size, half_size, half_size, -half_size, -half_size),
    y = sample_992$y[i] + c(-half_size, -half_size, half_size, half_size, -half_size),
    id = sample_992$barcode[i],
    Pomc = sample_992$Pomc[i]
  )
}))

p <- ggplot(polygons, aes(x = x, y = y, group = id, fill = Pomc)) +
  geom_polygon(color = "black", linewidth = 0.01) +  # VERY thin black outline
  scale_fill_gradient(low = "white", high = "firebrick4", na.value = "grey90") +
  coord_equal() +
  theme_void() +
  labs(title = "Pomc Expression - Sample 992", fill = "Expression")
p
ggsave(file.path(output_dir, "Pomc_992_outlined.pdf"), p, width = 14, height = 12)
ggsave(file.path(output_dir, "Pomc_992_outlined.png"), p, width = 14, height = 12, dpi = 900)

cat("Done!\n")

# Look at cells (Run after loading object)
# cells per treatment × mouse
table(merged_filt$treatment, merged_filt$mouse_id)
head(merged_filt@meta.data)

# Create a combined mouse × treatment metadata column
merged_filt$mouse_treatment <- paste(merged_filt$mouse_id,
                                     merged_filt$treatment,
                                     sep = "_")

# Make it a factor (optional but usually helpful)
merged_filt$mouse_treatment <- factor(merged_filt$mouse_treatment)

# Quick sanity check
table(merged_filt$mouse_treatment)

# Basic spatial plot colored by mouse_treatment
SpatialPlot(
  merged_filt,
  group.by = "mouse_treatment",
  pt.size.factor = 1.6
) + scale_fill_viridis_d(option = "plasma") +
  ggtitle("Mouse ID per Visium Image")


# ============================
# QC markers (Control only) by annotated cell types
# ============================

suppressPackageStartupMessages({
  library(Seurat)
  library(dplyr)
  library(tibble)
  library(ggplot2)
})

# -------- Paths (edit if you like) --------
out_dir  <- "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/QC_markers_ctrl"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# -------- 0) Basic checks --------
stopifnot(exists("merged_filt"))
stopifnot("treatment" %in% colnames(merged_filt@meta.data))
stopifnot("cell_type_detailed" %in% colnames(merged_filt@meta.data))

# -------- 1) Subset to CONTROL cells --------
# Handle different spellings just in case (ctrl / Ctrl / control / Control)
ctrl_levels <- c("ctrl")
ctrl <- subset(merged_filt, subset = tolower(treatment) %in% tolower(ctrl_levels))
if (ncol(ctrl) == 0) stop("No control cells found. Check `merged_filt$treatment` values.")

message("Control cells: ", ncol(ctrl))

# Use your annotated cell types as identities
Idents(ctrl) <- "cell_type_detailed"

# Optional: drop very tiny groups that can cause DE hiccups
# (comment out if you want to keep all)
cell_counts <- table(ctrl$cell_type_detailed)
keep_types  <- names(cell_counts)[cell_counts >= 20]  # threshold = 20 cells
if (length(keep_types) < length(cell_counts)) {
  ctrl <- subset(ctrl, subset = cell_type_detailed %in% keep_types)
  Idents(ctrl) <- "cell_type_detailed"
  message("Filtered to cell types with >=20 cells. Remaining types: ",
          paste(levels(Idents(ctrl)), collapse=", "))
}

# -------- 2) FindAllMarkers (control only) --------
# Use standard RNA assay (change to "SCT" if you’re using SCTransform)
DefaultAssay(ctrl) <- DefaultAssay(ctrl)  # keep whatever your object uses (often "RNA" for Visium)

ctrl_markers <- FindAllMarkers(
  ctrl,
  only.pos        = TRUE,   # report upregulated (marker) genes
  min.pct         = 0.25,   # expressed in ≥25% of cells in the group
  logfc.threshold = 0.25,   # ~1.2x fold-change
  test.use        = "wilcox",
  assay           = DefaultAssay(ctrl)
)

# Save full table
out_csv <- file.path(out_dir, "ctrl_FindAllMarkers_by_celltype.csv")
write.csv(ctrl_markers, out_csv, row.names = FALSE)
message("Saved: ", out_csv)

#DOTPLOT
library(Seurat)
library(ggplot2)
library(cowplot)

selected_genes <- c(
  "Agrp", "Npy", "Sst",
  "Pomc", "Cartpt", "Pcsk2",
  "Itih3", "Agt", "Gja1",
  "Cck", "Ptpn3", "Ntng1",
  "Slc13a4", "Aldh1a2", "Islr",
  "Cldn5", "Igfbp7", "Itm2a",
  "Tmem212", "Ccdc153", "Unc5cl",
  "Shank3", "Nsmf", "Prkcd",
  "Nap1l5", "Hap1", "Ahi1",
  "Pmch", "Qrfp", "Rcn1",
  "Avp", "Oxt", "Gpx3",
  "Csf1r", "C1qa", "Hexb",
  "Gpr17", "Pdgfra", "Tnr",
  "Mal", "Cldn11", "Mog",
  "Hcrt", "C1ql3", "Scg2",
  "Pvalb", "Six3", "Gad1"
)

cell_type_order <- c(
  "AGRP+ Neurons (ARC)", "POMC+ Neurons (ARC)", "Astrocytes", "CCK+ Neurons",
  "Choroid Plexus Epithelial", "Endothelial Cells", "Ependymal Cells", "GABAergic Neurons",
  "Glutamatergic Neurons", "MCH Neurons (LHA)", "Magnocellular Neurons (PVN/SON)", "Microglia",
  "Oligodendrocyte Precursors", "Oligodendrocytes", "Orexin/MCH Neurons (LHA)", "Parvalbumin+ Interneurons"
)

treatment_colors <- c("ctrl" = "#4575B4", "DHT" = "#D73027", "DHT+E2" = "#984EA3", "E2" = "#4DAF4A")
celltype_colors <- c("#E41A1C", "#377EB8", "#4DAF4A", "#984EA3", "#FF7F00", "#FFFF33", "#A65628", "#F781BF",
                     "#999999", "#66C2A5", "#FC8D62", "#8DA0CB", "#E78AC3", "#A6D854", "#FFD92F", "#E5C494")
names(celltype_colors) <- cell_type_order

merged_filt$celltype_treatment <- paste0(merged_filt$cell_type_detailed, "_", merged_filt$treatment)

combined_order <- c()
for (ct in cell_type_order) {
  combined_order <- c(combined_order, paste0(ct, "_ctrl"), paste0(ct, "_DHT"), 
                      paste0(ct, "_DHT+E2"), paste0(ct, "_E2"))
}

merged_filt$celltype_treatment <- factor(merged_filt$celltype_treatment, levels = rev(combined_order))

# Create annotation dataframe (reversed to match dotplot)
anno_df <- data.frame(
  y = 1:64,
  treatment = rep(c("E2", "DHT+E2", "DHT", "ctrl"), times = 16),
  celltype = rep(rev(cell_type_order), each = 4)
)

# Treatment bar
p_treat <- ggplot(anno_df, aes(x = 1, y = y, fill = treatment)) +
  geom_tile() +
  scale_fill_manual(values = treatment_colors) +
  scale_y_continuous(limits = c(0.5, 64.5), expand = c(0, 0)) +
  theme_void() +
  theme(legend.position = "none", plot.margin = margin(0,0,0,0))

# Cell type bar
p_cell <- ggplot(anno_df, aes(x = 1, y = y, fill = celltype)) +
  geom_tile() +
  scale_fill_manual(values = celltype_colors) +
  scale_y_continuous(limits = c(0.5, 64.5), expand = c(0, 0)) +
  theme_void() +
  theme(legend.position = "none", plot.margin = margin(0,0,0,0))

# Main dotplot
p_main <- DotPlot(merged_filt, 
                  features = selected_genes, 
                  group.by = "celltype_treatment",
                  cols = c("lightgrey", "red"), 
                  dot.scale = 6,
                  cluster.idents = FALSE) + 
  RotatedAxis() + 
  theme(axis.text.x = element_text(size = 10, face = "italic"), 
        axis.text.y = element_text(size = 7, face = "bold"),
        legend.position = "right",
        plot.margin = margin(5.5, 5.5, 5.5, 2)) + 
  ggtitle("Top 3 Marker Genes per Cell Type Across Treatments") + 
  xlab("") + ylab("")

# Combine
plot_grid(p_treat, p_cell, p_main, nrow = 1, rel_widths = c(0.05, 0.05, 1), align = "h", axis = "tb")


# Create spaial plots for gene expression
merged_filt <- qread(r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\objects\merged_filt_clustered.qs)")
library(Seurat)
library(ggplot2)

# Main function to create gene overlay analysis
create_gene_overlay_analysis <- function(
    seurat_obj,
    gene1,
    gene2,
    base_output_path,
    samples_info = NULL
) {
  
  # Create output directory based on gene names
  output_dir <- file.path(base_output_path, paste0("Overlay_", gene1, "_", gene2))
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("Creating overlay analysis for:", gene1, "vs", gene2, "\n")
  cat("Output directory:", output_dir, "\n")
  cat("════════════════════════════════════════════════════════════════\n")
  
  # Default samples if not provided
  if(is.null(samples_info)) {
    samples_info <- data.frame(
      mouse_id = c("979", "984", "986", "992"),
      treatment = c("DHT", "DHT+E2", "ctrl", "E2"),
      sample_id = c("sample_979_984", "sample_979_984", "sample_992_986", "sample_992_986"),
      label = c("979_DHT", "984_DHT+E2", "986_ctrl", "992_E2"),
      stringsAsFactors = FALSE
    )
  }
  
  # Helper function to calculate bin spacing
  calc_bin_spacing <- function(df) {
    set.seed(123)
    n_sample <- min(500, nrow(df))
    idx <- sample(1:nrow(df), n_sample)
    dists <- sapply(idx, function(i) {
      d <- sqrt((df$x - df$x[i])^2 + (df$y - df$y[i])^2)
      sort(d)[2]
    })
    median(dists)
  }
  
  # Function to create RGB color
  create_rgb_overlay <- function(gene1_expr, gene2_expr) {
    gene1_norm <- (gene1_expr - min(gene1_expr)) / (max(gene1_expr) - min(gene1_expr) + 1e-10)
    gene2_norm <- (gene2_expr - min(gene2_expr)) / (max(gene2_expr) - min(gene2_expr) + 1e-10)
    expression_level <- pmax(gene1_norm, gene2_norm)
    
    red_channel <- gene2_norm + (1 - expression_level)
    green_channel <- gene1_norm + (1 - expression_level)
    blue_channel <- 1 - expression_level
    
    colors <- rgb(red_channel, green_channel, blue_channel)
    return(colors)
  }
  
  # Storage for expression ranges
  all_gene1_ranges <- list()
  all_gene2_ranges <- list()
  
  # Process each sample
  for(i in 1:nrow(samples_info)) {
    
    mouse <- samples_info$mouse_id[i]
    samp_id <- samples_info$sample_id[i]
    label <- samples_info$label[i]
    
    cat("\n════════════════════════════════════════════════════════════════\n")
    cat("Processing:", label, "(mouse:", mouse, ", sample_id:", samp_id, ")\n")
    cat("════════════════════════════════════════════════════════════════\n")
    
    # Get all coordinates for this sample_id
    all_coords <- GetTissueCoordinates(seurat_obj, image = samp_id)
    
    # Get metadata for these coordinates
    meta <- seurat_obj@meta.data[rownames(all_coords), ]
    
    # Filter to only spots from this specific mouse
    keep_spots <- rownames(meta)[meta$mouse_id == mouse]
    coords <- all_coords[keep_spots, ]
    
    cat("Total spots in sample_id:", nrow(all_coords), "\n")
    cat("Filtered to", nrow(coords), "spots from mouse", mouse, "\n")
    
    coords$barcode <- rownames(coords)
    
    # Get expression data
    gene_data <- FetchData(seurat_obj, vars = c(gene1, gene2), cells = rownames(coords))
    gene_data$barcode <- rownames(gene_data)
    
    # Merge
    sample_data <- merge(coords, gene_data, by = "barcode")
    
    cat("Final bins:", nrow(sample_data), "\n")
    cat(gene1, "range:", round(min(sample_data[[gene1]]), 3), "to", 
        round(max(sample_data[[gene1]]), 3), "\n")
    cat(gene2, "range:", round(min(sample_data[[gene2]]), 3), "to", 
        round(max(sample_data[[gene2]]), 3), "\n")
    
    # Store ranges
    all_gene1_ranges[[label]] <- range(sample_data[[gene1]])
    all_gene2_ranges[[label]] <- range(sample_data[[gene2]])
    
    # Calculate spacing
    bin_spacing <- calc_bin_spacing(sample_data)
    half_size <- bin_spacing * 0.52
    
    # Create colors
    sample_data$color <- create_rgb_overlay(sample_data[[gene1]], sample_data[[gene2]])
    
    # Create polygons efficiently
    cat("Creating polygons...\n")
    x_coords <- sample_data$x
    y_coords <- sample_data$y
    
    polygons <- data.frame(
      x = rep(x_coords, each = 5) + rep(c(-half_size, half_size, half_size, -half_size, -half_size), nrow(sample_data)),
      y = rep(y_coords, each = 5) + rep(c(-half_size, -half_size, half_size, half_size, -half_size), nrow(sample_data)),
      id = rep(sample_data$barcode, each = 5),
      color = rep(sample_data$color, each = 5)
    )
    
    # Create plot
    p <- ggplot(polygons, aes(x = x, y = y, group = id)) +
      geom_polygon(aes(fill = color), color = "black", linewidth = 0.01) +
      scale_fill_identity() +
      coord_equal() +
      labs(title = label) +
      theme_void() +
      theme(
        plot.background = element_rect(fill = NA, color = NA),
        panel.background = element_rect(fill = NA, color = NA),
        plot.title = element_text(hjust = 0.5, face = "bold", size = 16),
        plot.margin = margin(10, 10, 10, 10)
      )
    
    # Save immediately
    ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_Overlay_", label, ".pdf")), 
           plot = p, width = 14, height = 12, bg = "transparent")
    ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_Overlay_", label, ".png")), 
           plot = p, width = 14, height = 12, dpi = 900, bg = "transparent")
    
    cat("✓ Plot saved for", label, "\n")
    
    # Clear memory
    rm(p, polygons, sample_data, gene_data, coords, all_coords, meta)
    gc(verbose = FALSE)
  }
  
  # Calculate global expression ranges
  global_gene1_range <- range(unlist(all_gene1_ranges))
  global_gene2_range <- range(unlist(all_gene2_ranges))
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("Creating scales...\n")
  cat("Global expression ranges:\n")
  cat(gene1, ":", round(global_gene1_range[1], 3), "to", round(global_gene1_range[2], 3), "\n")
  cat(gene2, ":", round(global_gene2_range[1], 3), "to", round(global_gene2_range[2], 3), "\n")
  
  # Create quantitative color legend
  n_steps <- 50
  gene1_norm <- seq(0, 1, length.out = n_steps)
  gene2_norm <- seq(0, 1, length.out = n_steps)
  
  legend_data <- expand.grid(gene1_n = gene1_norm, gene2_n = gene2_norm)
  expression_level <- pmax(legend_data$gene1_n, legend_data$gene2_n)
  legend_data$color <- rgb(
    legend_data$gene2_n + (1 - expression_level),
    legend_data$gene1_n + (1 - expression_level),
    1 - expression_level
  )
  
  legend_data$gene1_expr <- legend_data$gene1_n * diff(global_gene1_range) + global_gene1_range[1]
  legend_data$gene2_expr <- legend_data$gene2_n * diff(global_gene2_range) + global_gene2_range[1]
  
  p_legend <- ggplot(legend_data, aes(x = gene2_expr, y = gene1_expr)) +
    geom_tile(aes(fill = color)) +
    scale_fill_identity() +
    scale_x_continuous(
      breaks = seq(global_gene2_range[1], global_gene2_range[2], length.out = 5),
      labels = round(seq(global_gene2_range[1], global_gene2_range[2], length.out = 5), 2)
    ) +
    scale_y_continuous(
      breaks = seq(global_gene1_range[1], global_gene1_range[2], length.out = 5),
      labels = round(seq(global_gene1_range[1], global_gene1_range[2], length.out = 5), 2)
    ) +
    labs(
      x = paste(gene2, "expression (log-normalized)"),
      y = paste(gene1, "expression (log-normalized)"),
      title = "Quantitative Expression Scale"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(hjust = 0.5, face = "bold", size = 16),
      axis.title = element_text(size = 13, face = "bold"),
      axis.text = element_text(size = 11),
      panel.grid.minor = element_blank(),
      panel.border = element_rect(color = "black", fill = NA, linewidth = 1.5),
      plot.background = element_rect(fill = "white", color = NA),
      plot.margin = margin(15, 15, 15, 15)
    ) +
    annotate("text", x = global_gene2_range[1] + 0.05 * diff(global_gene2_range), 
             y = global_gene1_range[2] - 0.05 * diff(global_gene1_range), 
             label = paste(gene1, "only"), color = "black", hjust = 0, 
             fontface = "bold", size = 4.5) +
    annotate("text", x = global_gene2_range[2] - 0.05 * diff(global_gene2_range), 
             y = global_gene1_range[1] + 0.05 * diff(global_gene1_range), 
             label = paste(gene2, "only"), color = "white", hjust = 1, 
             fontface = "bold", size = 4.5) +
    annotate("text", x = global_gene2_range[2] - 0.05 * diff(global_gene2_range), 
             y = global_gene1_range[2] - 0.05 * diff(global_gene1_range), 
             label = "Co-expression", color = "black", hjust = 1, 
             fontface = "bold", size = 4.5) +
    annotate("text", x = global_gene2_range[1] + 0.05 * diff(global_gene2_range), 
             y = global_gene1_range[1] + 0.05 * diff(global_gene1_range), 
             label = "No expression", color = "black", hjust = 0, 
             fontface = "bold", size = 4.5) +
    coord_equal()
  
  ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_QuantitativeScale.pdf")), 
         plot = p_legend, width = 7, height = 7, bg = "white")
  ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_QuantitativeScale.png")), 
         plot = p_legend, width = 7, height = 7, dpi = 300, bg = "white")
  
  # Gene 1 scale bar
  gene1_vals <- seq(global_gene1_range[1], global_gene1_range[2], length.out = 100)
  gene1_norm <- (gene1_vals - global_gene1_range[1]) / diff(global_gene1_range)
  
  df1 <- data.frame(
    x = 1:100,
    y = 1,
    color = rgb(1 - gene1_norm, 1, 1 - gene1_norm)
  )
  
  p1 <- ggplot(df1, aes(x = x, y = y, fill = color)) +
    geom_tile() +
    scale_fill_identity() +
    scale_x_continuous(
      breaks = c(1, 25, 50, 75, 100),
      labels = round(gene1_vals[c(1, 25, 50, 75, 100)], 2)
    ) +
    labs(title = paste(gene1, "Expression Scale"),
         x = "Log-normalized expression") +
    theme_minimal() +
    theme(
      axis.title.y = element_blank(),
      axis.text.y = element_blank(),
      axis.ticks.y = element_blank(),
      panel.grid = element_blank(),
      plot.title = element_text(hjust = 0.5, face = "bold", size = 14),
      axis.title.x = element_text(size = 12, face = "bold"),
      axis.text.x = element_text(size = 10),
      plot.background = element_rect(fill = "white", color = "black", linewidth = 1),
      plot.margin = margin(10, 10, 10, 10)
    )
  
  ggsave(file.path(output_dir, paste0(gene1, "_ScaleBar.pdf")), 
         plot = p1, width = 8, height = 2, bg = "white")
  ggsave(file.path(output_dir, paste0(gene1, "_ScaleBar.png")), 
         plot = p1, width = 8, height = 2, dpi = 300, bg = "white")
  
  # Gene 2 scale bar
  gene2_vals <- seq(global_gene2_range[1], global_gene2_range[2], length.out = 100)
  gene2_norm <- (gene2_vals - global_gene2_range[1]) / diff(global_gene2_range)
  
  df2 <- data.frame(
    x = 1:100,
    y = 1,
    color = rgb(1, 1 - gene2_norm, 1 - gene2_norm)
  )
  
  p2 <- ggplot(df2, aes(x = x, y = y, fill = color)) +
    geom_tile() +
    scale_fill_identity() +
    scale_x_continuous(
      breaks = c(1, 25, 50, 75, 100),
      labels = round(gene2_vals[c(1, 25, 50, 75, 100)], 2)
    ) +
    labs(title = paste(gene2, "Expression Scale"),
         x = "Log-normalized expression") +
    theme_minimal() +
    theme(
      axis.title.y = element_blank(),
      axis.text.y = element_blank(),
      axis.ticks.y = element_blank(),
      panel.grid = element_blank(),
      plot.title = element_text(hjust = 0.5, face = "bold", size = 14),
      axis.title.x = element_text(size = 12, face = "bold"),
      axis.text.x = element_text(size = 10),
      plot.background = element_rect(fill = "white", color = "black", linewidth = 1),
      plot.margin = margin(10, 10, 10, 10)
    )
  
  ggsave(file.path(output_dir, paste0(gene2, "_ScaleBar.pdf")), 
         plot = p2, width = 8, height = 2, bg = "white")
  ggsave(file.path(output_dir, paste0(gene2, "_ScaleBar.png")), 
         plot = p2, width = 8, height = 2, dpi = 300, bg = "white")
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("✓ ALL DONE! Files saved to:\n")
  cat("  ", output_dir, "\n")
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  return(output_dir)
}

# ═══════════════════════════════════════════════════════════════════
# EXAMPLE USAGE
# ═══════════════════════════════════════════════════════════════════

create_gene_overlay_analysis(
  seurat_obj = merged_filt,
  gene1 = "Pomc",
  gene2 = "Agrp",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout"
)

create_gene_overlay_analysis(
  seurat_obj = merged_filt,
  gene1 = "Esr1",
  gene2 = "Ar",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout"
)

create_gene_overlay_analysis(
  seurat_obj = merged_filt,
  gene1 = "Pomc",
  gene2 = "Kiss1r",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout"
)

create_gene_overlay_analysis(
  seurat_obj = merged_filt,
  gene1 = "Pomc",
  gene2 = "Tac2",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout"
)

create_gene_overlay_analysis(
  seurat_obj = merged_filt,
  gene1 = "Pdyn",
  gene2 = "Tac2",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout"
)

# Check metadata
# Show me your metadata structure
head(merged_filt@meta.data, 20)

# Get unique combinations of mouse_id and treatment
unique_combinations <- merged_filt@meta.data %>%
  select(mouse_id, sample_id, any_of(c("treatment", "condition", "group"))) %>%
  distinct() %>%
  arrange(mouse_id)

print(unique_combinations)

# Check how many mice per treatment
table(merged_filt@meta.data$treatment)  # or whatever your treatment column is called


#' Create Expression Distribution Analysis by Treatment Group
#' 
#' This function analyzes the distribution of two genes across treatment groups,
#' pooling biological replicates. It calculates percentages of spots that express:
#' - gene1 only
#' - gene2 only  
#' - both genes (co-expressing)
#' - neither gene
#'
#' @param seurat_obj Seurat object containing spatial transcriptomics data
#' @param gene1 First gene name (character string)
#' @param gene2 Second gene name (character string)
#' @param base_output_path Directory path where output files will be saved
#' @param threshold Expression threshold for defining positive expression (default = 0)
#' @return List containing data frame, plots, and spot counts
#' @examples
#' results <- create_expression_distribution_by_group(
#'   seurat_obj = merged_filt,
#'   gene1 = "Ar",
#'   gene2 = "Esr1",
#'   base_output_path = "path/to/output",
#'   threshold = 0
#' )

create_expression_distribution_by_group <- function(
    seurat_obj,
    gene1,           
    gene2,           
    base_output_path,
    threshold = 0,
    clusters = NULL
) {
  
  # Load required packages
  require(dplyr)
  require(tidyr)
  require(ggplot2)
  require(ggpubr)
  require(rstatix)
  
  # Check if clusters exist
  if(!is.null(clusters)) {
    available_clusters <- unique(seurat_obj@meta.data$cell_type_detailed)
    missing_clusters <- setdiff(clusters, available_clusters)
    
    if(length(missing_clusters) > 0) {
      cat("\n⚠ WARNING: The following clusters were not found:\n")
      cat(paste(missing_clusters, collapse = "\n"), "\n\n")
      cat("Available clusters in your data:\n")
      cat(paste(sort(available_clusters), collapse = "\n"), "\n\n")
      stop("Please check cluster names and try again.")
    }
    
    cat("\n✓ Found all specified clusters in data\n")
  }
  
  # Create output directory
  output_dir <- file.path(base_output_path, paste0("Distribution_by_Treatment_", gene1, "_", gene2))
  if(!is.null(clusters)) {
    cluster_suffix <- paste(gsub("[^[:alnum:]]", "_", clusters), collapse = "_")
    output_dir <- paste0(output_dir, "_", cluster_suffix)
  }
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  
  # Define sample metadata
  samples_info <- data.frame(
    mouse_id = c("979", "TL", "984", "982", "986", "987", "992", "993"),
    treatment = c("DHT", "DHT", "DHT+E2", "DHT+E2", "ctrl", "ctrl", "E2", "E2"),
    sample_id = c("sample_979_984", "sample_TL_982", "sample_979_984", "sample_TL_982",
                  "sample_992_986", "sample_993_987", "sample_992_986", "sample_993_987"),
    stringsAsFactors = FALSE
  )
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("Analyzing:", gene1, "vs", gene2, "\n")
  if(!is.null(clusters)) {
    cat("Filtering to clusters:", paste(clusters, collapse = ", "), "\n")
  }
  cat("Grouping mice by treatment:\n")
  print(samples_info %>% select(treatment, mouse_id, sample_id) %>% arrange(treatment))
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  all_group_results <- list()
  all_mouse_results <- list()
  treatment_groups <- c("ctrl", "DHT", "E2", "DHT+E2")
  
  # Process each treatment group
  for(treatment in treatment_groups) {
    
    cat("\n════════════════════════════════════════════════════════════════\n")
    cat("Processing treatment group:", treatment, "\n")
    cat("════════════════════════════════════════════════════════════════\n")
    
    mice_in_group <- samples_info %>% filter(treatment == !!treatment)
    cat("Mice in this group:", paste(mice_in_group$mouse_id, collapse = ", "), "\n")
    
    combined_spots <- data.frame()
    
    # Loop through each mouse
    for(i in 1:nrow(mice_in_group)) {
      mouse <- mice_in_group$mouse_id[i]
      samp_id <- mice_in_group$sample_id[i]
      
      cat("  Collecting spots from mouse:", mouse, "(sample_id:", samp_id, ")\n")
      
      all_coords <- GetTissueCoordinates(seurat_obj, image = samp_id)
      meta <- seurat_obj@meta.data[rownames(all_coords), ]
      keep_spots <- rownames(meta)[meta$mouse_id == mouse]
      
      # Filter by cluster if specified
      if(!is.null(clusters)) {
        keep_spots <- keep_spots[meta[keep_spots, "cell_type_detailed"] %in% clusters]
      }
      
      coords <- all_coords[keep_spots, ]
      barcodes <- rownames(coords)
      
      if(length(barcodes) > 0) {
        gene_data <- FetchData(seurat_obj, vars = c(gene1, gene2), cells = barcodes)
        gene_data <- as.data.frame(gene_data)
        colnames(gene_data) <- c(gene1, gene2)
        
        cat("    Spots collected:", nrow(gene_data), "\n")
        
        # Calculate percentages for THIS MOUSE (based on ALL cells in cluster)
        total_cells_mouse <- nrow(gene_data)
        gene1_pos <- gene_data[[gene1]] > threshold
        gene2_pos <- gene_data[[gene2]] > threshold
        expressing <- gene1_pos | gene2_pos
        
        gene_data_expr <- gene_data[expressing, ]
        gene1_pos_expr <- gene1_pos[expressing]
        gene2_pos_expr <- gene2_pos[expressing]
        
        categories_mouse <- character(nrow(gene_data_expr))
        categories_mouse[gene1_pos_expr & gene2_pos_expr] <- paste0(gene1, "/", gene2, " co-expressing")
        categories_mouse[gene1_pos_expr & !gene2_pos_expr] <- paste0(gene1, " only")
        categories_mouse[!gene1_pos_expr & gene2_pos_expr] <- paste0(gene2, " only")
        
        category_counts_mouse <- table(categories_mouse)
        
        # NEW: Calculate percentages based on TOTAL cells (including non-expressing)
        mouse_summary <- data.frame(
          category = names(category_counts_mouse),
          n = as.numeric(category_counts_mouse),
          percentage_of_expressing = as.numeric(category_counts_mouse) / sum(category_counts_mouse) * 100,
          percentage_of_total = as.numeric(category_counts_mouse) / total_cells_mouse * 100,  # NEW!
          mouse_id = mouse,
          treatment = treatment,
          total_cells = total_cells_mouse,
          expressing_cells = sum(category_counts_mouse),
          stringsAsFactors = FALSE
        )
        
        all_mouse_results[[paste(treatment, mouse, sep = "_")]] <- mouse_summary
        
        combined_spots <- rbind(combined_spots, gene_data)
      } else {
        cat("    Spots collected: 0\n")
      }
    }
    
    cat("\n  Total spots in", treatment, "group:", nrow(combined_spots), "\n")
    
    if(nrow(combined_spots) == 0) {
      cat("  WARNING: No spots found in this treatment group!\n")
      next
    }
    
    # Classify spots for pooled summary
    total_cells <- nrow(combined_spots)  # NEW: Track total cells
    gene1_positive <- combined_spots[[gene1]] > threshold
    gene2_positive <- combined_spots[[gene2]] > threshold
    expressing_spots <- gene1_positive | gene2_positive
    combined_spots_filtered <- combined_spots[expressing_spots, ]
    gene1_positive <- gene1_positive[expressing_spots]
    gene2_positive <- gene2_positive[expressing_spots]
    
    cat("  Spots expressing at least one gene:", nrow(combined_spots_filtered), "\n")
    cat("  Spots expressing neither gene:", total_cells - nrow(combined_spots_filtered), "\n")
    
    if(nrow(combined_spots_filtered) == 0) {
      cat("  WARNING: No expressing spots found in this treatment group!\n")
      next
    }
    
    categories <- character(nrow(combined_spots_filtered))
    categories[gene1_positive & gene2_positive] <- paste0(gene1, "/", gene2, " co-expressing")
    categories[gene1_positive & !gene2_positive] <- paste0(gene1, " only")
    categories[!gene1_positive & gene2_positive] <- paste0(gene2, " only")
    
    category_counts <- table(categories)
    
    summary_df <- data.frame(
      category = names(category_counts),
      n = as.numeric(category_counts),
      stringsAsFactors = FALSE
    )
    
    # NEW: Two different percentage calculations
    summary_df$percentage_of_expressing <- round(summary_df$n / sum(summary_df$n) * 100, 2)
    summary_df$percentage_of_total <- round(summary_df$n / total_cells * 100, 2)  # Based on ALL cells!
    summary_df$total_cells <- total_cells
    summary_df$expressing_cells <- sum(summary_df$n)
    summary_df$treatment <- treatment
    summary_df$n_mice <- nrow(mice_in_group)
    
    all_group_results[[treatment]] <- summary_df
    
    cat("\n  Expression distribution in", treatment, "group:\n")
    for(j in 1:nrow(summary_df)) {
      cat("    ", summary_df$category[j], ":", summary_df$n[j], 
          "spots (", summary_df$percentage_of_total[j], "% of total,",
          summary_df$percentage_of_expressing[j], "% of expressing)\n")
    }
  }
  
  # Check if any results
  if(length(all_group_results) == 0) {
    stop("\n\n✗ ERROR: No expressing spots found in ANY treatment group!")
  }
  
  # Combine results
  combined_data <- do.call(rbind, all_group_results)
  rownames(combined_data) <- NULL
  combined_data$treatment <- factor(combined_data$treatment, 
                                    levels = c("ctrl", "DHT", "E2", "DHT+E2"))
  
  # Calculate SEM from individual mouse data (using percentage_of_total)
  all_mouse_data <- do.call(rbind, all_mouse_results)
  
  sem_data <- all_mouse_data %>%
    group_by(treatment, category) %>%
    summarise(
      mean_pct_expressing = mean(percentage_of_expressing),
      mean_pct_total = mean(percentage_of_total),
      sem_expressing = sd(percentage_of_expressing) / sqrt(n()),
      sem_total = sd(percentage_of_total) / sqrt(n()),
      n_mice = n(),
      .groups = "drop"
    )
  
  # Merge SEM with combined data
  combined_data <- combined_data %>%
    left_join(sem_data, by = c("treatment", "category"))
  
  # Save summary table
  write.csv(combined_data, 
            file.path(output_dir, paste0(gene1, "_", gene2, "_distribution_by_treatment.csv")), 
            row.names = FALSE)
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("Performing statistical tests...\n")
  cat("════════════════════════════════════════════════════════════════\n")
  
  # Statistical tests
  wide_data <- combined_data %>%
    select(category, treatment, n) %>%
    pivot_wider(names_from = treatment, values_from = n, values_fill = 0)
  
  contingency_table <- as.matrix(wide_data[, -1])
  rownames(contingency_table) <- wide_data$category
  chi_test <- chisq.test(contingency_table)
  
  cat("\nOverall Chi-square test:\n")
  cat("  Chi-squared =", round(chi_test$statistic, 4), "\n")
  cat("  df =", chi_test$parameter, "\n")
  cat("  p-value =", format.pval(chi_test$p.value, digits = 4), "\n")
  
  # Pairwise comparisons
  stat_results <- data.frame()
  categories_list <- unique(combined_data$category)
  
  for(cat in categories_list) {
    cat_data <- combined_data %>% filter(category == cat)
    
    treatments <- c("ctrl", "DHT", "E2", "DHT+E2")
    treatments <- treatments[treatments %in% unique(combined_data$treatment)]
    
    if(length(treatments) < 2) next
    
    for(i in 1:(length(treatments)-1)) {
      for(j in (i+1):length(treatments)) {
        t1 <- treatments[i]
        t2 <- treatments[j]
        
        n1 <- cat_data$n[cat_data$treatment == t1]
        n2 <- cat_data$n[cat_data$treatment == t2]
        total1 <- cat_data$total_cells[cat_data$treatment == t1]
        total2 <- cat_data$total_cells[cat_data$treatment == t2]
        
        if(length(n1) > 0 && length(n2) > 0 && length(total1) > 0 && length(total2) > 0) {
          fisher_mat <- matrix(c(n1, total1 - n1, n2, total2 - n2), nrow = 2)
          fisher_result <- fisher.test(fisher_mat)
          
          stat_results <- rbind(stat_results, data.frame(
            category = cat,
            group1 = t1,
            group2 = t2,
            p.value = fisher_result$p.value,
            p.signif = case_when(
              fisher_result$p.value > 0.05 ~ "ns",
              fisher_result$p.value <= 0.001 ~ "***",
              fisher_result$p.value <= 0.01 ~ "**",
              fisher_result$p.value <= 0.05 ~ "*"
            ),
            stringsAsFactors = FALSE
          ))
        }
      }
    }
  }
  
  if(nrow(stat_results) > 0) {
    stat_results$p.adj <- p.adjust(stat_results$p.value, method = "BH")
    stat_results$p.adj.signif <- case_when(
      stat_results$p.adj > 0.05 ~ "ns",
      stat_results$p.adj <= 0.001 ~ "***",
      stat_results$p.adj <= 0.01 ~ "**",
      stat_results$p.adj <= 0.05 ~ "*"
    )
    
    write.csv(stat_results, 
              file.path(output_dir, paste0(gene1, "_", gene2, "_statistical_tests.csv")), 
              row.names = FALSE)
    
    cat("\nPairwise comparisons saved\n")
  }
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("Creating plots...\n")
  cat("════════════════════════════════════════════════════════════════\n")
  
  # Create color palette
  color_values <- c("#66C2A5", "#FC8D62", "#8DA0CB")
  names(color_values) <- c(
    paste0(gene1, " only"),
    paste0(gene2, " only"),
    paste0(gene1, "/", gene2, " co-expressing")
  )
  
  # ══════════════════════════════════════════════════════════════════════
  # STACKED BAR PLOT - Keep proportions but show actual percentages
  # ══════════════════════════════════════════════════════════════════════
  
  p1 <- ggplot(combined_data, aes(x = treatment, y = percentage_of_expressing, fill = category)) +
    geom_bar(stat = "identity", color = "black", linewidth = 0.4) +
    # NEW: Show percentage_of_total in labels instead of percentage_of_expressing
    geom_text(aes(label = paste0(percentage_of_total, "%")), 
              position = position_stack(vjust = 0.5), 
              size = 3.5, fontface = "bold", color = "black") +
    scale_fill_manual(values = color_values) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
    labs(
      title = paste("Distribution of", gene1, "and", gene2, "Expression by Treatment"),
      subtitle = paste0("Pooled biological replicates (n=2 per group) | Threshold: ", threshold,
                        "\nPercentages show % of ALL cells in cluster (not just expressing cells)",
                        "\nOverall X² = ", round(chi_test$statistic, 2), ", p = ", 
                        format.pval(chi_test$p.value, digits = 3)),
      x = "Treatment Group", 
      y = "Percentage of Expressing Spots (%)",
      fill = "Expression Category"
    ) +
    theme_minimal() +
    theme(
      axis.text.x = element_text(size = 12, face = "bold"),
      axis.text.y = element_text(size = 11),
      axis.title = element_text(size = 14, face = "bold"),
      plot.title = element_text(hjust = 0.5, face = "bold", size = 16),
      plot.subtitle = element_text(hjust = 0.5, size = 9, color = "gray40"),
      legend.title = element_text(size = 12, face = "bold"),
      legend.text = element_text(size = 11),
      legend.position = "right",
      panel.grid.major.x = element_blank(),
      panel.border = element_rect(color = "black", fill = NA, linewidth = 1)
    )
  
  ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_treatment_stacked_barplot.pdf")), 
         plot = p1, width = 10, height = 8, bg = "white")
  ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_treatment_stacked_barplot.png")), 
         plot = p1, width = 10, height = 8, dpi = 300, bg = "white")
  
  # ══════════════════════════════════════════════════════════════════════
  # GROUPED BAR PLOT - Use percentage_of_total with SEM
  # ══════════════════════════════════════════════════════════════════════
  
  treatment_levels <- levels(combined_data$treatment)
  dodge_width <- 0.9
  
  # Prepare data with SEM based on percentage_of_total
  plot_data <- combined_data
  plot_data$sem_total[is.na(plot_data$sem_total)] <- 0
  
  # Create base plot with error bars
  p2 <- ggplot(plot_data, aes(x = category, y = percentage_of_total, fill = treatment)) +
    geom_bar(stat = "identity", position = position_dodge(width = dodge_width), 
             color = "black", linewidth = 0.3) +
    # Add error bars (SEM based on percentage of total)
    geom_errorbar(aes(ymin = percentage_of_total - sem_total, 
                      ymax = percentage_of_total + sem_total),
                  position = position_dodge(width = dodge_width),
                  width = 0.2, linewidth = 0.5) +
    geom_text(aes(label = paste0(round(percentage_of_total, 1), "%")), 
              position = position_dodge(width = dodge_width), 
              vjust = -0.8, size = 3, fontface = "bold") +
    scale_y_continuous(expand = expansion(mult = c(0, 0.25))) +
    scale_fill_brewer(palette = "Set2") +
    labs(
      title = paste("Comparison of", gene1, "and", gene2, "Expression Across Treatments"),
      subtitle = "Mean ± SEM from n=2 biological replicates | Percentages are % of ALL cells in cluster\n* p<0.05, ** p<0.01, *** p<0.001 (FDR)",
      x = "Expression Category", 
      y = "Percentage of Total Cells in Cluster (%)",
      fill = "Treatment"
    ) +
    theme_minimal() +
    theme(
      axis.text.x = element_text(angle = 30, hjust = 1, size = 11, face = "bold"),
      axis.text.y = element_text(size = 11),
      axis.title = element_text(size = 13, face = "bold"),
      plot.title = element_text(hjust = 0.5, face = "bold", size = 14),
      plot.subtitle = element_text(hjust = 0.5, size = 9, color = "gray40"),
      legend.title = element_text(size = 12, face = "bold"),
      legend.text = element_text(size = 10),
      panel.grid.major.x = element_blank(),
      panel.border = element_rect(color = "black", fill = NA, linewidth = 1)
    )
  
  # Add significance brackets
  if(nrow(stat_results) > 0) {
    stat_sig <- stat_results %>% filter(p.adj.signif != "ns")
    
    if(nrow(stat_sig) > 0) {
      max_y <- max(plot_data$percentage_of_total + plot_data$sem_total, na.rm = TRUE)
      y_start <- max_y + 2
      y_step <- 5
      
      stat_plot <- stat_sig
      stat_plot$y.position <- y_start + (seq_len(nrow(stat_plot)) - 1) * y_step
      
      p2 <- p2 + stat_pvalue_manual(
        stat_plot,
        x = "category",
        label = "p.adj.signif",
        y.position = "y.position",
        xmin = "group1",
        xmax = "group2",
        tip.length = 0.02,
        bracket.size = 0.5,
        size = 4,
        vjust = 0.3
      )
    }
  }
  
  ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_treatment_grouped_barplot.pdf")), 
         plot = p2, width = 12, height = 8, bg = "white")
  ggsave(file.path(output_dir, paste0(gene1, "_", gene2, "_treatment_grouped_barplot.png")), 
         plot = p2, width = 12, height = 8, dpi = 300, bg = "white")
  
  # Spot count summary
  count_summary <- data.frame(
    treatment = treatment_levels,
    total_cells = sapply(treatment_levels, function(t) {
      val <- combined_data$total_cells[combined_data$treatment == t][1]
      ifelse(is.na(val), 0, val)
    }),
    expressing_cells = sapply(treatment_levels, function(t) {
      val <- combined_data$expressing_cells[combined_data$treatment == t][1]
      ifelse(is.na(val), 0, val)
    }),
    non_expressing_cells = sapply(treatment_levels, function(t) {
      total <- combined_data$total_cells[combined_data$treatment == t][1]
      expr <- combined_data$expressing_cells[combined_data$treatment == t][1]
      ifelse(is.na(total) || is.na(expr), 0, total - expr)
    }),
    n_mice = sapply(treatment_levels, function(t) {
      val <- combined_data$n_mice[combined_data$treatment == t][1]
      ifelse(is.na(val), 0, val)
    })
  )
  
  write.csv(count_summary, 
            file.path(output_dir, paste0(gene1, "_", gene2, "_spot_counts_by_treatment.csv")), 
            row.names = FALSE)
  
  # Save individual mouse data
  write.csv(all_mouse_data,
            file.path(output_dir, paste0(gene1, "_", gene2, "_individual_mouse_data.csv")),
            row.names = FALSE)
  
  cat("\n✓ Treatment group analysis complete! Files saved to:", output_dir, "\n\n")
  
  return(list(
    data = combined_data,
    mouse_data = all_mouse_data,
    stacked_plot = p1,
    grouped_plot = p2,
    spot_counts = count_summary,
    statistical_tests = if(exists("stat_results") && nrow(stat_results) > 0) stat_results else NULL,
    chi_square_test = chi_test
  ))
}

# See ALL available cluster names
unique(merged_filt@meta.data$cell_type_detailed)

# Or sort them alphabetically
sort(unique(merged_filt@meta.data$cell_type_detailed))

# Check if ARC neurons exist with any variation of the name
grep("ARC", unique(merged_filt@meta.data$cell_type_detailed), value = TRUE)
grep("Pomc", unique(merged_filt@meta.data$cell_type_detailed), value = TRUE)
grep("Agrp", unique(merged_filt@meta.data$cell_type_detailed), value = TRUE)


# Analyze Pomc/Agrp ONLY in ARC neurons
results_ARC <- create_expression_distribution_by_group(
  seurat_obj = merged_filt,
  gene1 = "Pomc",
  gene2 = "Agrp",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout",
  threshold = 0,
  clusters = c("POMC+ Neurons (ARC)", "AGRP+ Neurons (ARC)")
)

# Analyze Pomc/Agrp ONLY in ARC neurons
results_ARC <- create_expression_distribution_by_group(
  seurat_obj = merged_filt,
  gene1 = "Ar",
  gene2 = "Esr1",
  base_output_path = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout",
  threshold = 0,
  clusters = c("POMC+ Neurons (ARC)", "AGRP+ Neurons (ARC)")
)

# View statistical results
print(results_ARC$statistical_tests)
print(results_ARC$chi_square_test)

# ══════════════════════════════════════════════════════════════════════════════
# ACCESSING RESULTS
# ══════════════════════════════════════════════════════════════════════════════

# View master summary
print(results_all_celltypes$summary)

# View summary by cell type
print(results_all_celltypes$summary_by_celltype)

# Check which cell types had most DEGs
top_celltypes <- results_all_celltypes$summary_by_celltype %>%
  arrange(desc(total_degs)) %>%
  head(10)
print(top_celltypes)

# Load specific results - Example: Oligodendrocytes, DHT+E2 vs DHT
oligo_dht_e2_vs_dht <- read.csv("F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/Pairwise_By_CellType/Oligodendrocytes/DGE/wilcox/DGE_DHT+E2_vs_DHT.csv")
head(oligo_dht_e2_vs_dht)

# Get top 10 downregulated genes in oligodendrocytes
top_down <- oligo_dht_e2_vs_dht %>%
  filter(avg_log2FC < 0) %>%
  arrange(p_val_adj) %>%
  head(10) %>%
  select(gene, avg_log2FC, p_val_adj, pct.1, pct.2)
print(top_down)

# Load ORA results
ora_down <- read.csv("F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/Pairwise_By_CellType/Oligodendrocytes/ORA/DOWN/ORA_DOWN_DHT+E2_vs_DHT.csv")

# Top GO terms
top_go <- ora_down %>%
  filter(source == "GO:BP") %>%
  arrange(FDR) %>%
  head(5) %>%
  select(term_name, FDR, intersection_size)
print(top_go)

# ══════════════════════════════════════════════════════════════════════════════
# END OF SCRIPT
# ══════════════════════════════════════════════════════════════════════════════

# Check if Tac2 is present in your dataset
"Tac2" %in% rownames(seurat)

# Visualize Tac2 expression on UMAP
FeaturePlot(merged_filt, features = "Tac2", cols = c("lightgrey", "red"))

# Check expression across cell types
VlnPlot(merged_filt, features = "Tac2", group.by = "cell_type_detailed", pt.size = 0)

# See which clusters/cell types express Tac2
DotPlot(merged_filt, features = c("Tac2", "Pdyn", "Kiss1r", "Tacr3"), 
        group.by = "cell_type_detailed") + RotatedAxis()

# Get summary statistics
mean(GetAssayData(seurat, layer = "data")["Tac2", ])
sum(GetAssayData(seurat, layer = "data")["Tac2", ] > 0)  # number of cells expressing Tac2

# Quick summary table
expr <- GetAssayData(merged_filt, layer = "data")

summary_df <- data.frame(
  Cell_Type = names(table(merged_filt$cell_type_detailed)),
  Total_Cells = as.numeric(table(merged_filt$cell_type_detailed)),
  Tac2_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Tac2", merged_filt$cell_type_detailed == ct] > 0)
  }),
  Pdyn_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Pdyn", merged_filt$cell_type_detailed == ct] > 0)
  }),
  Kiss1r_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Kiss1r", merged_filt$cell_type_detailed == ct] > 0)
  }),
  Tacr3_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Tacr3", merged_filt$cell_type_detailed == ct] > 0)
  })
)

print(summary_df)
#write.csv(summary_df, "marker_summary.csv", row.names = FALSE)


# Filter to only control samples and create Kiss1r spatial plots
library(Seurat)
library(ggplot2)

# Subset to only control samples
ctrl_samples <- subset(merged_filt, subset = treatment == "ctrl")

cat("Control samples:\n")
print(table(ctrl_samples$mouse_id))

# Get control sample info
ctrl_info <- data.frame(
  mouse_id = "986",
  treatment = "ctrl",
  sample_id = "sample_992_986",
  label = "986_ctrl",
  stringsAsFactors = FALSE
)

# Simple spatial feature plot for Kiss1r
SpatialFeaturePlot(
  ctrl_samples,
  features = "Kiss1r",
  images = ctrl_info$sample_id,
  pt.size.factor = 1.6,
  alpha = c(0.1, 1)
) + 
  scale_fill_gradientn(colors = c("lightgrey", "yellow", "red")) +
  ggtitle("Kiss1r Expression - Control Sample")

# Save it
ggsave("Kiss1r_spatial_control.pdf", width = 10, height = 8)
ggsave("Kiss1r_spatial_control.png", width = 10, height = 8, dpi = 300)

# Or use your overlay function for Kiss1r with another marker
create_gene_overlay_analysis(
  seurat_obj = ctrl_samples,
  gene1 = "Kiss1r",
  gene2 = "Tac2",  # or "Pdyn" or any other marker
  base_output_path = "Kiss1r_spatial_analysis",
  samples_info = ctrl_info
)

# ══════════════════════════════════════════════════════════════════════════════
# RECLASSIFY TAC2+/PDYN+ CELLS AS KNDy-LIKE
# ══════════════════════════════════════════════════════════════════════════════

# Get expression matrix (normalized data layer)
expr <- GetAssayData(merged_filt, layer = "data")

# Create new metadata column starting from current annotation
merged_filt$cell_type_KNDy_like <- merged_filt$cell_type_detailed

# Identify Tac2+ and Pdyn+ cells (expression > 0)
is_Tac2_pos <- expr["Tac2", ] > 0
is_Pdyn_pos <- expr["Pdyn", ] > 0

# Double-positive cells = KNDy-like
kndy_like_cells <- is_Tac2_pos & is_Pdyn_pos

# Reclassify those cells
merged_filt$cell_type_KNDy_like[kndy_like_cells] <- "Tac2+/Pdyn+ neurons (KNDy-like)"

# ══════════════════════════════════════════════════════════════════════════════
# VERIFY RECLASSIFICATION
# ══════════════════════════════════════════════════════════════════════════════

# Summary of how many cells were reclassified
cat("\nTotal KNDy-like cells identified:", sum(kndy_like_cells), "\n\n")

# Cross-tabulation: original vs new annotation
cat("Cross-tabulation (original cell type vs KNDy-like annotation):\n")
print(table(Original = merged_filt$cell_type_detailed, 
            New = merged_filt$cell_type_KNDy_like))

# Summary of new annotation
cat("\n\nSummary of new cell_type_KNDy_like annotation:\n")
print(table(merged_filt$cell_type_KNDy_like))

# Optional: Save the updated object
qsave(merged_filt, 
      "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/objects/merged_filt_KNDy_reclassified.qs")

cat("\n✓ Reclassification complete!\n")
cat("  Use 'cell_type_KNDy_like' as your cluster_column for downstream analyses\n")

# Get summary statistics
mean(GetAssayData(merged_filt, layer = "data")["Tac2", ])
sum(GetAssayData(merged_filt, layer = "data")["Tac2", ] > 0)  # number of cells expressing Tac2

# Quick summary table
expr <- GetAssayData(merged_filt, layer = "data")

summary_df <- data.frame(
  Cell_Type = names(table(merged_filt$cell_type_detailed)),
  Total_Cells = as.numeric(table(merged_filt$cell_type_detailed)),
  Tac2_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Tac2", merged_filt$cell_type_detailed == ct] > 0)
  }),
  Pdyn_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Pdyn", merged_filt$cell_type_detailed == ct] > 0)
  }),
  Kiss1r_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Kiss1r", merged_filt$cell_type_detailed == ct] > 0)
  }),
  Tacr3_pos = sapply(levels(factor(merged_filt$cell_type_detailed)), function(ct) {
    sum(expr["Tacr3", merged_filt$cell_type_detailed == ct] > 0)
  })
)

print(summary_df)

# ══════════════════════════════════════════════════════════════════════════════
# CELL-TYPE-SPECIFIC PAIRWISE DGE & ORA ANALYSIS
# ══════════════════════════════════════════════════════════════════════════════
# 
# Loops through EACH cell type, then performs all pairwise treatment comparisons
# within that cell type
#
# Structure:
#   For each cell type:
#     For each treatment comparison:
#       - Run DGE
#       - Run ORA
#       - Save results
#       - Clear memory
#
# This approach:
#   ✓ Much more biologically meaningful
#   ✓ Prevents memory errors (small subsets)
#   ✓ Organized output by cell type
#   ✓ Reproducible downsampling if still needed
#
# ══════════════════════════════════════════════════════════════════════════════
# Load file
merged_filt <- qread(r"(F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/objects/merged_filt_KNDy_reclassified.qs)")

# ══════════════════════════════════════════════════════════════════════════════
# CELL-TYPE-SPECIFIC PAIRWISE DGE & ORA ANALYSIS (FIXED VERSION)
# ══════════════════════════════════════════════════════════════════════════════
# 
# Loops through EACH cell type, then performs all pairwise treatment comparisons
# within that cell type
#
# Structure:
#   For each cell type:
#     For each treatment comparison:
#       - Run DGE
#       - Run ORA
#       - Save results
#       - Clear memory
#
# This approach:
#   ✓ Much more biologically meaningful
#   ✓ Prevents memory errors (small subsets)
#   ✓ Organized output by cell type
#   ✓ Reproducible downsampling if still needed
#
# ══════════════════════════════════════════════════════════════════════════════

# ══════════════════════════════════════════════════════════════════════════════
# CELL-TYPE-SPECIFIC PAIRWISE DGE & ORA ANALYSIS (TREATMENT vs CTRL ONLY)
# ══════════════════════════════════════════════════════════════════════════════

run_celltype_pairwise_dge_ora <- function(
    seurat_obj,
    output_base_dir,
    cluster_column = "cell_type_KNDy_like",
    cell_types = NULL,
    min_cells = 10,
    min_pct = 0.1,
    logfc_threshold = 0,
    pval_threshold_dge = 1,
    pval_threshold_ora = 0.05,
    use_adjusted_pval = TRUE,
    organism = "mmusculus",
    test_use = "wilcox",
    max_cells_per_group = 10000,
    random_seed = 12345
) {
  
  require(Seurat)
  require(dplyr)
  require(gprofiler2)
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("CELL-TYPE-SPECIFIC ALL PAIRWISE DGE & ORA (CTRL AS REFERENCE)\n")
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  # ══════════════════════════════════════════════════════════════════════════
  # SETUP: Sample metadata and treatment groups
  # ══════════════════════════════════════════════════════════════════════════
  
  samples_info <- data.frame(
    mouse_id = c("979", "TL", "984", "982", "986", "987", "992", "993"),
    treatment = c("DHT", "DHT", "DHT+E2", "DHT+E2", "ctrl", "ctrl", "E2", "E2"),
    sample_id = c("sample_979_984", "sample_TL_982", "sample_979_984", "sample_TL_982",
                  "sample_992_986", "sample_993_987", "sample_992_986", "sample_993_987"),
    stringsAsFactors = FALSE
  )
  
  seurat_obj$treatment_group <- seurat_obj$mouse_id
  for (i in 1:nrow(samples_info)) {
    seurat_obj$treatment_group[seurat_obj$mouse_id == samples_info$mouse_id[i]] <- 
      samples_info$treatment[i]
  }
  
  treatment_groups <- unique(seurat_obj$treatment_group)
  treatment_groups <- treatment_groups[!is.na(treatment_groups)]
  
  # ══════════════════════════════════════════════════════════════════════════
  # GENERATE ALL PAIRWISE COMPARISONS (CTRL ALWAYS AS GROUP2/REFERENCE)
  # ══════════════════════════════════════════════════════════════════════════
  
  # Generate all pairwise combinations
  all_combos <- combn(treatment_groups, 2, simplify = FALSE)
  
  # Rearrange so ctrl is always group2 (reference) when present
  pairwise_list <- lapply(all_combos, function(pair) {
    if ("ctrl" %in% pair) {
      # ctrl as group2 (reference)
      if (pair[1] == "ctrl") {
        c(pair[2], pair[1])  # Swap
      } else {
        pair  # Already correct
      }
    } else {
      # Non-ctrl vs non-ctrl: keep alphabetical order
      sort(pair)
    }
  })
  
  # Convert to matrix format (2 rows x N comparisons)
  pairwise_combos <- do.call(cbind, pairwise_list)
  rownames(pairwise_combos) <- c("group1", "group2")
  
  n_comparisons_global <- ncol(pairwise_combos)
  
  if (is.null(cell_types)) {
    cell_types <- unique(seurat_obj@meta.data[[cluster_column]])
    cell_types <- cell_types[!is.na(cell_types)]
    cat("Analyzing ALL cell types found in", cluster_column, "\n")
  } else {
    cat("Analyzing specified cell types only\n")
  }
  
  cat("\nCell types to analyze:", length(cell_types), "\n")
  cat("Treatment groups in data:", paste(treatment_groups, collapse = ", "), "\n")
  cat("Total pairwise comparisons per cell type:", n_comparisons_global, "\n")
  cat("Comparisons:\n")
  for(j in 1:ncol(pairwise_combos)) {
    cat("  ", pairwise_combos[1,j], "vs", pairwise_combos[2,j], "\n")
  }
  cat("\n")
  
  dir.create(output_base_dir, recursive = TRUE, showWarnings = FALSE)
  
  master_summary_file <- file.path(output_base_dir, "MASTER_SUMMARY_all_celltypes.csv")
  master_summary <- data.frame()
  
  # ══════════════════════════════════════════════════════════════════════════
  # OUTER LOOP: ITERATE THROUGH EACH CELL TYPE
  # ══════════════════════════════════════════════════════════════════════════
  
  for (ct_idx in seq_along(cell_types)) {
    
    current_celltype <- cell_types[ct_idx]
    
    cat("\n\n")
    cat("████████████████████████████████████████████████████████████████\n")
    cat("CELL TYPE", ct_idx, "of", length(cell_types), ":", current_celltype, "\n")
    cat("████████████████████████████████████████████████████████████████\n\n")
    
    gc(verbose = FALSE)
    
    tryCatch({
      
      celltype_subset <- subset(seurat_obj, subset = !!sym(cluster_column) == current_celltype)
      
      cat("Total cells in", current_celltype, ":", ncol(celltype_subset), "\n")
      cat("Cells per treatment:\n")
      print(table(celltype_subset$treatment_group))
      cat("\n")
      
      min_cells_available <- min(table(celltype_subset$treatment_group))
      if (min_cells_available < min_cells) {
        cat("⚠ Skipping", current_celltype, "- insufficient cells (min:", min_cells_available, ")\n")
        next
      }
      
      clean_ct_name <- gsub("[^[:alnum:]_]", "_", current_celltype)
      clean_ct_name <- gsub("_+", "_", clean_ct_name)
      
      ct_output_dir <- file.path(output_base_dir, clean_ct_name)
      ct_dge_dir <- file.path(ct_output_dir, "DGE", test_use)
      ct_ora_dir <- file.path(ct_output_dir, "ORA")
      dir.create(ct_dge_dir, recursive = TRUE, showWarnings = FALSE)
      dir.create(ct_ora_dir, recursive = TRUE, showWarnings = FALSE)
      
      n_comparisons <- ncol(pairwise_combos)
      cat("Running", n_comparisons, "pairwise comparisons for", current_celltype, "\n\n")
      
      ct_summary <- data.frame()
      
      # ────────────────────────────────────────────────────────────────
      # INNER LOOP: ALL PAIRWISE COMPARISONS
      # ────────────────────────────────────────────────────────────────
      
      for (i in 1:n_comparisons) {
        
        gc(verbose = FALSE)
        
        group1 <- pairwise_combos[1, i]
        group2 <- pairwise_combos[2, i]
        comparison_name <- paste(group1, "vs", group2, sep = "_")
        
        cat("════════════════════════════════════════════════════════════════\n")
        cat("Comparison", i, "/", n_comparisons, ":", comparison_name, "\n")
        cat("════════════════════════════════════════════════════════════════\n")
        
        summary_row <- data.frame(
          cell_type = current_celltype,
          comparison = comparison_name,
          group1 = group1,
          group2 = group2,
          n_cells_g1_original = 0,
          n_cells_g2_original = 0,
          n_cells_g1_used = 0,
          n_cells_g2_used = 0,
          downsampled = "no",
          n_deg_up = 0,
          n_deg_down = 0,
          n_deg_total = 0,
          n_ora_up = 0,
          n_ora_down = 0,
          status = "failed",
          stringsAsFactors = FALSE
        )
        
        tryCatch({
          
          all_cells_g1 <- colnames(celltype_subset)[celltype_subset$treatment_group == group1]
          all_cells_g2 <- colnames(celltype_subset)[celltype_subset$treatment_group == group2]
          
          summary_row$n_cells_g1_original <- length(all_cells_g1)
          summary_row$n_cells_g2_original <- length(all_cells_g2)
          
          cat("  ", group1, ":", length(all_cells_g1), "cells (original)\n")
          cat("  ", group2, ":", length(all_cells_g2), "cells (original)\n")
          
          if (length(all_cells_g1) == 0 || length(all_cells_g2) == 0) {
            cat("  ⚠ Skipping:", comparison_name, "- one of the groups has 0 cells\n")
            summary_row$status <- "skipped_zero_cells"
            ct_summary <- rbind(ct_summary, summary_row)
            next
          }
          
          if (length(all_cells_g1) > max_cells_per_group) {
            set.seed(random_seed)
            all_cells_g1 <- sample(all_cells_g1, max_cells_per_group)
            summary_row$downsampled <- "yes"
            cat("  ⚠ Downsampled", group1, "to", max_cells_per_group, "\n")
          }
          
          if (length(all_cells_g2) > max_cells_per_group) {
            set.seed(random_seed)
            all_cells_g2 <- sample(all_cells_g2, max_cells_per_group)
            summary_row$downsampled <- "yes"
            cat("  ⚠ Downsampled", group2, "to", max_cells_per_group, "\n")
          }
          
          summary_row$n_cells_g1_used <- length(all_cells_g1)
          summary_row$n_cells_g2_used <- length(all_cells_g2)
          
          cat("  Using:", length(all_cells_g1), "vs", length(all_cells_g2), "cells\n")
          
          if (length(all_cells_g1) < min_cells || length(all_cells_g2) < min_cells) {
            cat("  ⚠ Skipping:", comparison_name, "- too few cells\n")
            summary_row$status <- "skipped_low_cells"
            ct_summary <- rbind(ct_summary, summary_row)
            next
          }
          
          subset_cells <- c(all_cells_g1, all_cells_g2)
          comp_obj <- subset(celltype_subset, cells = subset_cells)
          Idents(comp_obj) <- comp_obj$treatment_group
          
          cat("\n  Running FindMarkers (", group1, " vs ", group2, ")\n", sep = "")
          
          # ────────────────────────────────────────────────────────────
          # DIFFERENTIAL EXPRESSION
          # ────────────────────────────────────────────────────────────
          
          dge <- FindMarkers(
            object = comp_obj,
            ident.1 = group1,
            ident.2 = group2,
            test.use = test_use,
            min.pct = min_pct,
            logfc.threshold = logfc_threshold,
            assay = "RNA",
            only.pos = FALSE,
            return.thresh = 1,
            verbose = FALSE
          )
          
          dge$gene <- rownames(dge)
          dge$comparison <- comparison_name
          dge$cell_type <- current_celltype
          dge$group1 <- group1
          dge$group2 <- group2
          
          # ────────────────────────────────────────────────────────────
          # ADD LINEAR FC AND MEAN/SD EXPRESSION
          # ────────────────────────────────────────────────────────────
          
          dge$linear_FC <- ifelse(dge$avg_log2FC >= 0,
                                  2^dge$avg_log2FC,
                                  -1 / (2^abs(dge$avg_log2FC)))
          
          expr_data <- GetAssayData(comp_obj, layer = "data", assay = "RNA")
          genes_in_dge <- dge$gene
          
          dge$mean_expr_group1 <- sapply(genes_in_dge, function(g) {
            mean(expr_data[g, all_cells_g1], na.rm = TRUE)
          })
          
          dge$mean_expr_group2 <- sapply(genes_in_dge, function(g) {
            mean(expr_data[g, all_cells_g2], na.rm = TRUE)
          })
          
          dge$sd_expr_group1 <- sapply(genes_in_dge, function(g) {
            sd(expr_data[g, all_cells_g1], na.rm = TRUE)
          })
          
          dge$sd_expr_group2 <- sapply(genes_in_dge, function(g) {
            sd(expr_data[g, all_cells_g2], na.rm = TRUE)
          })
          
          # ────────────────────────────────────────────────────────────
          # FILTER AND SAVE DGE
          # ────────────────────────────────────────────────────────────
          
          pval_col <- ifelse(use_adjusted_pval, "p_val_adj", "p_val")
          dge_filt <- dplyr::filter(dge, !!sym(pval_col) < pval_threshold_dge)
          
          summary_row$n_deg_up <- sum(dge_filt$avg_log2FC > 0, na.rm = TRUE)
          summary_row$n_deg_down <- sum(dge_filt$avg_log2FC < 0, na.rm = TRUE)
          summary_row$n_deg_total <- nrow(dge_filt)
          
          cat("  ✓ Found", nrow(dge_filt), "DEGs (", summary_row$n_deg_up, 
              "up,", summary_row$n_deg_down, "down)\n")
          
          dge_file <- file.path(ct_dge_dir, paste0("DGE_", comparison_name, ".csv"))
          write.csv(dge_filt, dge_file, row.names = FALSE)
          
          # ────────────────────────────────────────────────────────────
          # ORA ANALYSIS
          # ────────────────────────────────────────────────────────────
          
          cat("  Running ORA...\n")
          
          up_genes <- dge %>%
            dplyr::filter(!!sym(pval_col) < pval_threshold_ora & avg_log2FC > 0) %>%
            dplyr::pull(gene)
          
          down_genes <- dge %>%
            dplyr::filter(!!sym(pval_col) < pval_threshold_ora & avg_log2FC < 0) %>%
            dplyr::pull(gene)
          
          # ORA UP
          if (length(up_genes) >= 5) {
            cat("    Running ORA for", length(up_genes), "upregulated genes...\n")
            tryCatch({
              ora_up <- gost(
                query = up_genes,
                organism = organism,
                significant = TRUE,
                user_threshold = pval_threshold_ora,
                correction_method = "fdr",
                domain_scope = "annotated",
                sources = c("GO:BP", "GO:MF", "GO:CC", "KEGG", "REAC"),
                evcodes = TRUE
              )
              
              if (!is.null(ora_up) && !is.null(ora_up$result)) {
                ora_up_df <- as.data.frame(ora_up$result)
                
                if ("p_value" %in% names(ora_up_df)) {
                  names(ora_up_df)[names(ora_up_df) == "p_value"] <- "FDR"
                }
                
                all_cols <- names(ora_up_df)
                cols_to_drop <- c("parents", "source_order", "effective_domain_size", 
                                  "query", "precision", "recall")
                cols_to_drop <- cols_to_drop[cols_to_drop %in% all_cols]
                if (length(cols_to_drop) > 0) {
                  ora_up_df <- ora_up_df[, !names(ora_up_df) %in% cols_to_drop]
                }
                
                ora_up_df$comparison <- comparison_name
                ora_up_df$cell_type <- current_celltype
                ora_up_df$direction <- "UP"
                ora_up_df$n_input_genes <- length(up_genes)
                
                ora_file <- file.path(ct_ora_dir, "UP", paste0("ORA_UP_", comparison_name, ".csv"))
                dir.create(dirname(ora_file), recursive = TRUE, showWarnings = FALSE)
                write.csv(ora_up_df, ora_file, row.names = FALSE)
                
                summary_row$n_ora_up <- nrow(ora_up_df)
                cat("    ✓ UP:", nrow(ora_up_df), "enriched terms\n")
                
                rm(ora_up, ora_up_df)
                gc(verbose = FALSE)
              } else {
                cat("    - No enriched terms (UP)\n")
              }
            }, error = function(e) {
              cat("    ⚠ ORA UP error:", e$message, "\n")
            })
          } else {
            cat("    ⚠ Too few UP genes (", length(up_genes), ")\n", sep = "")
          }
          
          # ORA DOWN
          if (length(down_genes) >= 5) {
            cat("    Running ORA for", length(down_genes), "downregulated genes...\n")
            tryCatch({
              ora_down <- gost(
                query = down_genes,
                organism = organism,
                significant = TRUE,
                user_threshold = pval_threshold_ora,
                correction_method = "fdr",
                domain_scope = "annotated",
                sources = c("GO:BP", "GO:MF", "GO:CC", "KEGG", "REAC"),
                evcodes = TRUE
              )
              
              if (!is.null(ora_down) && !is.null(ora_down$result)) {
                ora_down_df <- as.data.frame(ora_down$result)
                
                if ("p_value" %in% names(ora_down_df)) {
                  names(ora_down_df)[names(ora_down_df) == "p_value"] <- "FDR"
                }
                
                all_cols <- names(ora_down_df)
                cols_to_drop <- c("parents", "source_order", "effective_domain_size", 
                                  "query", "precision", "recall")
                cols_to_drop <- cols_to_drop[cols_to_drop %in% all_cols]
                if (length(cols_to_drop) > 0) {
                  ora_down_df <- ora_down_df[, !names(ora_down_df) %in% cols_to_drop]
                }
                
                ora_down_df$comparison <- comparison_name
                ora_down_df$cell_type <- current_celltype
                ora_down_df$direction <- "DOWN"
                ora_down_df$n_input_genes <- length(down_genes)
                
                ora_file <- file.path(ct_ora_dir, "DOWN", paste0("ORA_DOWN_", comparison_name, ".csv"))
                dir.create(dirname(ora_file), recursive = TRUE, showWarnings = FALSE)
                write.csv(ora_down_df, ora_file, row.names = FALSE)
                
                summary_row$n_ora_down <- nrow(ora_down_df)
                cat("    ✓ DOWN:", nrow(ora_down_df), "enriched terms\n")
                
                rm(ora_down, ora_down_df)
                gc(verbose = FALSE)
              } else {
                cat("    - No enriched terms (DOWN)\n")
              }
            }, error = function(e) {
              cat("    ⚠ ORA DOWN error:", e$message, "\n")
            })
          } else {
            cat("    ⚠ Too few DOWN genes (", length(down_genes), ")\n", sep = "")
          }
          
          summary_row$status <- "completed"
          cat("  ✓ Comparison completed\n")
          
          rm(dge, dge_filt, comp_obj, expr_data)
          
        }, error = function(e) {
          cat("  ✗ ERROR:", e$message, "\n")
          summary_row$status <- paste0("error: ", substr(e$message, 1, 100))
        })
        
        ct_summary <- rbind(ct_summary, summary_row)
        
      } # end inner loop
      
      ct_summary_file <- file.path(ct_output_dir, paste0("SUMMARY_", clean_ct_name, ".csv"))
      write.csv(ct_summary, ct_summary_file, row.names = FALSE)
      
      cat("\n✓ Cell type", current_celltype, "completed\n")
      cat("  Summary:", ct_summary_file, "\n")
      
      master_summary <- rbind(master_summary, ct_summary)
      write.csv(master_summary, master_summary_file, row.names = FALSE)
      
      rm(celltype_subset)
      gc(verbose = FALSE)
      
    }, error = function(e) {
      cat("✗ ERROR processing", current_celltype, ":", e$message, "\n")
    })
    
  } # end outer loop
  
  # ══════════════════════════════════════════════════════════════════════════
  # FINAL SUMMARY
  # ══════════════════════════════════════════════════════════════════════════
  
  cat("\n\n")
  cat("████████████████████████████████████████████████████████████████\n")
  cat("ANALYSIS COMPLETE\n")
  cat("████████████████████████████████████████████████████████████████\n\n")
  
  cat("Results:", output_base_dir, "\n")
  cat("Master summary:", master_summary_file, "\n\n")
  
  n_total <- nrow(master_summary)
  n_completed <- sum(master_summary$status == "completed", na.rm = TRUE)
  n_failed <- sum(grepl("error", master_summary$status), na.rm = TRUE)
  n_skipped <- sum(grepl("skipped", master_summary$status), na.rm = TRUE)
  
  cat("Total comparisons:", n_total, "\n")
  cat("  Completed:", n_completed, "\n")
  cat("  Failed:", n_failed, "\n")
  cat("  Skipped:", n_skipped, "\n\n")
  
  cat("Results by cell type:\n")
  ct_summary_table <- master_summary %>%
    dplyr::group_by(cell_type) %>%
    dplyr::summarise(
      n_comparisons = dplyr::n(),
      n_completed = sum(status == "completed"),
      total_degs = sum(n_deg_total),
      .groups = "drop"
    ) %>%
    dplyr::arrange(dplyr::desc(total_degs))
  
  print(ct_summary_table)
  
  return(list(
    summary = master_summary,
    summary_by_celltype = ct_summary_table,
    output_dir = output_base_dir,
    parameters = list(
      cluster_column = cluster_column,
      min_cells = min_cells,
      min_pct = min_pct,
      logfc_threshold = logfc_threshold,
      pval_threshold_dge = pval_threshold_dge,
      pval_threshold_ora = pval_threshold_ora,
      organism = organism,
      test_use = test_use,
      max_cells_per_group = max_cells_per_group,
      random_seed = random_seed,
      use_adjusted_pval = use_adjusted_pval
    )
  ))
}

# ══════════════════════════════════════════════════════════════════════════════
# USAGE EXAMPLES
# ══════════════════════════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────────────────────────
# Example 1: Analyze ALL cell types (RECOMMENDED)
# ──────────────────────────────────────────────────────────────────────────────
# Moderate (likely fine):
library(future)
plan("multisession", workers = 8)
gc()
gc(full = TRUE)

results_all_celltypes <- run_celltype_pairwise_dge_ora(
  seurat_obj = merged_filt,
  output_base_dir = "F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/Dataout/Pairwise_By_CellType_correct_direction_KDnylike",
  cluster_column = "cell_type_KNDy_like",
  cell_types = NULL,              # NULL = analyze all cell types
  min_cells = 10,                 # Min 20 cells per treatment per cell type
  min_pct = 0.1,                  # Gene in 10% of cells
  logfc_threshold = 0,            # 
  pval_threshold_dge = 1,         # Set to 0 to test all genes
  pval_threshold_ora = 0.2,       # Use genes with FDR < 0.1 for ORA
  test_use = "wilcox",            # Wilcoxon test
  max_cells_per_group = 500000,   # Downsample if > 10k cells per group
  random_seed = 12345             # For reproducibility
)

# Color scheme (unchanged)
nature_colors <- c(
  "AGRP+ Neurons (ARC)"            = "#8B4513",  # Saddle brown
  "POMC+ Neurons (ARC)"            = "#DC143C",  # Crimson
  "Magnocellular Neurons (PVN/SON)"= "#4169E1",  # Royal blue
  "Orexin/MCH Neurons (LHA)"       = "#20B2AA",  # Light sea green
  "MCH Neurons (LHA)"              = "#00CED1",  # Dark turquoise
  "Glutamatergic Neurons"          = "#696969",  # Dim gray
  "GABAergic Neurons"              = "#2F4F4F",  # Dark slate gray
  "CCK+ Neurons"                   = "#FFD700",  # Gold
  "Parvalbumin+ Interneurons"      = "#9370DB",  # Medium purple
  "Astrocytes"                     = "#FF8C00",  # Dark orange
  "Oligodendrocytes"               = "#9999CC",  # Periwinkle
  "Oligodendrocyte Precursors"     = "#87CEEB",  # Sky blue
  "Microglia"                      = "#5F9EA0",  # Cadet blue
  "Endothelial Cells"              = "#32CD32",  # Lime green
  "Ependymal Cells"                = "#6B8E23",  # Olive drab
  "Choroid Plexus Epithelial"      = "#8FBC8F",  # Dark sea green
  "Tac2+/Pdyn+ neurons (KNDy-like)"= "#000000"   # New color for KNDy-like
)

# New plot by KNDy-like column (same palette, including KNDy entry)
DimPlot(
  merged_filt,
  group.by   = "cell_type_KNDy_like",
  cols       = nature_colors,
  label      = FALSE,
  repel      = TRUE,
  label.size = 2.5,
  raster     = TRUE
)

# =============================================================================
# COLOR SCHEME (INCLUDING KNDy-LIKE)
# =============================================================================

nature_colors <- c(
  "AGRP+ Neurons (ARC)"             = "#8B4513",
  "POMC+ Neurons (ARC)"             = "#DC143C",
  "Magnocellular Neurons (PVN/SON)" = "#4169E1",
  "Orexin/MCH Neurons (LHA)"        = "#20B2AA",
  "MCH Neurons (LHA)"               = "#00CED1",
  "Glutamatergic Neurons"           = "#696969",
  "GABAergic Neurons"               = "#2F4F4F",
  "CCK+ Neurons"                    = "#FFD700",
  "Parvalbumin+ Interneurons"       = "#9370DB",
  "Astrocytes"                      = "#FF8C00",
  "Oligodendrocytes"                = "#9999CC",
  "Oligodendrocyte Precursors"      = "#87CEEB",
  "Microglia"                       = "#5F9EA0",
  "Endothelial Cells"               = "#32CD32",
  "Ependymal Cells"                 = "#6B8E23",
  "Choroid Plexus Epithelial"       = "#8FBC8F",
  "Tac2+/Pdyn+ neurons (KNDy-like)" = "#000000"
)

# =============================================================================
# PART 1: KNDy-LIKE CELL DISTRIBUTION ACROSS MICE AND GROUPS
# =============================================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════════════╗\n")
cat("║   PART 1: KNDy-LIKE CELL DISTRIBUTION VISUALIZATION               ║\n")
cat("╚════════════════════════════════════════════════════════════════════╝\n\n")

# -----------------------------------------------------------------------------
# 1A. Cell counts by mouse (cell_type_KNDy_like)
# -----------------------------------------------------------------------------
# Define treatment order explicitly
treatment_order <- c("ctrl", "E2", "DHT", "DHT+E2")  # <-- edit to your groups


cat("→ Creating cell distribution by mouse (cell_type_KNDy_like)...\n")

cell_counts_mouse_kndy <- merged_filt@meta.data %>%
  group_by(mouse_id, treatment, cell_type_KNDy_like) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(mouse_id, treatment) %>%
  mutate(percentage = count / sum(count) * 100) %>%
  ungroup() %>%
  mutate(mouse_label = paste0(mouse_id, "\n(", treatment, ")"))

mouse_order_df_kndy <- cell_counts_mouse_kndy %>%
  select(mouse_id, treatment, mouse_label) %>%
  distinct() %>%
  mutate(treatment = factor(treatment, levels = treatment_order)) %>%
  arrange(treatment, mouse_id)

mouse_label_levels_kndy <- mouse_order_df_kndy$mouse_label

cell_counts_mouse_kndy <- cell_counts_mouse_kndy %>%
  mutate(mouse_label = factor(mouse_label, levels = mouse_label_levels_kndy))

# Stacked bar plot - absolute counts
p1_abs_kndy <- ggplot(cell_counts_mouse_kndy,
                      aes(x = mouse_label, y = count, fill = cell_type_KNDy_like)) +
  geom_bar(stat = "identity", width = 0.7) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "KNDy-like Cell Distribution Across Mice (Absolute Counts)",
       x = "Mouse ID (Treatment Group)",
       y = "Number of Cells",
       fill = "Cell Type (KNDy-like)") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

# Stacked bar plot - percentages
p1_pct_kndy <- ggplot(cell_counts_mouse_kndy,
                      aes(x = mouse_label, y = percentage, fill = cell_type_KNDy_like)) +
  geom_bar(stat = "identity", width = 0.7) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "KNDy-like Cell Distribution Across Mice (Percentage)",
       x = "Mouse ID (Treatment Group)",
       y = "Percentage (%)",
       fill = "Cell Type (KNDy-like)") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

cat("  ✓ Mouse distribution (cell_type_KNDy_like) plots created\n\n")

# -----------------------------------------------------------------------------
# 1B. Cell counts by treatment group (cell_type_KNDy_like)
# -----------------------------------------------------------------------------

cat("→ Creating cell distribution by treatment group (cell_type_KNDy_like)...\n")

cell_counts_group_kndy <- merged_filt@meta.data %>%
  group_by(treatment, cell_type_KNDy_like) %>%
  summarise(count = n(), .groups = "drop") %>%
  group_by(treatment) %>%
  mutate(percentage = count / sum(count) * 100) %>%
  ungroup() %>%
  mutate(treatment = factor(treatment, levels = treatment_order))

# Stacked bar plot - absolute counts
p2_abs_kndy <- ggplot(cell_counts_group_kndy,
                      aes(x = treatment, y = count, fill = cell_type_KNDy_like)) +
  geom_bar(stat = "identity", width = 0.6) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "KNDy-like Cell Distribution Across Treatment Groups (Absolute Counts)",
       x = "Treatment Group",
       y = "Number of Cells",
       fill = "Cell Type (KNDy-like)") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 0, hjust = 0.5, size = 11),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

# Stacked bar plot - percentages
p2_pct_kndy <- ggplot(cell_counts_group_kndy,
                      aes(x = treatment, y = percentage, fill = cell_type_KNDy_like)) +
  geom_bar(stat = "identity", width = 0.6) +
  scale_fill_manual(values = nature_colors) +
  labs(title = "KNDy-like Cell Distribution Across Treatment Groups (Percentage)",
       x = "Treatment Group",
       y = "Percentage (%)",
       fill = "Cell Type (KNDy-like)") +
  theme_classic(base_size = 12) +
  theme(axis.text.x = element_text(angle = 0, hjust = 0.5, size = 11),
        legend.position = "right",
        legend.text = element_text(size = 9),
        plot.title = element_text(face = "bold", hjust = 0.5))

cat("  ✓ Treatment group distribution (cell_type_KNDy_like) plots created\n\n")

# -----------------------------------------------------------------------------
# 1C. Heatmap of KNDy-like cell type proportions
# -----------------------------------------------------------------------------

cat("→ Creating proportion heatmap (cell_type_KNDy_like)...\n")

prop_matrix_kndy <- cell_counts_mouse_kndy %>%
  select(mouse_label, cell_type_KNDy_like, percentage) %>%
  distinct() %>%
  pivot_wider(names_from = cell_type_KNDy_like,
              values_from = percentage,
              values_fill = 0)

prop_mat_kndy <- as.matrix(prop_matrix_kndy[ , -1])
rownames(prop_mat_kndy) <- as.character(prop_matrix_kndy$mouse_label)

library(pheatmap)

pheatmap(t(prop_mat_kndy),
         color = colorRampPalette(c("white", "red"))(100),
         cluster_rows = FALSE,
         cluster_cols = FALSE,
         display_numbers = TRUE,
         number_format = "%.1f",
         fontsize = 10,
         fontsize_number = 8,
         main = "KNDy-like Cell Type Proportions Across Mice (%)")

cat("  ✓ Heatmap (cell_type_KNDy_like) created\n\n")


# =============================================================================
# COMPLETE WORKING CODE - PLOTS ALL SELECTED PATHWAYS (UP REGULATION)
# =============================================================================
merged_filt <- qread(r"(F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/objects/merged_filt_KNDy_reclassified.qs)")

# =============================================================================
# COMPLETE SANKEY ANALYSIS - GABAERGIC NEURONS
# =============================================================================

library(tidyxl)
library(dplyr)
library(purrr)
library(readr)
library(ggalluvial)
library(ggplot2)
library(cowplot)
library(scales)

# ─────────────────────────────────────────────────────────────────────────────
# GABAERGIC - DOWN REGULATION
# ─────────────────────────────────────────────────────────────────────────────

# STEP 1: Extract highlighted pathways from Excel
base_dir_gaba_down <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\GABAergic_Neurons\ORA\DOWN)"

ora_xlsx_files_gaba_down <- c(
  file.path(base_dir_gaba_down, "ORA_DOWN_E2_vs_ctrl.xlsx"),
  file.path(base_dir_gaba_down, "ORA_DOWN_DHT+E2_vs_E2.xlsx")
)

get_highlighted_terms <- function(xlsx_path, term_name_col = 8) {
  cells   <- tidyxl::xlsx_cells(xlsx_path, sheets = 1)
  formats <- tidyxl::xlsx_formats(xlsx_path)
  
  rgb_vec <- sapply(formats$local$fill$patternFill$fgColor$rgb, function(x) {
    if (is.null(x) || is.na(x)) return(NA_character_)
    as.character(x)
  }, USE.NAMES = FALSE)
  
  cells %>%
    filter(
      col == term_name_col,
      !is_blank,
      !is.na(local_format_id)
    ) %>%
    mutate(rgb = rgb_vec[local_format_id]) %>%
    filter(!is.na(rgb)) %>%
    pull(character) %>%
    unique()
}

highlighted_by_file_gaba_down <- map(
  ora_xlsx_files_gaba_down,
  ~ get_highlighted_terms(.x, term_name_col = 8)
)

my_pathways_raw_gaba_down <- unique(unlist(highlighted_by_file_gaba_down))
cat("GABAergic DOWN - All highlighted pathways:\n")
print(my_pathways_raw_gaba_down)

# STEP 2: Clean pathway names
nukefix <- function(x) {
  x <- gsub("β", "b", x)
  x <- trimws(x)
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- tolower(x)
  x <- gsub("\\s+", " ", x)
  x
}

# STEP 3: Define pathway groups
pathway_color_groups_gaba_down <- list(
  Synaptic = c(
    "trans-synaptic signaling"
  ),
  Glutamatergic = c(
    "L-glutamate transmembrane transport",
    "glutamatergic synapse",
    "Glutamatergic synapse",
    "glutamate receptor signaling pathway",
    "AMPA glutamate receptor clustering"
  ),
  Vasculogenesis = c(
    "negative regulation of vasculogenesis"
  ),
  Metabolism = c(
    "oxidative phosphorylation"
  )
)

group_colors_gaba_down <- c(
  Synaptic       = "#E69F00",   # Matte amber/gold
  Glutamatergic  = "#D55E00",   # Matte vermillion
  Vasculogenesis = "#009E73",   # Matte green
  Metabolism     = "#56B4E9"    # Matte sky blue
)

# Build pathway colors and ordered list
my_pathway_colors_gaba_down <- character()
my_pathways_ordered_gaba_down <- character()

for (group_name in names(pathway_color_groups_gaba_down)) {
  for (pw in pathway_color_groups_gaba_down[[group_name]]) {
    my_pathway_colors_gaba_down[pw] <- group_colors_gaba_down[group_name]
    my_pathways_ordered_gaba_down <- c(my_pathways_ordered_gaba_down, pw)
  }
}

my_pathways_clean_gaba_down <- unique(nukefix(my_pathways_raw_gaba_down))
my_pathways_gaba_down <- my_pathways_ordered_gaba_down[nukefix(my_pathways_ordered_gaba_down) %in% my_pathways_clean_gaba_down]

cat("\nGABAergic DOWN - Final pathways:\n")
print(my_pathways_gaba_down)

# STEP 4: Sankey function
make_sankey_plot <- function(my_comparison_colors, my_pathway_colors, my_ora_dir, my_pathways, comp_files) {
  
  nukefix <- function(x) {
    x <- gsub("β", "b", x)
    x <- trimws(x)
    x <- iconv(x, to = "ASCII//TRANSLIT")
    x <- tolower(x)
    x <- gsub("\\s+", " ", x)
    x
  }
  
  # *** ADD THIS LINE: Remove case-insensitive duplicates ***
  my_pathways <- my_pathways[!duplicated(nukefix(my_pathways))]
  # *** END ADDITION ***
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("Reading files:\n"); print(comp_files)
  cat("\nPathways:\n"); print(my_pathways)
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  all_links <- list()
  
  for (fname in comp_files) {
    comp <- gsub("\\.csv$", "", fname)
    fpath <- file.path(my_ora_dir, fname)
    
    cat("Processing:", fname, "\n")
    
    if (!file.exists(fpath)) {
      warning("File not found: ", fpath)
      for (p in my_pathways) {
        all_links[[length(all_links)+1]] <- data.frame(
          Comparison = comp, Pathway = nukefix(p), Value = 0.01, stringsAsFactors = FALSE
        )
      }
      next
    }
    
    df <- read_csv(fpath, show_col_types = FALSE)
    
    if (!"term_name" %in% colnames(df)) {
      warning("No 'term_name' column in ", fname)
      for (p in my_pathways) {
        all_links[[length(all_links)+1]] <- data.frame(
          Comparison = comp, Pathway = nukefix(p), Value = 0.01, stringsAsFactors = FALSE
        )
      }
      next
    }
    
    fdr_col <- if ("FDR" %in% colnames(df)) "FDR"
    else if ("hypergeometric.FDR" %in% colnames(df)) "hypergeometric.FDR"
    else if ("hypergeometric FDR" %in% colnames(df)) "hypergeometric FDR"
    else NA
    
    if (is.na(fdr_col)) {
      warning("No FDR column found in ", fname)
      for (p in my_pathways) {
        all_links[[length(all_links)+1]] <- data.frame(
          Comparison = comp, Pathway = nukefix(p), Value = 0.01, stringsAsFactors = FALSE
        )
      }
      next
    }
    
    df <- df %>% filter(!is.na(.data[[fdr_col]]), !is.na(term_name))
    df$Pathway <- nukefix(df$term_name)
    
    for (p in my_pathways) {
      pw <- nukefix(p)
      match_row <- df[df$Pathway == pw, ]
      
      if (nrow(match_row) == 0) {
        cat("  ⚠ '", p, "' NOT FOUND\n", sep = "")
        all_links[[length(all_links)+1]] <- data.frame(
          Comparison = comp, Pathway = pw, Value = 0.01, stringsAsFactors = FALSE
        )
      } else {
        fdr_val <- match_row[[fdr_col]][1]
        cat("  ✓ '", p, "' FOUND (FDR = ", sprintf("%.4f", fdr_val), ")\n", sep = "")
        all_links[[length(all_links)+1]] <- data.frame(
          Comparison = comp, Pathway = pw, Value = -log10(fdr_val) + 1, stringsAsFactors = FALSE
        )
      }
    }
    cat("\n")
  }
  
  sankey_df <- dplyr::bind_rows(all_links)
  sankey_df$Comparison <- factor(sankey_df$Comparison, levels = names(my_comparison_colors))
  sankey_df$Pathway <- factor(sankey_df$Pathway, levels = nukefix(my_pathways))
  
  cat("Total links:", nrow(sankey_df), "\n\n")
  
  if (nrow(sankey_df) == 0) stop("No data to plot.\n")
  
  p_main <- ggplot(sankey_df, aes(axis1 = Comparison, axis2 = Pathway, y = Value)) +
    geom_alluvium(aes(fill = Comparison), width = 1/12, alpha = 0.8) +
    geom_stratum(aes(fill = after_stat(stratum)), width = 1/8, color = "grey") +
    geom_text(stat = "stratum", aes(label = after_stat(stratum)), size = 3.5) +
    scale_x_discrete(limits = c("Comparison", "Pathway"), expand = c(.1, .1)) +
    scale_fill_manual(values = c(my_comparison_colors, my_pathway_colors), breaks = names(my_comparison_colors)) +
    theme_minimal(base_size = 16) +
    theme(axis.text.y = element_blank(), axis.ticks = element_blank(), panel.grid = element_blank(),
          axis.text.x = element_text(size = 14, face = "bold"))
  
  fdr_values <- sankey_df$Value[sankey_df$Value > 0.1]
  legend_vals <- sort(unique(pretty(fdr_values, n = 5)[pretty(fdr_values, n = 5) > 0]), decreasing = TRUE)
  
  rescale_size <- function(x, to = c(3, 10)) {
    rng <- range(x, na.rm = TRUE)
    scales::rescale(x, to = to, from = rng)
  }
  
  dot_sizes <- rescale_size(legend_vals, to = c(3, 10))
  legend_df <- data.frame(
    x = 1, y = seq(50, 38, length.out = length(dot_sizes)),
    y_label = seq(50, 38, length.out = length(dot_sizes)),
    size = dot_sizes, label = paste0("-log10(FDR)+1 = ", sprintf("%.2f", legend_vals))
  )
  
  p_legend <- ggplot(legend_df) +
    geom_point(aes(x = x, y = y, size = size), shape = 21, fill = "steelblue", color = "black", stroke = 0.25) +
    geom_text(aes(x = x + 0.4, y = y_label, label = label), hjust = 0, vjust = 0.5, size = 4) +
    theme_void() + coord_cartesian(clip = "off") + scale_size_identity() +
    scale_x_continuous(limits = c(0.9, 2.5), expand = c(0, 0)) +
    scale_y_continuous(limits = c(0, 110), expand = c(0, 0)) +
    theme(plot.margin = margin(5, 20, 5, 5))
  
  cowplot::plot_grid(p_main, p_legend, rel_widths = c(4.2, 1.2), nrow = 1, axis = "none", align = "none")
}

# STEP 5: Run GABAergic DOWN
my_comparison_colors_gaba_down <- c(
  "ORA_DOWN_E2_vs_ctrl"   = "#C2185B",
  "ORA_DOWN_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_gaba_down <- c(
  "ORA_DOWN_E2_vs_ctrl.csv",
  "ORA_DOWN_DHT+E2_vs_E2.csv"
)

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║          GABAERGIC NEURONS - DOWN REGULATION                  ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

p_gaba_down <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_gaba_down,
  my_pathway_colors = my_pathway_colors_gaba_down,
  my_ora_dir = r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\GABAergic_Neurons\ORA\DOWN)",
  my_pathways = my_pathways_gaba_down,
  comp_files = comp_files_gaba_down
)

print(p_gaba_down)

# ─────────────────────────────────────────────────────────────────────────────
# GABAERGIC - UP REGULATION
# ─────────────────────────────────────────────────────────────────────────────

base_dir_gaba_up <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\GABAergic_Neurons\ORA\UP)"

ora_xlsx_files_gaba_up <- c(
  file.path(base_dir_gaba_up, "ORA_UP_E2_vs_ctrl.xlsx"),
  file.path(base_dir_gaba_up, "ORA_UP_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_gaba_up <- map(ora_xlsx_files_gaba_up, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_gaba_up <- unique(unlist(highlighted_by_file_gaba_up))

cat("\n\nGABAergic UP - All highlighted pathways:\n")
print(my_pathways_raw_gaba_up)

pathway_color_groups_gaba_up <- list(
  Synaptic = c(
    "synaptic signaling",
    "synapse organization"
  ),
  Glutamatergic = c(
    "l-glutamate import across plasma membrane",
    "glutamatergic synapse",
    "Glutamatergic synapse",
    "glutamate:sodium symporter activity",
    "astrocytic glutamate-glutamine uptake and metabolism",
    "unblocking of nmda receptors, glutamate binding and activation"
  ),
  GABAergic = c(
    "synaptic transmission, gabaergic",
    "regulation of synaptic transmission, gabaergic",
    "gamma-aminobutyric acid signaling pathway",
    "gaba-ergic synapse",
    "gaba synthesis, release, reuptake and degradation"
  ),
  Metabolism = c(
    "oxidative phosphorylation",
    "atp synthesis coupled electron transport",
    "electron transport chain",
    "nadh metabolic process",
    "canonical glycolysis",
    "tricarboxylic acid cycle"
  ),
  Vesicle = c(
    "vesicle-mediated transport in synapse"
  ),
  Astrocyte = c(
    "glial cell projection",
    "astrocyte projection"
  )
)

group_colors_gaba_up <- c(
  Synaptic      = "#E69F00",   # Matte amber
  Glutamatergic = "#D55E00",   # Matte vermillion
  GABAergic     = "#0072B2",   # Matte blue
  Metabolism    = "#009E73",   # Matte teal
  Vesicle       = "#CC79A7",   # Matte rose
  Astrocyte     = "#56B4E9"    # Matte sky blue
)


my_pathway_colors_gaba_up <- character()
my_pathways_ordered_gaba_up <- character()

for (group_name in names(pathway_color_groups_gaba_up)) {
  for (pw in pathway_color_groups_gaba_up[[group_name]]) {
    my_pathway_colors_gaba_up[pw] <- group_colors_gaba_up[group_name]
    my_pathways_ordered_gaba_up <- c(my_pathways_ordered_gaba_up, pw)
  }
}

my_pathways_clean_gaba_up <- unique(nukefix(my_pathways_raw_gaba_up))
my_pathways_gaba_up <- my_pathways_ordered_gaba_up[nukefix(my_pathways_ordered_gaba_up) %in% my_pathways_clean_gaba_up]

cat("\nGABAergic UP - Final pathways:\n")
print(my_pathways_gaba_up)

my_comparison_colors_gaba_up <- c(
  "ORA_UP_E2_vs_ctrl"   = "#C2185B",
  "ORA_UP_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_gaba_up <- c(
  "ORA_UP_E2_vs_ctrl.csv",
  "ORA_UP_DHT+E2_vs_E2.csv"
)

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║          GABAERGIC NEURONS - UP REGULATION                    ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

p_gaba_up <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_gaba_up,
  my_pathway_colors = my_pathway_colors_gaba_up,
  my_ora_dir = r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\GABAergic_Neurons\ORA\UP)",
  my_pathways = my_pathways_gaba_up,
  comp_files = comp_files_gaba_up
)

print(p_gaba_up)

# =============================================================================
# COMPLETE SANKEY ANALYSIS - GLUTAMATERGIC NEURONS
# =============================================================================

# ─────────────────────────────────────────────────────────────────────────────
# GLUTAMATERGIC - DOWN REGULATION
# ─────────────────────────────────────────────────────────────────────────────

base_dir_glut_down <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\Glutamatergic_Neurons\ORA\DOWN)"

ora_xlsx_files_glut_down <- c(
  file.path(base_dir_glut_down, "ORA_DOWN_E2_vs_ctrl.xlsx"),
  file.path(base_dir_glut_down, "ORA_DOWN_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_glut_down <- map(ora_xlsx_files_glut_down, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_glut_down <- unique(unlist(highlighted_by_file_glut_down))

cat("\n\nGlutamatergic DOWN - All highlighted pathways:\n")
print(my_pathways_raw_glut_down)

# Define pathway groups for Glutamatergic DOWN
pathway_color_groups_glut_down <- list(
  Synaptic = c(
    "synaptic signaling"
  ),
  Glutamatergic = c(
    "glutamatergic synapse",
    "ampa glutamate receptor complex",
    "glutamate receptor binding"
  ),
  GABAergic = c(
    "gaba synthesis, release, reuptake and degradation"
  ),
  Metabolism = c(
    "oxidative phosphorylation",
    "citrate cycle (tca cycle)"
  )
)

group_colors_glut_down <- c(
  Synaptic      = "#E69F00",   # Matte amber
  Glutamatergic = "#D55E00",   # Matte vermillion
  GABAergic     = "#56B4E9",   # Matte sky blue
  Metabolism    = "#009E73"    # Matte teal
)


my_pathway_colors_glut_down <- character()
my_pathways_ordered_glut_down <- character()

for (group_name in names(pathway_color_groups_glut_down)) {
  for (pw in pathway_color_groups_glut_down[[group_name]]) {
    my_pathway_colors_glut_down[pw] <- group_colors_glut_down[group_name]
    my_pathways_ordered_glut_down <- c(my_pathways_ordered_glut_down, pw)
  }
}

my_pathways_clean_glut_down <- unique(nukefix(my_pathways_raw_glut_down))
my_pathways_glut_down <- my_pathways_ordered_glut_down[nukefix(my_pathways_ordered_glut_down) %in% my_pathways_clean_glut_down]

cat("\nGlutamatergic DOWN - Final pathways:\n")
print(my_pathways_glut_down)

my_comparison_colors_glut_down <- c(
  "ORA_DOWN_E2_vs_ctrl"   = "#C2185B",
  "ORA_DOWN_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_glut_down <- c(
  "ORA_DOWN_E2_vs_ctrl.csv",
  "ORA_DOWN_DHT+E2_vs_E2.csv"
)

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║       GLUTAMATERGIC NEURONS - DOWN REGULATION                 ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

p_glut_down <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_glut_down,
  my_pathway_colors = my_pathway_colors_glut_down,
  my_ora_dir = r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\Glutamatergic_Neurons\ORA\DOWN)",
  my_pathways = my_pathways_glut_down,
  comp_files = comp_files_glut_down
)

print(p_glut_down)

# ─────────────────────────────────────────────────────────────────────────────
# GLUTAMATERGIC - UP REGULATION
# ─────────────────────────────────────────────────────────────────────────────

base_dir_glut_up <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\Glutamatergic_Neurons\ORA\UP)"

ora_xlsx_files_glut_up <- c(
  file.path(base_dir_glut_up, "ORA_UP_E2_vs_ctrl.xlsx"),
  file.path(base_dir_glut_up, "ORA_UP_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_glut_up <- map(ora_xlsx_files_glut_up, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_glut_up <- unique(unlist(highlighted_by_file_glut_up))

cat("\n\nGlutamatergic UP - All highlighted pathways:\n")
print(my_pathways_raw_glut_up)

# Define pathway groups for Glutamatergic UP
pathway_color_groups_glut_up <- list(
  Synaptic = c(
    "chemical synaptic transmission"
  ),
  Glutamatergic = c(
    "ionotropic glutamate receptor signaling pathway",
    "glutamatergic synapse",
    "AMPA glutamate receptor complex",
    "NMDA selective glutamate receptor complex",
    "glutamate receptor binding"
  ),
  Metabolism = c(
    "ATP synthesis coupled electron transport",
    "tricarboxylic acid cycle",
    "glycolytic process through fructose-6-phosphate"
  ),
  Vesicle = c(
    "synaptic vesicle cycle",
    "vesicle organization",
    "synaptic vesicle priming",
    "regulated exocytosis",
    "presynaptic endocytosis",
    "vesicle fusion"
  ),
  Transport = c(
    "axo-dendritic transport",
    "axon ensheathment"
  )
)

group_colors_glut_up <- c(
  Synaptic      = "#E69F00",   # Matte amber
  Glutamatergic = "#D55E00",   # Matte vermillion
  Metabolism    = "#009E73",   # Matte teal
  Vesicle       = "#CC79A7",   # Matte rose
  Transport     = "#0072B2"    # Matte blue
)


my_pathway_colors_glut_up <- character()
my_pathways_ordered_glut_up <- character()

for (group_name in names(pathway_color_groups_glut_up)) {
  for (pw in pathway_color_groups_glut_up[[group_name]]) {
    my_pathway_colors_glut_up[pw] <- group_colors_glut_up[group_name]
    my_pathways_ordered_glut_up <- c(my_pathways_ordered_glut_up, pw)
  }
}

my_pathways_clean_glut_up <- unique(nukefix(my_pathways_raw_glut_up))
my_pathways_glut_up <- my_pathways_ordered_glut_up[nukefix(my_pathways_ordered_glut_up) %in% my_pathways_clean_glut_up]

cat("\nGlutamatergic UP - Final pathways:\n")
print(my_pathways_glut_up)

my_comparison_colors_glut_up <- c(
  "ORA_UP_E2_vs_ctrl"   = "#C2185B",
  "ORA_UP_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_glut_up <- c(
  "ORA_UP_E2_vs_ctrl.csv",
  "ORA_UP_DHT+E2_vs_E2.csv"
)

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║        GLUTAMATERGIC NEURONS - UP REGULATION                  ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

p_glut_up <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_glut_up,
  my_pathway_colors = my_pathway_colors_glut_up,
  my_ora_dir = r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\Glutamatergic_Neurons\ORA\UP)",
  my_pathways = my_pathways_glut_up,
  comp_files = comp_files_glut_up
)

print(p_glut_up)

# =============================================================================
# KNDy NEURONS (Tac2_Pdyn)
# =============================================================================

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║                    KNDy NEURONS ANALYSIS                       ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

# KNDy DOWN
base_dir_kndy_down <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\Tac2_Pdyn_neurons_KNDy_like_\ORA\DOWN)", winslash = "/", mustWork = FALSE)

ora_xlsx_files_kndy_down <- c(
  file.path(base_dir_kndy_down, "ORA_DOWN_E2_vs_ctrl.xlsx"),
  file.path(base_dir_kndy_down, "ORA_DOWN_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_kndy_down <- map(ora_xlsx_files_kndy_down, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_kndy_down <- unique(unlist(highlighted_by_file_kndy_down))

cat("\nKNDy DOWN - Highlighted pathways:\n")
print(my_pathways_raw_kndy_down)

# Define your pathway groups here (modify as needed)
pathway_color_groups_kndy_down <- list(
  Group1 = my_pathways_raw_kndy_down
)

group_colors_kndy_down <- c(
  Group1 = "#E69F00"
)

my_pathway_colors_kndy_down <- character()
for (group_name in names(pathway_color_groups_kndy_down)) {
  for (pw in pathway_color_groups_kndy_down[[group_name]]) {
    my_pathway_colors_kndy_down[pw] <- group_colors_kndy_down[group_name]
  }
}

my_pathways_clean_kndy_down <- unique(nukefix(my_pathways_raw_kndy_down))
my_pathways_kndy_down <- my_pathways_raw_kndy_down[nukefix(my_pathways_raw_kndy_down) %in% my_pathways_clean_kndy_down]

my_comparison_colors_kndy_down <- c(
  "ORA_DOWN_E2_vs_ctrl"   = "#C2185B",
  "ORA_DOWN_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_kndy_down <- c(
  "ORA_DOWN_E2_vs_ctrl.csv",
  "ORA_DOWN_DHT+E2_vs_E2.csv"
)

p_kndy_down <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_kndy_down,
  my_pathway_colors = my_pathway_colors_kndy_down,
  my_ora_dir = r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\Tac2_Pdyn_neurons_KNDy_like_\ORA\DOWN)",
  my_pathways = my_pathways_kndy_down,
  comp_files = comp_files_kndy_down
)

print(p_kndy_down)

# =============================================================================
# POMC NEURONS
# =============================================================================

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║                    POMC NEURONS ANALYSIS                       ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

# POMC DOWN - FIXED
base_dir_pomc_down_read <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\POMC_Neurons_ARC_\ORA\DOWN)", winslash = "/", mustWork = FALSE)

ora_xlsx_files_pomc_down <- c(
  file.path(base_dir_pomc_down_read, "ORA_DOWN_E2_vs_ctrl.xlsx"),
  file.path(base_dir_pomc_down_read, "ORA_DOWN_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_pomc_down <- map(ora_xlsx_files_pomc_down, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_pomc_down <- unique(unlist(highlighted_by_file_pomc_down))

cat("\nPOMC DOWN - Highlighted pathways:\n")
print(my_pathways_raw_pomc_down)

pathway_color_groups_pomc_down <- list(
  Synaptic = c(
    "synaptic vesicle lumen acidification",
    "cell-cell signaling",
    "neuropeptide signaling pathway"
  ),
  Metabolism = c(
    "oxidative phosphorylation"
  ),
  Structural = c(
    "structural constituent of cytoskeleton"
  ),
  Astrocyte = c(
    "astrocyte end-foot"
  ),
  Receptor = c(
    "V1B vasopressin receptor binding"
  )
)

group_colors_pomc_down <- c(
  Synaptic    = "#E69F00",   # Matte amber
  Metabolism  = "#009E73",   # Matte teal
  Structural  = "#CC79A7",   # Matte rose
  Astrocyte   = "#56B4E9",   # Matte sky blue
  Receptor    = "#D55E00"    # Matte vermillion
)

# Build pathway colors and ordered list - EXACTLY LIKE YOUR WORKING CODE
my_pathway_colors_pomc_down <- character()
my_pathways_ordered_pomc_down <- character()

for (group_name in names(pathway_color_groups_pomc_down)) {
  for (pw in pathway_color_groups_pomc_down[[group_name]]) {
    my_pathway_colors_pomc_down[pw] <- group_colors_pomc_down[group_name]
    my_pathways_ordered_pomc_down <- c(my_pathways_ordered_pomc_down, pw)
  }
}

my_pathways_clean_pomc_down <- unique(nukefix(my_pathways_raw_pomc_down))
my_pathways_pomc_down <- my_pathways_ordered_pomc_down[nukefix(my_pathways_ordered_pomc_down) %in% my_pathways_clean_pomc_down]

my_comparison_colors_pomc_down <- c(
  "ORA_DOWN_E2_vs_ctrl"   = "#C2185B",
  "ORA_DOWN_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_pomc_down <- c(
  "ORA_DOWN_E2_vs_ctrl.csv",
  "ORA_DOWN_DHT+E2_vs_E2.csv"
)

p_pomc_down <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_pomc_down,
  my_pathway_colors = my_pathway_colors_pomc_down,
  my_ora_dir = normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\POMC_Neurons_ARC_\ORA\DOWN)", winslash = "/", mustWork = FALSE),
  my_pathways = my_pathways_pomc_down,
  comp_files = comp_files_pomc_down
)

print(p_pomc_down)


# POMC UP
base_dir_pomc_up_read <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\POMC_Neurons_ARC_\ORA\UP)", winslash = "/", mustWork = FALSE)

ora_xlsx_files_pomc_up <- c(
  file.path(base_dir_pomc_up_read, "ORA_UP_E2_vs_ctrl.xlsx"),
  file.path(base_dir_pomc_up_read, "ORA_UP_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_pomc_up <- map(ora_xlsx_files_pomc_up, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_pomc_up <- unique(unlist(highlighted_by_file_pomc_up))

cat("\nPOMC UP - Highlighted pathways:\n")
print(my_pathways_raw_pomc_up)

pathway_color_groups_pomc_up <- list(
  Metabolism = c(
    "oxidative phosphorylation",
    "Oxidative phosphorylation",
    "fructose 1,6-bisphosphate metabolic process",
    "fructose-bisphosphate aldolase activity"
  ),
  Synaptic = c(
    "synaptic vesicle cycle",
    "synaptic vesicle maturation",
    "synaptic vesicle priming",
    "calcium ion transmembrane transport",
    "calcium-ion regulated exocytosis"
  ),
  Behavior = c(
    "aggressive behavior"
  ),
  Receptor = c(
    "V1B vasopressin receptor binding",
    "opioid peptide activity"
  ),
  Cell_Proliferation = c(
    "positive regulation of Schwann cell proliferation"
  )
)

group_colors_pomc_up <- c(
  Metabolism         = "#E69F00",   # Matte amber
  Synaptic           = "#D55E00",   # Matte vermillion
  Behavior           = "#009E73",   # Matte teal
  Receptor           = "#56B4E9",   # Matte sky blue
  Cell_Proliferation = "#CC79A7"    # Matte rose
)


my_pathway_colors_pomc_up <- character()
my_pathways_ordered_pomc_up <- character()

for (group_name in names(pathway_color_groups_pomc_up)) {
  for (pw in pathway_color_groups_pomc_up[[group_name]]) {
    my_pathway_colors_pomc_up[pw] <- group_colors_pomc_up[group_name]
    my_pathways_ordered_pomc_up <- c(my_pathways_ordered_pomc_up, pw)
  }
}

my_pathways_clean_pomc_up <- unique(nukefix(my_pathways_raw_pomc_up))
my_pathways_pomc_up <- my_pathways_ordered_pomc_up[nukefix(my_pathways_ordered_pomc_up) %in% my_pathways_clean_pomc_up]

my_comparison_colors_pomc_up <- c(
  "ORA_UP_E2_vs_ctrl"   = "#C2185B",
  "ORA_UP_DHT+E2_vs_E2" = "#1976D2"
)

comp_files_pomc_up <- c(
  "ORA_UP_E2_vs_ctrl.csv",
  "ORA_UP_DHT+E2_vs_E2.csv"
)

p_pomc_up <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_pomc_up,
  my_pathway_colors = my_pathway_colors_pomc_up,
  my_ora_dir = normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\POMC_Neurons_ARC_\ORA\UP)", winslash = "/", mustWork = FALSE),
  my_pathways = my_pathways_pomc_up,
  comp_files = comp_files_pomc_up
)

print(p_pomc_up)

# =============================================================================
# AGRP NEURONS
# =============================================================================

cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║                    AGRP NEURONS ANALYSIS                       ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n")

# AGRP DOWN
base_dir_agrp_down_read <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\AGRP_Neurons_ARC_\ORA\DOWN)", winslash = "/", mustWork = FALSE)

ora_xlsx_files_agrp_down <- c(
  file.path(base_dir_agrp_down_read, "ORA_DOWN_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_agrp_down <- map(ora_xlsx_files_agrp_down, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_agrp_down <- unique(unlist(highlighted_by_file_agrp_down))

cat("\nAGRP DOWN - Highlighted pathways:\n")
print(my_pathways_raw_agrp_down)

pathway_color_groups_agrp_down <- list(
  Astrocyte_Glia = c(
    "glial cell development",
    "astrocyte development",
    "astrocyte differentiation",
    "astrocyte end-foot",
    "ensheathment of neurons"
  ),
  Synaptic = c(
    "regulation of synaptic plasticity",
    "AMPA selective glutamate receptor signaling pathway"
  ),
  Neuronal_Structure = c(
    "nervous system development",
    "neuron projection"
  ),
  Metabolism = c(
    "homeostatic process",
    "glucose homeostasis",
    "lipid transport"
  ),
  Secretory = c(
    "secretory granule"
  ),
  Receptor = c(
    "vasopressin receptor binding"
  )
)

group_colors_agrp_down <- c(
  Astrocyte_Glia      = "#56B4E9",   # Matte sky blue
  Synaptic            = "#D55E00",   # Matte vermillion
  Neuronal_Structure  = "#E69F00",   # Matte amber
  Metabolism          = "#009E73",   # Matte teal
  Secretory           = "#CC79A7",   # Matte rose
  Receptor            = "#0072B2"    # Deep blue
)

# Build pathway colors and ordered list
my_pathway_colors_agrp_down <- character()
my_pathways_ordered_agrp_down <- character()

for (group_name in names(pathway_color_groups_agrp_down)) {
  for (pw in pathway_color_groups_agrp_down[[group_name]]) {
    my_pathway_colors_agrp_down[pw] <- group_colors_agrp_down[group_name]
    my_pathways_ordered_agrp_down <- c(my_pathways_ordered_agrp_down, pw)
  }
}

my_pathways_clean_agrp_down <- unique(nukefix(my_pathways_raw_agrp_down))
my_pathways_agrp_down <- my_pathways_ordered_agrp_down[nukefix(my_pathways_ordered_agrp_down) %in% my_pathways_clean_agrp_down]

my_comparison_colors_agrp_down <- c(
  "ORA_DOWN_DHT+E2_vs_E2"     = "#C2185B"    # Pink/magenta for antagonism
)

comp_files_agrp_down <- c(
  "ORA_DOWN_DHT+E2_vs_E2.csv"
)

p_agrp_down <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_agrp_down,
  my_pathway_colors = my_pathway_colors_agrp_down,
  my_ora_dir = normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\AGRP_Neurons_ARC_\ORA\DOWN)", winslash = "/", mustWork = FALSE),
  my_pathways = my_pathways_agrp_down,
  comp_files = comp_files_agrp_down
)

print(p_agrp_down)


# AGRP UP
base_dir_agrp_up_read <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\AGRP_Neurons_ARC_\ORA\UP)", winslash = "/", mustWork = FALSE)

ora_xlsx_files_agrp_up <- c(
  file.path(base_dir_agrp_up_read, "ORA_UP_DHT_vs_ctrl.xlsx"),
  file.path(base_dir_agrp_up_read, "ORA_UP_DHT+E2_vs_ctrl.xlsx"),
  file.path(base_dir_agrp_up_read, "ORA_UP_DHT+E2_vs_E2.xlsx")
)

highlighted_by_file_agrp_up <- map(ora_xlsx_files_agrp_up, ~ get_highlighted_terms(.x, term_name_col = 8))
my_pathways_raw_agrp_up <- unique(unlist(highlighted_by_file_agrp_up))

cat("\nAGRP UP - Highlighted pathways:\n")
print(my_pathways_raw_agrp_up)

pathway_color_groups_agrp_up <- list(
  Receptor = c(
    "neuropeptide Y receptor binding"
  ),
  Glutamatergic = c(
    "L-glutamate uniporter activity",
    "L-glutamate transmembrane transporter activity"
  ),
  Metabolism = c(
    "cellular response to hypoxia",
    "intracellular sphingolipid homeostasis"
  )
)

group_colors_agrp_up <- c(
  Receptor       = "#CC79A7",   # Matte rose
  Glutamatergic  = "#D55E00",   # Matte vermillion
  Metabolism     = "#009E73"    # Matte teal
)


my_pathway_colors_agrp_up <- character()
my_pathways_ordered_agrp_up <- character()

for (group_name in names(pathway_color_groups_agrp_up)) {
  for (pw in pathway_color_groups_agrp_up[[group_name]]) {
    my_pathway_colors_agrp_up[pw] <- group_colors_agrp_up[group_name]
    my_pathways_ordered_agrp_up <- c(my_pathways_ordered_agrp_up, pw)
  }
}

my_pathways_clean_agrp_up <- unique(nukefix(my_pathways_raw_agrp_up))
my_pathways_agrp_up <- my_pathways_ordered_agrp_up[nukefix(my_pathways_ordered_agrp_up) %in% my_pathways_clean_agrp_up]

my_comparison_colors_agrp_up <- c(
  "ORA_UP_DHT_vs_ctrl"      = "#7B1FA2",   # Purple for DHT
  #"ORA_UP_E2_vs_ctrl"       = "#388E3C",   # Green for E2
  "ORA_UP_DHT+E2_vs_ctrl"   = "#1976D2",   # Blue for DHT+E2
  "ORA_UP_DHT+E2_vs_E2"     = "#C2185B"    # Pink/magenta for antagonism
)

comp_files_agrp_up <- c(
  "ORA_UP_DHT_vs_ctrl.csv",
  #"ORA_UP_E2_vs_ctrl.csv",
  "ORA_UP_DHT+E2_vs_ctrl.csv",
  "ORA_UP_DHT+E2_vs_E2.csv"
)

p_agrp_up <- make_sankey_plot(
  my_comparison_colors = my_comparison_colors_agrp_up,
  my_pathway_colors = my_pathway_colors_agrp_up,
  my_ora_dir = normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\AGRP_Neurons_ARC_\ORA\UP)", winslash = "/", mustWork = FALSE),
  my_pathways = my_pathways_agrp_up,
  comp_files = comp_files_agrp_up
)

print(p_agrp_up)


cat("\n\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║         ALL ANALYSES COMPLETE (KNDy, AGRP, POMC)             ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n\n")


library(tidyxl)
library(dplyr)
library(readr)
library(ggplot2)

# ===== HELPER FUNCTIONS =====
get_highlighted_terms <- function(xlsx_path, term_name_col = 8) {
  cells   <- tidyxl::xlsx_cells(xlsx_path, sheets = 1)
  formats <- tidyxl::xlsx_formats(xlsx_path)
  rgb_vec <- sapply(formats$local$fill$patternFill$fgColor$rgb, function(x) {
    if (is.null(x) || is.na(x)) return(NA_character_)
    as.character(x)
  }, USE.NAMES = FALSE)
  cells %>%
    filter(col == term_name_col, !is_blank, !is.na(local_format_id)) %>%
    mutate(rgb = rgb_vec[local_format_id]) %>%
    filter(!is.na(rgb)) %>%
    pull(character) %>%
    unique()
}

nukefix <- function(x) {
  x <- gsub("β", "b", x)
  x <- trimws(x)
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- tolower(x)
  x <- gsub("\\s+", " ", x)
  x
}

# ===== MAIN PLOTTING FUNCTION (FLEXIBLE) =====
plot_butterfly <- function(
    base_excel,
    base_csv,
    direction,
    comparisons,  # List of lists with 'name' and 'label'
    cell_type = "Neurons",
    color_palette = NULL
) {
  
  n_comp <- length(comparisons)
  
  # Default color palette if not provided
  if (is.null(color_palette)) {
    default_colors <- c("#D32F2F", "#1976D2", "#388E3C", "#F57C00", "#7B1FA2", "#C2185B")
    color_palette <- default_colors[1:n_comp]
  }
  
  # Initialize empty list to store data frames
  df_list <- list()
  pathway_order <- c()
  
  # Loop through each comparison
  for (i in seq_along(comparisons)) {
    comp <- comparisons[[i]]
    comp_name <- comp$name
    comp_label <- comp$label
    
    # Build file paths
    excel_path <- file.path(base_excel, direction, paste0("ORA_", direction, "_", comp_name, ".xlsx"))
    csv_path <- file.path(base_csv, direction, paste0("ORA_", direction, "_", comp_name, ".csv"))
    
    # Get highlighted terms
    highlighted <- get_highlighted_terms(excel_path)
    cat("Found", length(highlighted), "highlighted pathways in", comp_label, "\n")
    
    # Read and filter data
    df_temp <- read_csv(csv_path, show_col_types = FALSE) %>%
      mutate(term_clean = nukefix(term_name)) %>%
      filter(term_clean %in% nukefix(highlighted)) %>%
      mutate(
        neg_log10_FDR = -log10(FDR), 
        Comparison = comp_label,
        pathway_id = paste0(term_name, "_", comp_label)
      ) %>%
      select(term_name, pathway_id, Comparison, neg_log10_FDR) %>%
      arrange(desc(neg_log10_FDR))
    
    # Store data frame and pathway order
    df_list[[i]] <- df_temp
    pathway_order <- c(pathway_order, df_temp$pathway_id)
  }
  
  # Combine all data frames
  df <- bind_rows(df_list)
  
  # Set factor levels for pathway ordering
  df$pathway_id <- factor(df$pathway_id, levels = rev(pathway_order))
  
  # Create plot
  p <- ggplot(df, aes(x = neg_log10_FDR, y = pathway_id, fill = Comparison)) +
    geom_col(width = 0.7) +
    scale_fill_manual(values = color_palette) +
    scale_y_discrete(labels = function(x) gsub("_.*", "", x)) +
    labs(
      title = paste(cell_type, ":", direction, "Pathways"),
      x = "-log10(FDR)",
      y = NULL
    ) +
    theme_classic(base_size = 12) +
    theme(
      legend.position = "bottom",
      legend.title = element_blank(),
      axis.text.y = element_text(size = 9),
      plot.title = element_text(face = "bold", hjust = 0.5)
    )
  
  return(p)
}

# ===== USAGE =====

# Glutamatergic
base_excel <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\Glutamatergic_Neurons\ORA)"
base_csv <- r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\Glutamatergic_Neurons\ORA)"

# UP Glutamatergic
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "UP",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2 vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "Glutamatergic Neurons"
)

# DOWN Glutamatergic
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "DOWN",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2 vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "Glutamatergic Neurons"
)

# GABAergic
base_excel <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\GABAergic_Neurons\ORA)"
base_csv <- r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\GABAergic_Neurons\ORA)"

# UP GABAergic
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "UP",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2 vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "GABAergic Neurons"
)

# DOWN GABAergic
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "DOWN",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2 vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "GABAergic Neurons"
)

# POMC
base_excel <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\POMC_Neurons_ARC_\ORA)"
base_csv <- r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\POMC_Neurons_ARC_\ORA)"

# UP POMC
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "UP",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2 vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "POMC Neurons"
)

# DOWN POMC
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "DOWN",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2 vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "POMC Neurons"
)

# AgRP
base_excel <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\AGRP_Neurons_ARC_\ORA)"
base_csv <- r"(F:\Mouse Brain-Fahd\Bioinformatics Core\visium_analysis_output\Dataout\Pairwise_By_CellType_correct_direction_KDnylike\AGRP_Neurons_ARC_\ORA)"

# UP AgRP
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "UP",
  comparisons = list(
    list(name = "DHT_vs_ctrl", label = "DHT vs Ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "AgRP Neurons"
)

# DOWN AgRP
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "DOWN",
  comparisons = list(
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "AgRP Neurons"
)

# Astrocytes
base_excel <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\Astrocytes\ORA)"
base_csv <- r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\old_analysis_NO_KDny\Astrocytes\ORA)"

# UP Astrocytes
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "UP",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2_vs_ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "Astrocytes"
)

# DOWN Astrocytes
plot_butterfly(
  base_excel = base_excel,
  base_csv = base_csv,
  direction = "DOWN",
  comparisons = list(
    list(name = "E2_vs_ctrl", label = "E2_vs_ctrl"),
    list(name = "DHT+E2_vs_E2", label = "DHT+E2 vs E2")
  ),
  cell_type = "Astrocytes"
)

###

library(readr)
library(dplyr)
library(ggplot2)
library(ggrepel)

# =============================================================================
# FUNCTION: CREATE VOLCANO PLOT
# =============================================================================

make_volcano_with_pathway_genes <- function(
    dge_dir_or_file,
    selected_genes,
    title = "Volcano Plot",
    fc_cutoff = 0,
    pval_cutoff = 0.05,
    add_top_genes = FALSE,
    top_n = 5,
    xlim = NULL,
    ylim = NULL
) {
  
  # Automatically find CSV file in directory
  if (dir.exists(dge_dir_or_file)) {
    csv_files <- list.files(dge_dir_or_file, pattern = "\\.csv$", full.names = TRUE)
    if (length(csv_files) == 0) stop("No CSV files found in directory")
    dge_file <- csv_files[1]
    cat("✓ Using file:", basename(dge_file), "\n")
  } else {
    dge_file <- dge_dir_or_file
  }
  
  # Copy to temp to avoid Box Sync lock
  temp_file <- file.path(tempdir(), basename(dge_file))
  file.copy(dge_file, temp_file, overwrite = TRUE)
  
  dge <- read_csv(temp_file, show_col_types = FALSE)
  
  # FIX: Replace p-values of 0 with machine epsilon
  min_pval <- .Machine$double.xmin
  
  dge <- dge %>%
    mutate(
      p_val_adj = ifelse(p_val_adj == 0 | p_val_adj < min_pval, min_pval, p_val_adj),
      neg_log10_padj = -log10(p_val_adj),
      significant = p_val_adj < pval_cutoff,
      direction = case_when(
        avg_log2FC > fc_cutoff & significant ~ "Up",
        avg_log2FC < -fc_cutoff & significant ~ "Down",
        TRUE ~ "NS"
      )
    )
  
  cat("✓ Loaded:", nrow(dge), "genes\n")
  cat("X range:", round(range(dge$avg_log2FC, na.rm = TRUE), 2), "\n")
  cat("Y range:", round(range(dge$neg_log10_padj, na.rm = TRUE), 2), "\n\n")
  
  genes_to_label <- selected_genes
  if (add_top_genes) {
    top_up <- dge %>% filter(direction == "Up") %>% arrange(p_val_adj) %>% head(top_n) %>% pull(gene)
    top_down <- dge %>% filter(direction == "Down") %>% arrange(p_val_adj) %>% head(top_n) %>% pull(gene)
    genes_to_label <- unique(c(genes_to_label, top_up, top_down))
  }
  
  dge <- dge %>%
    mutate(
      label = ifelse(gene %in% genes_to_label, gene, NA),
      is_labeled = gene %in% genes_to_label
    )
  
  # Nature-style matte colors
  color_map <- c("Up" = "#C64545", "Down" = "#4682B4", "NS" = "grey70")
  
  p <- ggplot(dge, aes(x = avg_log2FC, y = neg_log10_padj)) +
    # Layer 1: All points
    geom_point(aes(color = direction), size = 1.5, alpha = 0.6) +
    # Layer 2: Black outline for labeled genes
    geom_point(data = dge %>% filter(is_labeled), 
               aes(fill = direction),
               color = "black",
               size = 2.5,
               alpha = 0.8,
               shape = 21,
               stroke = 0.8) +
    scale_color_manual(values = color_map, name = "Regulation",
                       breaks = c("Up", "Down", "NS"),
                       labels = c("Upregulated", "Downregulated", "Not Significant")) +
    scale_fill_manual(values = color_map, guide = "none") +
    geom_vline(xintercept = c(-fc_cutoff, fc_cutoff), linetype = "dashed", color = "grey30") +
    geom_hline(yintercept = -log10(pval_cutoff), linetype = "dashed", color = "grey30") +
    geom_text_repel(
      aes(label = label),
      size = 4.5,                # Balanced size
      color = "black",
      box.padding = 1,           # Moderate spacing
      point.padding = 0.8,       # Moderate clearance
      segment.color = "black",
      segment.size = 0.4,        # Medium line thickness
      max.overlaps = Inf,
      min.segment.length = 0.1,
      direction = "both",
      force = 5,                 # Balanced repulsion
      force_pull = 0.5,
      max.iter = 10000,
      seed = 123,
      na.rm = TRUE
    ) +
    labs(title = title, x = "log2 Fold Change", y = "-log10(Adjusted P-value)") +
    theme_classic(base_size = 20) +
    theme(
      plot.title = element_text(hjust = 0.5, face = "bold", size = 24),
      axis.title = element_text(size = 22),
      axis.text = element_text(size = 18),
      legend.title = element_text(size = 18),
      legend.text = element_text(size = 16),
      legend.position = "right"
    ) +
    scale_x_continuous(limits = xlim) +
    scale_y_continuous(limits = ylim)
  
  return(p)
}

# =============================================================================
# GLUTAMATERGIC NEURONS
# =============================================================================

glut_dge_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\Glutamatergic_Neurons\DGE\wilcox)", winslash = "/", mustWork = FALSE)

# E2 vs ctrl
glut_genes_E2 <- c(
  # Calcium-dependent postsynaptic plasticity
  "Camk2a", "Nrgn", "Pcp4", "Hpcal4", "Ppp3ca", "Prkcb", "Mapk1",
  
  # Dendritic integration
  "Dlg4", "Shank1", "Homer1",
  
  # Postsynaptic glutamate synapse (Dlg4 already included above)
  "Dlgap1", "Gria1", "Gria2", "Grin1", "Grin2b",
  
  # Mitochondrial electron transport chain
  "mt-Nd1", "mt-Nd2", "mt-Nd3", "mt-Nd4", "mt-Nd5", "mt-Nd6",
  "mt-Co1", "mt-Co2", "mt-Co3", "mt-Cytb", "mt-Atp6", "mt-Atp8",
  
  # Perisomatic inhibitory GABAergic (downregulated)
  "Slc6a11", "Gad2", "Stxbp1", "Rab3a", "Cplx1", "Hspa8", "Aldh5a1"
)

volcano_glut_E2 <- make_volcano_with_pathway_genes(
  file.path(glut_dge_dir, "DGE_E2_vs_ctrl.csv"),  # Remove "dge_file ="
  selected_genes = glut_genes_E2,
  title = "Glutamatergic Neurons: E2 vs Ctrl",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1, 1),
  ylim = c(0, 320)
)
volcano_glut_E2

# DHT+E2 vs E2
glut_genes_DHT <- c(
  # Downregulated: Postsynaptic glutamate synapse & calcium signaling/plasticity
  "Dlg4", "Camk2a", "Nrgn", "Grin1", "Grin2b", "Gria1", "Gria2",
  
  # Downregulated: mtETC
  "mt-Nd1", "mt-Co1", "mt-Co3", "mt-Cytb", "mt-Atp6",
  
  # Upregulated: Presynaptic vesicle fusion/priming/synchronization
  "Cplx1", "Rab3a", "Stxbp1", "Snap25", "Dnajc5", "Hspa8",
  
  # Upregulated: Axon stabilization
  "Vamp1", "Slc17a6", "Kcnc3", "Plp1", "Apod", "Cryab", "Car2", "Nefm",
  
  # Upregulated: Glycolysis and TCA cycle
  "Pfkm", "Eno2", "Pkm", "Ldha", "Idh1", "Mdh1", "Cs"
)

volcano_glut_DHT <- make_volcano_with_pathway_genes(
  file.path(glut_dge_dir, "DGE_DHT+E2_vs_E2.csv"),
  selected_genes = glut_genes_DHT,
  title = "Glutamatergic Neurons: DHT+E2 vs E2",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1.3, 1.3),
  ylim = c(0, 350)
)
volcano_glut_DHT

# =============================================================================
# GABAERGIC NEURONS
# =============================================================================

gaba_dge_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\GABAergic_Neurons\DGE\wilcox)", winslash = "/", mustWork = FALSE)

# E2 vs ctrl
gaba_genes_E2 <- c(
  # Upregulated: Postsynaptic glutamate processing
  "Camk2a", "Camk2n1", "Dlg4",
  
  # Upregulated: Astrocyte glutamate-glutamine handling
  "Slc1a2", "Slc1a3", "Glul",
  
  # Upregulated: mtETC
  "mt-Atp6", "mt-Atp8", "mt-Co1", "mt-Co3", "mt-Nd4l", "mt-Nd5",
  
  # Downregulated: Presynaptic vesicle release
  "Cplx1", "Snap25", "Syp", "Vamp1",
  
  # Downregulated: Presynaptic glutamatergic input
  "Slc17a7", "Slc17a6", "Grm1",
  
  # Downregulated: High excitability ion channels
  "Kcnc1", "Kcnc3", "Scn8a", "Atp1a3"
)

volcano_gaba_E2 <- make_volcano_with_pathway_genes(
  file.path(gaba_dge_dir, "DGE_E2_vs_ctrl.csv"),
  selected_genes = gaba_genes_E2,
  title = "GABAergic Neurons: E2 vs Ctrl",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1, 1),
  ylim = c(0, 160)
)
volcano_gaba_E2

# DHT+E2 vs E2
gaba_genes_DHT <- c(
  # Upregulated: Presynaptic vesicle release
  "Snap25", "Stxbp1", "Cplx1", "Rab3a", "Syt1", "Vamp1",
  
  # Upregulated: Presynaptic GABAergic transmission
  "Car2", "Gabrb2", "Slc38a1", "Gabra1", "Kif5b",
  
  # Upregulated: Glycolysis
  "Pfkm", "Pkm", "Pgam1", "Eno2",
  
  # Upregulated: TCA cycle
  "Ogdh", "Idh3a", "Mdh1",
  
  # Upregulated: Nuclear-encoded ETC (nETC)
  "Cox6a1", "Ndufa4", "Ndufa8", "Ndufb10", "Ndufb7", "Ndufc2", "Sdha", "Uqcrc1", "Uqcrfs1",
  
  # Downregulated: Postsynaptic glutamatergic synapse
  "Camk2a", "Dlg4", "Shank3",
  
  # Downregulated: mtETC
  "mt-Atp6", "mt-Co1", "mt-Co3", "mt-Nd1", "mt-Nd5"
)

volcano_gaba_DHT <- make_volcano_with_pathway_genes(
  file.path(gaba_dge_dir, "DGE_DHT+E2_vs_E2.csv"),
  selected_genes = gaba_genes_DHT,
  title = "GABAergic Neurons: DHT+E2 vs E2",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1, 1),
  ylim = c(0, 270)
)
volcano_gaba_DHT

# =============================================================================
# KNDY NEURONS - VOLCANO PLOTS
# =============================================================================
kndy_dge_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\Tac2_Pdyn_neurons_KNDy_like_\DGE\wilcox)", winslash = "/", mustWork = FALSE)

# E2 vs ctrl
kndy_genes_E2 <- c("Tac2", "mt-ND1", "Hcrt", "Avp")

volcano_kndy_E2 <- make_volcano_with_pathway_genes(
  file.path(kndy_dge_dir, "DGE_E2_vs_ctrl.csv"),
  selected_genes = kndy_genes_E2,
  title = "KNDy Neurons: E2 vs Ctrl",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-7, 7),
  ylim = c(0, 10)
)
volcano_kndy_E2

# DHT+E2 vs E2
kndy_genes_DHT <- c("Tac2", "Pdyn", "Baiap3", "Hap1", "Gnai1", "Arpc1a", "Wdr6", "Mbp")

volcano_kndy_DHT <- make_volcano_with_pathway_genes(
  file.path(kndy_dge_dir, "DGE_DHT+E2_vs_E2.csv"),
  selected_genes = kndy_genes_DHT,
  title = "KNDy Neurons: DHT+E2 vs E2",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-10, 10),
  ylim = c(0, 10)
)
volcano_kndy_DHT

# =============================================================================
# POMC NEURONS - VOLCANO PLOTS
# =============================================================================

pomc_dge_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\POMC_Neurons_ARC_\DGE\wilcox)", winslash = "/", mustWork = FALSE)

# E2 vs ctrl
pomc_genes_E2 <- c(
  # Mitochondrial genes
  "mt-Atp6", "mt-Atp8", "mt-Co1", "mt-Co2", "mt-Co3", "mt-Cytb", 
  "mt-Nd1", "mt-Nd2", "mt-Nd3", "mt-Nd4", "mt-Nd4l", "mt-Nd5",
  # Tac2/Cartpt-associated and Ca2+ signaling
  "Tac2", "Cartpt", "Calm2", "Scn1b",
  # V-ATPase subunits and fusion components
  "Atp6v1a", "Atp6v1b2", "Atp6v1c1", "Atp6v1f", "Stxbp1",
  # Cytoskeletal transport
  "Tuba1a", "Tuba1b", "Tubb2a",
  # Astrocytic endfeet and glycolytic
  "Gfap", "Sparc", "Aldoc",
  # Peptidergic fiber-associated
  "Avp", "Penk"
)

volcano_pomc_E2 <- make_volcano_with_pathway_genes(
  file.path(pomc_dge_dir, "DGE_E2_vs_ctrl.csv"),
  selected_genes = pomc_genes_E2,
  title = "POMC Neurons: E2 vs Ctrl",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1.3, 1.3),
  ylim = c(0, 25)
)
volcano_pomc_E2

# DHT+E2 vs E2
pomc_genes_DHT <- c(
  # Core POMC output genes
  "Pomc", "Cartpt", "Vgf",
  # Mitochondrial OXPHOS
  "mt-Co1", "mt-Atp6",
  # V-ATPase subunits
  "Atp6v1a", "Atp6v1b2", "Atp6v1c1", "Atp6v1f",
  # Presynaptic fusion components
  "Stxbp1", "Rab3c", "Syn1", "Cplx1", "Vamp1", "Snap25",
  # Membrane excitability and Ca2+ handling
  "Scn1b", "Hcn2", "Atp2b1", "Camk2n1",
  # Cytoskeletal and neurite-supporting
  "Ncdn", "Ndrg4", "Rtn4", "Stmn1", "Tubb2a",
  # Astrocytic endfeet and glycolytic
  "Gfap", "Sparc", "Aldoc"
)

volcano_pomc_DHT <- make_volcano_with_pathway_genes(
  file.path(pomc_dge_dir, "DGE_DHT+E2_vs_E2.csv"),
  selected_genes = pomc_genes_DHT,
  title = "POMC Neurons: DHT+E2 vs E2",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-5, 5),
  ylim = c(0, 120)
)
volcano_pomc_DHT

# =============================================================================
# AGRP NEURONS - VOLCANO PLOTS
# =============================================================================

agrp_dge_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\AgRP_Neurons_ARC_\DGE\wilcox)", winslash = "/", mustWork = FALSE)

# E2 vs ctrl
agrp_genes_E2 <- c(
  # Mitochondrial OXPHOS
  "mt-Nd5", "mt-Co1",
  # Excitatory peptidergic tone (POMC and KNDy fibers)
  "Cartpt", "Tac2"
)

volcano_agrp_E2 <- make_volcano_with_pathway_genes(
  file.path(agrp_dge_dir, "DGE_E2_vs_ctrl.csv"),
  selected_genes = agrp_genes_E2,
  title = "AgRP Neurons: E2 vs Ctrl",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-3, 3),
  ylim = c(0, 10)
)
volcano_agrp_E2

# DHT+E2 vs E2
agrp_genes_DHT <- c(
  # Mitochondrial OXPHOS
  "mt-Nd5", "mt-Co1",
  # POMC fiber excitatory tone
  "Cartpt",
  # Glutamatergic presynaptic fibers
  "Slc17a6",
  # Oxytocinergic/vasopressinergic (PVN/SON)
  "Oxt", "Avp",
  # POMC-derived processes
  "Pomc",
  # Astrocyte/glia signature
  "Gfap", "Clu", "Mobp", "Plp1", "C4b",
  # AgRP-intrinsic activated state (neuronal activity, Ca2+ plasticity, structural remodeling, mitochondrial support)
  "Rtn4", "Calm2", "Ncdn", "Chchd2"
)

volcano_agrp_DHT <- make_volcano_with_pathway_genes(
  file.path(agrp_dge_dir, "DGE_DHT+E2_vs_E2.csv"),
  selected_genes = agrp_genes_DHT,
  title = "AgRP Neurons: DHT+E2 vs E2",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-10, 10),
  ylim = c(0, 25)
)
volcano_agrp_DHT

# =============================================================================
# Astrocytes NEURONS - VOLCANO PLOTS
# =============================================================================

astro_dge_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\contains_KDnylike\Astrocytes\DGE\wilcox)", winslash = "/", mustWork = FALSE)

# E2 vs ctrl
astro_genes_E2 <- c(
  # Mitochondrial-encoded ETC
  "mt-Cytb", "mt-Co1", "mt-Co2", "mt-Co3", "mt-Nd1", "mt-Nd3", "mt-Nd4l", "mt-Nd5", "mt-Nd6",
  # Glutamate clearance and recycling
  "Slc1a2", "Slc1a3", "Glul",
  # Metabolic/coupling genes
  "Aldoc", "Ucp2", "Aqp4", "Gja1",
  # Presynaptic/neurite transcripts (captured within astrocyte segments)
  "Vamp1", "Snap25", "Stxbp1", "Dnm1", "Bin1"
)

volcano_astro_E2 <- make_volcano_with_pathway_genes(
  file.path(astro_dge_dir, "DGE_E2_vs_ctrl.csv"),
  selected_genes = astro_genes_E2,
  title = "Astrocytes: E2 vs Ctrl",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1, 1),
  ylim = c(0, 100)
)
volcano_astro_E2

# DHT+E2 vs E2
astro_genes_DHT <- c(
  # Mitochondrial-encoded ETC
  "mt-Cytb", "mt-Co1", "mt-Co2", "mt-Co3", "mt-Nd1", "mt-Nd3", "mt-Nd4l", "mt-Nd5", "mt-Nd6",
  # Glutamate uptake and recycling
  "Slc1a2", "Slc1a3", "Glul",
  # Metabolic support
  "Aldoc", "Ucp2", "Aqp4", "Gja1",
  # Presynaptic vesicle cycling and neuritic transcripts
  "Vamp1", "Snap25", "Stxbp1", "Dnm1", "Bin1"
)

volcano_astro_DHT <- make_volcano_with_pathway_genes(
  file.path(astro_dge_dir, "DGE_DHT+E2_vs_E2.csv"),
  selected_genes = astro_genes_DHT,
  title = "Astrocytes: DHT+E2 vs E2",
  add_top_genes = TRUE,
  top_n = 10,
  xlim = c(-1, 1),
  ylim = c(0, 100)
)
volcano_astro_DHT


# =============================================================================
# VIEW AND SAVE
# =============================================================================

volcano_glut_E2
volcano_glut_DHT
volcano_gaba_E2
volcano_gaba_DHT
volcano_pomc_E2
volcano_pomc_DHT
volcano_kndy_E2
volcano_kndy_DHT

output_dir <- normalizePath(r"(C:\Users\mqadir\Box\FMJ lab\2. Papers\PCOS manuscript\Spatial_ORA_DGE\Plotting data)", winslash = "/", mustWork = FALSE)
ggsave(file.path(output_dir, "Volcano_Glutamatergic_E2_vs_ctrl.pdf"), volcano_glut_E2, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_Glutamatergic_DHT+E2_vs_E2.pdf"), volcano_glut_DHT, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_GABAergic_E2_vs_ctrl.pdf"), volcano_gaba_E2, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_GABAergic_DHT+E2_vs_E2.pdf"), volcano_gaba_DHT, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_POMC_E2_vs_ctrl.pdf"), volcano_pomc_E2, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_POMC_DHT+E2_vs_E2.pdf"), volcano_pomc_DHT, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_KNDy_E2_vs_ctrl.pdf"), volcano_kndy_E2, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_KNDy_DHT+E2_vs_E2.pdf"), volcano_kndy_DHT, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_AgRP_E2_vs_ctrl.pdf"), volcano_agrp_E2, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_AgRP_DHT+E2_vs_E2.pdf"), volcano_agrp_DHT, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_Astrocytes_E2_vs_ctrl.pdf"), volcano_astro_E2, width = 10, height = 8)
ggsave(file.path(output_dir, "Volcano_Astrocytes_DHT+E2_vs_E2.pdf"), volcano_astro_DHT, width = 10, height = 8)

# =============================================================================
# COMPLETE WORKING CODE - MODULE SCORES
# =============================================================================
merged_filt <- qread(r"(F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/objects/merged_filt_KNDy_reclassified.qs)")


library(Seurat)
library(ggplot2)
library(dplyr)
library(rstatix)

# ============================================================================
# FUNCTION 1: Add Module Score
# ============================================================================

add_custom_module_score <- function(seurat_obj, gene_list, module_name, ctrl = 50) {
  
  # Add module score
  seurat_obj <- AddModuleScore(
    object = seurat_obj,
    features = list(gene_list),
    name = module_name,
    ctrl = ctrl
  )
  
  # Rename to remove the "1" suffix that AddModuleScore adds
  colnames(seurat_obj@meta.data)[ncol(seurat_obj@meta.data)] <- module_name
  
  cat("Module score added:", module_name, "\n")
  
  return(seurat_obj)
}

# ============================================================================
# FUNCTION 2: Statistical Analysis Across Conditions for a Specific Cell Type
# ============================================================================

analyze_module_by_celltype <- function(seurat_obj, 
                                       module_name, 
                                       celltype_column = "cell_type_KNDy_like",
                                       celltype_value,
                                       condition_column = "treatment",
                                       save_stats = NULL,
                                       save_fc = NULL,
                                       save_summary = NULL,
                                       save_plot = NULL,
                                       plot_width = 8,
                                       plot_height = 6,
                                       violin_colors = NULL) {
  
  # Filter for specific cell type
  cell_data <- seurat_obj@meta.data[seurat_obj@meta.data[[celltype_column]] == celltype_value, ]
  
  # Check if we have data
  if(nrow(cell_data) == 0) {
    stop(paste("No cells found for cell type:", celltype_value))
  }
  
  # Extract data
  plot_data <- data.frame(
    score = cell_data[[module_name]],
    condition = cell_data[[condition_column]]
  )
  
  # Remove NA values
  plot_data <- plot_data[complete.cases(plot_data), ]
  
  # Check if we have enough data per condition
  condition_counts <- table(plot_data$condition)
  cat("\nCell counts per condition:\n")
  print(condition_counts)
  
  if(any(condition_counts < 2)) {
    warning("Some conditions have fewer than 2 cells. Statistical tests may fail.")
  }
  
  # Perform pairwise Wilcoxon tests with FDR correction
  stat_test <- plot_data %>%
    wilcox_test(score ~ condition) %>%
    adjust_pvalue(method = "fdr") %>%
    add_significance("p.adj")
  
  # Calculate fold changes and mean differences
  condition_levels <- unique(plot_data$condition)
  fc_results <- data.frame()
  
  for (i in 1:(length(condition_levels)-1)) {
    for (j in (i+1):length(condition_levels)) {
      cond1 <- condition_levels[i]
      cond2 <- condition_levels[j]
      
      mean1 <- mean(plot_data$score[plot_data$condition == cond1], na.rm = TRUE)
      mean2 <- mean(plot_data$score[plot_data$condition == cond2], na.rm = TRUE)
      
      fc_results <- rbind(fc_results, data.frame(
        comparison = paste0(cond2, " vs ", cond1),
        mean_cond1 = mean1,
        mean_cond2 = mean2,
        difference = mean2 - mean1,
        fold_change = ifelse(mean1 != 0, mean2 / mean1, NA)
      ))
    }
  }
  
  # Summary statistics per condition
  summary_stats <- plot_data %>%
    group_by(condition) %>%
    summarise(
      mean = mean(score, na.rm = TRUE),
      median = median(score, na.rm = TRUE),
      sd = sd(score, na.rm = TRUE),
      n = n()
    )
  
  # Create violin plot
  p <- ggplot(plot_data, aes(x = condition, y = score, fill = condition)) +
    geom_violin(trim = FALSE) +
    geom_jitter(width = 0.2, size = 0.5, color = "black") +
    theme_classic() +
    labs(
      title = paste0(celltype_value, ": ", module_name),
      x = "Treatment Condition",
      y = "Module Score"
    ) +
    theme(
      axis.text.x = element_text(angle = 45, hjust = 1),
      legend.position = "none",
      plot.title = element_text(size = 12, face = "bold")
    )
  
  # Add colors if provided
  if(!is.null(violin_colors)) {
    p <- p + scale_fill_manual(values = violin_colors)
  } else {
    p <- p + scale_fill_brewer(palette = "Set2")
  }
  
  # Save outputs if paths are provided
  if(!is.null(save_stats)) {
    write.csv(stat_test, save_stats, row.names = FALSE)
    cat("Statistics saved to:", save_stats, "\n")
  }
  
  if(!is.null(save_fc)) {
    write.csv(fc_results, save_fc, row.names = FALSE)
    cat("Fold changes saved to:", save_fc, "\n")
  }
  
  if(!is.null(save_summary)) {
    write.csv(summary_stats, save_summary, row.names = FALSE)
    cat("Summary stats saved to:", save_summary, "\n")
  }
  
  if(!is.null(save_plot)) {
    ggsave(save_plot, p, width = plot_width, height = plot_height)
    cat("Plot saved to:", save_plot, "\n")
  }
  
  # Return results
  results <- list(
    statistical_test = stat_test,
    fold_changes = fc_results,
    summary_stats = summary_stats,
    plot = p,
    raw_data = plot_data
  )
  
  return(results)
}

# ============================================================================
# COMPLETE WORKFLOW
# ============================================================================

# Create output directory if it doesn't exist
if(!dir.exists("module_outputs")) {
  dir.create("module_outputs")
}

# ----------- ADD AGRP MODULES -----------
cat("\n=== Adding AgRP Module Scores ===\n")

# E2 vs control
merged_filt <- add_custom_module_score(merged_filt, c("mt-Nd5", "mt-Co1"), "AgRP_mtOXPHOS")
merged_filt <- add_custom_module_score(merged_filt, c("Cartpt", "Tac2"), "AgRP_ExcitatoryPeptidergicTone")

# DHT+E2 vs E2
merged_filt <- add_custom_module_score(merged_filt, c("mt-Nd5", "mt-Co1"), "AgRP_mtOXPHOS_DHT")
merged_filt <- add_custom_module_score(merged_filt, c("Cartpt"), "AgRP_ExcitatoryPeptidergicTone_DHT")
merged_filt <- add_custom_module_score(merged_filt, c("Oxt", "Avp"), "AgRP_OxytocinergicVasopressinergicFibers")
merged_filt <- add_custom_module_score(merged_filt, c("Pomc"), "AgRP_POMCDerivedProcesses")
merged_filt <- add_custom_module_score(merged_filt, c("Gfap", "Clu", "Mobp", "Plp1", "C4b"), "AgRP_AstrocytesGliaTranscript")
merged_filt <- add_custom_module_score(merged_filt, c("Slc17a6"), "AgRP_ExcitatoryGlutamatergicPresynapticFibers")
merged_filt <- add_custom_module_score(merged_filt, c("Rtn4", "Calm2", "Ncdn", "Chchd2"), "AgRP_EnergyDemandingAgRPFasting")

# ----------- ADD KNDY MODULES -----------
cat("\n=== Adding KNDy Module Scores ===\n")

# E2 vs ctrl
merged_filt <- add_custom_module_score(merged_filt, c("Tac2"), "KNDy_PulseGenerator")
merged_filt <- add_custom_module_score(merged_filt, c("Cartpt"), "KNDy_CartptRichFiberApposition")
merged_filt <- add_custom_module_score(merged_filt, c("mt-Nd1"), "KNDy_mtEncodedTranscript")
merged_filt <- add_custom_module_score(merged_filt, c("Hcrt", "Avp"), "KNDy_OrexinergicPVNFiberApposition")

# DHT+E2 vs E2
merged_filt <- add_custom_module_score(merged_filt, c("Baiap3", "Hap1"), "KNDy_RegulatedSecretionTrafficking")
merged_filt <- add_custom_module_score(merged_filt, c("Gnai1"), "KNDy_GPCRInhibitorySignalingTone")
merged_filt <- add_custom_module_score(merged_filt, c("Arpc1a"), "KNDy_ActinDependentStructuralRemodeling")
merged_filt <- add_custom_module_score(merged_filt, c("Wdr6"), "KNDy_GeneralScaffoldProtein")
merged_filt <- add_custom_module_score(merged_filt, c("Mbp"), "KNDy_MyelinAssociatedTranscript")
merged_filt <- add_custom_module_score(merged_filt, c("Hcrt", "Avp"), "KNDy_OrexinergicPVNFiberApposition_DHT")

# ============================================================================
# ANALYZE AGRP MODULES
# ============================================================================

cat("\n=== Analyzing AgRP Modules ===\n")

agrp_modules <- c(
  "AgRP_mtOXPHOS",
  "AgRP_ExcitatoryPeptidergicTone",
  "AgRP_mtOXPHOS_DHT",
  "AgRP_ExcitatoryPeptidergicTone_DHT",
  "AgRP_OxytocinergicVasopressinergicFibers",
  "AgRP_POMCDerivedProcesses",
  "AgRP_AstrocytesGliaTranscript",
  "AgRP_ExcitatoryGlutamatergicPresynapticFibers",
  "AgRP_EnergyDemandingAgRPFasting"
)

agrp_results <- list()
for (module in agrp_modules) {
  cat("\nAnalyzing:", module, "\n")
  agrp_results[[module]] <- analyze_module_by_celltype(
    seurat_obj = merged_filt,
    module_name = module,
    celltype_value = "AGRP+ Neurons (ARC)",
    save_stats = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_statistics.csv"),
    save_fc = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_fold_changes.csv"),
    save_summary = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_summary.csv"),
    save_plot = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_violin.pdf"),
    plot_width = 10,
    plot_height = 8,
    violin_colors = c("#E64B35", "#4DBBD5", "#00A087", "#3C5488")
  )
}

library(gridExtra)

# Create summary PDF with 2 rows x 5 columns on ONE PAGE
plot_list <- lapply(agrp_modules, function(m) agrp_results[[m]]$plot)

pdf("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/AgRP_ALL_MODULES_SUMMARY.pdf", width = 25, height = 10)
grid.arrange(grobs = plot_list, nrow = 2, ncol = 5)
dev.off()

# ============================================================================
# ANALYZE KNDY MODULES
# ============================================================================

cat("\n=== Analyzing KNDy Modules ===\n")

kndy_modules <- c(
  "KNDy_PulseGenerator",
  "KNDy_CartptRichFiberApposition",
  "KNDy_mtEncodedTranscript",
  "KNDy_OrexinergicPVNFiberApposition",
  "KNDy_RegulatedSecretionTrafficking",
  "KNDy_GPCRInhibitorySignalingTone",
  "KNDy_ActinDependentStructuralRemodeling",
  "KNDy_GeneralScaffoldProtein",
  "KNDy_MyelinAssociatedTranscript",
  "KNDy_OrexinergicPVNFiberApposition_DHT"
)

kndy_results <- list()
for (module in kndy_modules) {
  cat("\nAnalyzing:", module, "\n")
  kndy_results[[module]] <- analyze_module_by_celltype(
    seurat_obj = merged_filt,
    module_name = module,
    celltype_value = "Tac2+/Pdyn+ neurons (KNDy-like)",
    save_stats = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_statistics.csv"),
    save_fc = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_fold_changes.csv"),
    save_summary = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_summary.csv"),
    save_plot = paste0("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/", module, "_violin.pdf"),
    plot_width = 10,
    plot_height = 8,
    violin_colors = c("#E64B35", "#4DBBD5", "#00A087", "#3C5488")
  )
}

# Create summary PDF with 2 rows x 5 columns on ONE PAGE
library(gridExtra)
kndy_plot_list <- lapply(kndy_modules, function(m) kndy_results[[m]]$plot)

pdf("C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/Spatial_ORA_DGE/Plotting data/MODULES/KNDy_ALL_MODULES_SUMMARY.pdf", width = 25, height = 10)
grid.arrange(grobs = kndy_plot_list, nrow = 2, ncol = 5)
dev.off()

# ============================================================================
# SUMMARY
# ============================================================================

cat("\n" , rep("=", 70), "\n", sep="")
cat("=== ANALYSIS COMPLETE ===\n")
cat(rep("=", 70), "\n", sep="")
cat("\nAll module scores have been added to merged_filt@meta.data\n")
cat("\nOutput files saved to: module_outputs/\n")
cat("  - Individual module statistics, fold changes, summaries, and plots\n")
cat("  - AgRP_ALL_statistics.csv (combined)\n")
cat("  - AgRP_ALL_fold_changes.csv (combined)\n")
cat("  - KNDy_ALL_statistics.csv (combined)\n")
cat("  - KNDy_ALL_fold_changes.csv (combined)\n")
cat("\nTotal modules added:\n")
cat("  - AgRP:", length(agrp_modules), "modules\n")
cat("  - KNDy:", length(kndy_modules), "modules\n")
cat(rep("=", 70), "\n", sep="")


# ══════════════════════════════════════════════════════════════════════════
# FUNCTION 1: RUN DESEQ2 AND ORA ANALYSIS
# ══════════════════════════════════════════════════════════════════════════

run_bulk_dht_analysis <- function(
    count_file,
    output_dir = "DHT_Analysis",
    pval_cutoff = 0.05,
    lfc_cutoff = 0,
    organism = "mmusculus",
    use_padj = FALSE
) {
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("BULK RNA-SEQ: DHT vs VEH ANALYSIS\n")
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  cat("Loading count data...\n")
  counts <- read.delim(count_file, header = TRUE, row.names = 1, sep = "\t")
  
  if ("id" %in% colnames(counts)) {
    counts <- counts[, -which(colnames(counts) == "id")]
  }
  
  cat("✓ Data loaded:\n")
  cat("  Genes:", nrow(counts), "\n")
  cat("  Samples:", ncol(counts), "\n\n")
  
  sample_names <- colnames(counts)
  condition <- ifelse(grepl("^DHT", sample_names), "DHT", "Veh")
  
  coldata <- data.frame(
    sample = sample_names,
    condition = factor(condition, levels = c("Veh", "DHT")),
    row.names = sample_names
  )
  
  cat("Sample information:\n")
  print(coldata)
  cat("\n")
  
  cat("Filtering low-count genes...\n")
  keep <- rowSums(counts >= 10) >= 2
  counts_filt <- counts[keep, ]
  cat("  Before:", nrow(counts), "| After:", nrow(counts_filt), "\n\n")
  
  cat("Creating DESeq2 object and running analysis...\n")
  dds <- DESeqDataSetFromMatrix(
    countData = counts_filt,
    colData = coldata,
    design = ~ condition
  )
  
  dds <- DESeq(dds)
  
  cat("Extracting results using pvalue...\n")
  
  res <- results(dds, contrast = c("condition", "DHT", "Veh"))
  res_df <- as.data.frame(res) %>%
    mutate(gene = rownames(res)) %>%
    filter(!is.na(pvalue)) %>%
    arrange(pvalue)
  
  res_df$linear_FC <- ifelse(res_df$log2FoldChange >= 0,
                             2^res_df$log2FoldChange,
                             -1 / (2^abs(res_df$log2FoldChange)))
  
  cat("✓ DESeq2 complete\n")
  cat("  Significant (pvalue < ", pval_cutoff, "): ", 
      sum(res_df$pvalue < pval_cutoff, na.rm = TRUE), "\n\n", sep = "")
  
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  dge_dir <- file.path(output_dir, "DGE")
  ora_dir <- file.path(output_dir, "ORA")
  dir.create(dge_dir, showWarnings = FALSE)
  dir.create(ora_dir, showWarnings = FALSE)
  
  dge_file <- file.path(dge_dir, "DEG_DHT_vs_Veh.csv")
  write.csv(res_df, dge_file, row.names = FALSE)
  cat("✓ Saved DGE:", dge_file, "\n\n")
  
  cat("Running ORA using pvalue <", pval_cutoff, "...\n")
  
  up_genes <- res_df %>%
    filter(pvalue < pval_cutoff & log2FoldChange > lfc_cutoff) %>%
    pull(gene)
  
  down_genes <- res_df %>%
    filter(pvalue < pval_cutoff & log2FoldChange < -lfc_cutoff) %>%
    pull(gene)
  
  cat("  UP:", length(up_genes), "| DOWN:", length(down_genes), "\n")
  
  # UP GENES ORA
  if (length(up_genes) >= 5) {
    cat("  Running ORA UP...\n")
    tryCatch({
      ora_up <- gost(
        query = up_genes,
        organism = organism,
        sources = c("GO:BP", "GO:MF", "GO:CC", "KEGG", "REAC")
      )
      
      if (!is.null(ora_up$result) && nrow(ora_up$result) > 0) {
        # Convert to proper data frame and handle list columns
        ora_up_df <- as.data.frame(ora_up$result)
        
        # Convert any list columns to character
        for (col in names(ora_up_df)) {
          if (is.list(ora_up_df[[col]])) {
            ora_up_df[[col]] <- sapply(ora_up_df[[col]], function(x) {
              if (is.null(x)) return("")
              paste(x, collapse = ",")
            })
          }
        }
        
        write.csv(ora_up_df, file.path(ora_dir, "ORA_UP_DHT_vs_Veh.csv"), row.names = FALSE)
        cat("    ✓", nrow(ora_up_df), "enriched terms\n")
      } else {
        cat("    - No enriched terms\n")
      }
    }, error = function(e) {
      cat("    ⚠ ORA failed:", as.character(e$message), "\n")
    })
  }
  
  # DOWN GENES ORA
  if (length(down_genes) >= 5) {
    cat("  Running ORA DOWN...\n")
    tryCatch({
      ora_down <- gost(
        query = down_genes,
        organism = organism,
        sources = c("GO:BP", "GO:MF", "GO:CC", "KEGG", "REAC")
      )
      
      if (!is.null(ora_down$result) && nrow(ora_down$result) > 0) {
        # Convert to proper data frame and handle list columns
        ora_down_df <- as.data.frame(ora_down$result)
        
        # Convert any list columns to character
        for (col in names(ora_down_df)) {
          if (is.list(ora_down_df[[col]])) {
            ora_down_df[[col]] <- sapply(ora_down_df[[col]], function(x) {
              if (is.null(x)) return("")
              paste(x, collapse = ",")
            })
          }
        }
        
        write.csv(ora_down_df, file.path(ora_dir, "ORA_DOWN_DHT_vs_Veh.csv"), row.names = FALSE)
        cat("    ✓", nrow(ora_down_df), "enriched terms\n")
      } else {
        cat("    - No enriched terms\n")
      }
    }, error = function(e) {
      cat("    ⚠ ORA failed:", as.character(e$message), "\n")
    })
  }
  
  cat("\n✓ ANALYSIS COMPLETE\n\n")
  
  return(list(
    results = res_df,
    dds = dds,
    pval_col = "pvalue",
    pval_cutoff = pval_cutoff,
    lfc_cutoff = lfc_cutoff,
    output_dir = output_dir
  ))
}

# ══════════════════════════════════════════════════════════════════════════
# FUNCTION 2: PLOT VOLCANO FROM RESULTS
# ══════════════════════════════════════════════════════════════════════════

plot_bulk_volcano <- function(
    analysis_results,
    gene_volcano = NULL,
    top_n_genes = 10,
    xlim = NULL,
    ylim = NULL,
    title = "DHT vs Veh"
) {
  
  require(ggplot2)
  require(ggrepel)
  require(dplyr)
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("CREATING VOLCANO PLOT\n")
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  res_df <- analysis_results$results
  pval_col <- analysis_results$pval_col
  pval_cutoff <- analysis_results$pval_cutoff
  lfc_cutoff <- analysis_results$lfc_cutoff
  
  # Prepare volcano data
  volcano_data <- res_df %>%
    mutate(
      neg_log10_pval = -log10(!!sym(pval_col)),
      significant = !!sym(pval_col) < pval_cutoff,
      direction = case_when(
        log2FoldChange > lfc_cutoff & significant ~ "Up",
        log2FoldChange < -lfc_cutoff & significant ~ "Down",
        TRUE ~ "NS"
      )
    )
  
  # Handle Inf values
  min_pval <- .Machine$double.xmin
  volcano_data <- volcano_data %>%
    mutate(
      neg_log10_pval = ifelse(is.infinite(neg_log10_pval), -log10(min_pval), neg_log10_pval)
    )
  
  cat("Data ranges:\n")
  cat("  X (log2FC):", round(range(volcano_data$log2FoldChange, na.rm = TRUE), 2), "\n")
  cat("  Y (-log10 p):", round(range(volcano_data$neg_log10_pval, na.rm = TRUE), 2), "\n\n")
  
  # Determine genes to label
  if (!is.null(gene_volcano) && length(gene_volcano) > 0) {
    cat("Labeling", length(gene_volcano), "custom genes\n")
    genes_to_label <- gene_volcano
  } else {
    cat("Labeling top", top_n_genes, "genes by", pval_col, "\n")
    genes_to_label <- volcano_data %>%
      filter(significant) %>%
      arrange(!!sym(pval_col)) %>%
      head(top_n_genes) %>%
      pull(gene)
  }
  
  volcano_data <- volcano_data %>%
    mutate(
      label = ifelse(gene %in% genes_to_label, gene, NA),
      is_labeled = gene %in% genes_to_label
    )
  
  color_map <- c("Up" = "#C64545", "Down" = "#4682B4", "NS" = "grey70")
  
  p <- ggplot(volcano_data, aes(x = log2FoldChange, y = neg_log10_pval)) +
    geom_point(aes(color = direction), size = 1.5, alpha = 0.6) +
    geom_point(data = volcano_data %>% filter(is_labeled), 
               aes(fill = direction),
               color = "black",
               size = 2.5,
               alpha = 0.8,
               shape = 21,
               stroke = 0.8) +
    scale_color_manual(values = color_map, name = "Regulation",
                       breaks = c("Up", "Down", "NS"),
                       labels = c("Upregulated", "Downregulated", "Not Significant")) +
    scale_fill_manual(values = color_map, guide = "none") +
    geom_vline(xintercept = c(-lfc_cutoff, lfc_cutoff), linetype = "dashed", color = "grey30") +
    geom_hline(yintercept = -log10(pval_cutoff), linetype = "dashed", color = "grey30") +
    geom_text_repel(
      aes(label = label),
      size = 4.5,
      color = "black",
      box.padding = 1,
      point.padding = 0.8,
      segment.color = "black",
      segment.size = 0.4,
      max.overlaps = Inf,
      min.segment.length = 0.1,
      direction = "both",
      force = 5,
      force_pull = 0.5,
      max.iter = 10000,
      seed = 123,
      na.rm = TRUE
    ) +
    labs(
      title = title,
      x = "log2 Fold Change",
      y = paste0("-log10(", ifelse(analysis_results$pval_col == "padj", "Adjusted ", ""), "P-value)")
    ) +
    theme_classic(base_size = 20) +
    theme(
      plot.title = element_text(hjust = 0.5, face = "bold", size = 24),
      axis.title = element_text(size = 22),
      axis.text = element_text(size = 18),
      legend.title = element_text(size = 18),
      legend.text = element_text(size = 16),
      legend.position = "right"
    ) +
    scale_x_continuous(limits = xlim) +
    scale_y_continuous(limits = ylim)
  
  plot_dir <- file.path(analysis_results$output_dir, "Plots")
  dir.create(plot_dir, showWarnings = FALSE, recursive = TRUE)
  
  volcano_file <- file.path(plot_dir, "Volcano_DHT_vs_Veh.pdf")
  ggsave(volcano_file, p, width = 12, height = 10)
  
  cat("✓ Saved:", volcano_file, "\n\n")
  
  return(p)
}


# ══════════════════════════════════════════════════════════════════════════
# USAGE
# ══════════════════════════════════════════════════════════════════════════

# Step 1: Run analysis
results <- run_bulk_dht_analysis(
  count_file = "C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/ICV_DHT/RawData_Ddrive/abundance.htseq.txt",
  output_dir = "C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/ICV_DHT/Analysis",
  pval_cutoff = 0.05,
  lfc_cutoff = 0,
  organism = "mmusculus",
  use_padj = FALSE
)

# Step 2: Plot volcano with custom settings
#plot_bulk_volcano(
#  analysis_results = results,
#  gene_volcano = c("Kiss1", "Tac2", "Pdyn"),  # Custom genes OR NULL for top N
#  top_n_genes = 40,
#  xlim = c(-5, 5),      # Control X axis
#  ylim = c(0, 20),      # Control Y axis
#  title = "DHT vs Veh"
#)

# ══════════════════════════════════════════════════════════════════════════
# FUNCTION: PLOT SPECIFIC ORA PATHWAYS FROM IMAGE
# ══════════════════════════════════════════════════════════════════════════

plot_ora_selected_pathways <- function(
    ora_file_up = NULL,
    ora_file_down = NULL,
    output_file = NULL,
    title = "Enriched Pathways"
) {
  
  require(ggplot2)
  require(dplyr)
  require(readr)
  
  cat("\n════════════════════════════════════════════════════════════════\n")
  cat("PLOTTING SELECTED ORA PATHWAYS\n")
  cat("════════════════════════════════════════════════════════════════\n\n")
  
  selected_pathways <- c(
    "synapse organization",
    "synaptic signaling",
    "chemical synaptic transmission",
    "postsynapse organization",
    "nervous system development",
    "neurogenesis",
    "neuron differentiation",
    "generation of neurons",
    "system development",
    "response to hormone",
    "response to steroid hormone",
    "response to endogenous stimulus",
    "synapse",
    "postsynapse",
    "dendrite",
    "dendritic tree",
    "glutamatergic synapse",
    "synaptic membrane",
    "postsynaptic membrane",
    "postsynaptic density",
    "neuron projection",
    "extracellular matrix",
    "extracellular space",
    "protein binding",
    "structural constituent of synapse",
    "cytoskeletal protein binding",
    "ionotropic glutamate receptor binding",
    "extracellular matrix structural constituent",
    "glycosaminoglycan binding"
  )
  
  plot_data <- data.frame()
  
  if (!is.null(ora_file_up) && file.exists(ora_file_up)) {
    cat("Loading UP-regulated terms\n")
    ora_up <- read_csv(ora_file_up, show_col_types = FALSE)
    if (nrow(ora_up) > 0) {
      ora_up$direction <- "UP"
      plot_data <- rbind(plot_data, ora_up)
    }
  }
  
  if (!is.null(ora_file_down) && file.exists(ora_file_down)) {
    cat("Loading DOWN-regulated terms\n")
    ora_down <- read_csv(ora_file_down, show_col_types = FALSE)
    if (nrow(ora_down) > 0) {
      ora_down$direction <- "DOWN"
      plot_data <- rbind(plot_data, ora_down)
    }
  }
  
  if (nrow(plot_data) == 0) {
    cat("⚠ No ORA results\n")
    return(NULL)
  }
  
  cat("✓ Loaded", nrow(plot_data), "total terms\n")
  
  filtered_data <- plot_data %>%
    filter(source != "REAC") %>%
    filter(sapply(term_name, function(x) {
      any(sapply(selected_pathways, function(p) grepl(p, x, ignore.case = TRUE)))
    }))
  
  if (nrow(filtered_data) == 0) {
    cat("⚠ No matching pathways found\n")
    return(NULL)
  }
  
  cat("✓ Found", nrow(filtered_data), "matching pathways\n\n")
  
  filtered_data <- filtered_data %>%
    arrange(p_value) %>%
    distinct(term_name, .keep_all = TRUE) %>%
    head(25) %>%
    mutate(
      neg_log10_pval = -log10(p_value),
      neg_log10_pval_signed = ifelse(direction == "DOWN", -neg_log10_pval, neg_log10_pval),
      term_display = term_name
    )
  
  # DOWN: smallest to biggest in absolute value (ascending signed: -5, -8, -15)
  down_data <- filtered_data %>% 
    filter(direction == "DOWN") %>%
    arrange(desc(neg_log10_pval_signed))  # least negative first
  
  # UP: smallest to biggest (ascending: +3, +5, +10)
  up_data <- filtered_data %>% 
    filter(direction == "UP") %>%
    arrange(neg_log10_pval_signed)  # smallest first
  
  # Combine: DOWN first, then UP (so when flipped, UP appears at top)
  filtered_data <- bind_rows(down_data, up_data)
  
  filtered_data$source_label <- factor(filtered_data$source, 
                                       levels = c("GO:BP", "GO:MF", "GO:CC"),
                                       labels = c("Biological Process", 
                                                  "Molecular Function", 
                                                  "Cellular Component"))
  
  filtered_data$term_display <- factor(filtered_data$term_display, 
                                       levels = filtered_data$term_display)
  
  color_map <- c(
    "Biological Process" = "#D55E00",
    "Molecular Function" = "#009E73",
    "Cellular Component" = "#0072B2"
  )
  
  p <- ggplot(filtered_data, aes(x = term_display, y = neg_log10_pval_signed, fill = source_label)) +
    geom_bar(stat = "identity", width = 0.7) +
    scale_fill_manual(values = color_map, name = "") +
    geom_hline(yintercept = 0, color = "black", linewidth = 0.5) +
    coord_flip() +
    labs(
      title = title,
      x = "",
      y = "-log(P-val)"
    ) +
    theme_classic(base_size = 14) +
    theme(
      plot.title = element_text(hjust = 0.5, face = "bold", size = 16),
      axis.text.y = element_text(size = 9, color = "black"),
      axis.text.x = element_text(size = 12, color = "black"),
      axis.title.x = element_text(size = 14, face = "bold"),
      legend.title = element_blank(),
      legend.text = element_text(size = 11),
      legend.position = "top",
      panel.grid.major.x = element_line(color = "grey90", size = 0.5),
      plot.margin = margin(10, 10, 10, 50)
    )
  
  if (!is.null(output_file)) {
    ggsave(output_file, p, width = 10, height = 12)
    cat("✓ Saved:", output_file, "\n")
  }
  
  return(p)
}

plot_ora_selected_pathways(
  ora_file_up = "C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/ICV_DHT/Analysis/ORA/ORA_UP_DHT_vs_Veh.csv",
  ora_file_down = "C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/ICV_DHT/Analysis/ORA/ORA_DOWN_DHT_vs_Veh.csv",
  output_file = "C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/ICV_DHT/Analysis/Plots/ORA_Selected_Pathways.pdf",
  title = "Enriched Pathways: DHT vs Veh"
)

# Plot genes differentiating ARC from Non-ARC
library(tidyverse)

# ── 1. Load data ──────────────────────────────────────────────────────────────
file_path <- "C:/Users/mqadir/Box/FMJ lab/2. Papers/PCOS manuscript/ARC_ARKO/Counts_summary/merged/merged_data.csv"
df <- read.csv(file_path, check.names = FALSE)

# ── FIX: drop the empty row-number column ─────────────────────────────────────
df <- df[, colnames(df) != ""]

# ── 2. Define genes and sample columns ───────────────────────────────────────
arc_genes    <- c("Agrp", "Npy", "Pomc", "Cartpt", "Kiss1",
                  "Tac2")
nonarc_genes <- c("Nr5a1", "Fezf1")
all_genes    <- c(arc_genes, nonarc_genes)

ctrl_veh_cols <- c("CTRL_Veh_1", "CTRL_Veh_2", "CTRL_Veh_3", "CTRL_Veh_4")

# ── 3. Check which genes are found vs missing ─────────────────────────────────
cat("Found:  ", paste(all_genes[all_genes %in% df$Gene],  collapse = ", "), "\n")
cat("Missing:", paste(all_genes[!all_genes %in% df$Gene], collapse = ", "), "\n")

# ── 4. Filter and reshape ─────────────────────────────────────────────────────
df_filt <- df %>%
  filter(Gene %in% all_genes) %>%
  select(Gene, all_of(ctrl_veh_cols)) %>%
  pivot_longer(-Gene, names_to = "Sample", values_to = "Count")

# ── 5. Compute mean and SEM ───────────────────────────────────────────────────
df_summary <- df_filt %>%
  group_by(Gene) %>%
  summarise(
    Mean = mean(Count),
    SEM  = sd(Count) / sqrt(n()),
    .groups = "drop"
  ) %>%
  mutate(
    Gene     = factor(Gene, levels = all_genes),
    Category = ifelse(Gene %in% arc_genes, "ARC marker", "Non-ARC marker")
  )

# ── 6. Plot ───────────────────────────────────────────────────────────────────
ggplot(df_summary, aes(x = Gene, y = Mean, fill = Category)) +
  geom_col(width = 0.65, color = "black", linewidth = 0.3) +
  geom_errorbar(aes(ymin = Mean - SEM, ymax = Mean + SEM),
                width = 0.25, linewidth = 0.7) +
  geom_hline(yintercept = 0, color = "black", linewidth = 0.3) +
  geom_hline(aes(yintercept = length(arc_genes) + 0.5),
             linetype = "dashed", color = "gray40", linewidth = 0.8) +
  coord_flip() +
  scale_x_discrete(limits = rev(all_genes)) +   # keeps ARC genes on top
  scale_fill_manual(values = c("ARC marker"     = "#2196a7",
                               "Non-ARC marker" = "#e05c4b")) +
  labs(
    title    = "ARC vs. Non-ARC Marker Gene Expression",
    subtitle = "CTRL_Veh (n = 4), mean ± SEM | Raw counts",
    x        = NULL,
    y        = "Raw counts",
    fill     = NULL
  ) +
  theme_classic(base_size = 25) +
  theme(
    plot.title      = element_text(face = "bold"),
    legend.position = "top",
    axis.text.y     = element_text(face = "italic")   # italic gene names on y-axis
  )

ggsave("ARC_vs_nonARC_barplot_horizontal.png", width = 7, height = 8, dpi = 300)

# Percentage distribution
library(qs)
merged_filt <- qread(r"(F:/Mouse Brain-Fahd/Bioinformatics Core/visium_analysis_output/objects/merged_filt_KNDy_reclassified.qs)")

# ============================================================
#  plot_coexpression() — Seurat gene expression & co-localization
#  Compatible with VisiumV2 objects (no subset() used)
#  Seurat v4/v5 compatible
# ============================================================

library(Seurat)
library(ggplot2)
library(dplyr)
library(patchwork)
library(qs)

plot_coexpression <- function(
    seurat_obj,
    metadata_col,
    cell_types,
    genes,
    expr_threshold  = 0,
    assay           = NULL,
    slot            = "data",
    gene_colors     = NULL,      # named vector: c(Gene1 = "#hex", Gene2 = "#hex")
    coexpr_color    = "#7B2D8B", # color for co-expression bar
    title           = NULL,
    bar_width       = 0.6,
    text_size       = 12,
    plot_width      = 6,
    plot_height_per = 3
) {
  
  # ── 1. Validate ──────────────────────────────────────────────
  if (!metadata_col %in% colnames(seurat_obj@meta.data))
    stop(paste0("'", metadata_col, "' not found in meta.data."))
  
  cell_types <- intersect(cell_types, unique(seurat_obj@meta.data[[metadata_col]]))
  if (length(cell_types) == 0) stop("No valid cell types provided.")
  
  if (!is.null(assay)) DefaultAssay(seurat_obj) <- assay
  use_assay <- DefaultAssay(seurat_obj)
  
  genes <- intersect(genes, rownames(seurat_obj))
  if (length(genes) == 0) stop("No valid genes provided.")
  
  # ── 2+3. Direct matrix extraction (no subset — avoids VisiumV2 bug) ──
  cells_keep <- rownames(seurat_obj@meta.data)[
    seurat_obj@meta.data[[metadata_col]] %in% cell_types
  ]
  expr_mat <- GetAssayData(seurat_obj, assay = use_assay, layer = slot)[
    genes, cells_keep, drop = FALSE
  ]
  expr_df <- as.data.frame(t(as.matrix(expr_mat)))
  expr_df[[metadata_col]] <- seurat_obj@meta.data[cells_keep, metadata_col]
  
  # ── 4. Colors ────────────────────────────────────────────────
  default_palette <- c("#E05C2A", "#2A7FE0", "#437a22", "#da7101",
                       "#a12c7b", "#7a39bb", "#006494", "#964219")
  if (is.null(gene_colors)) {
    gene_colors <- setNames(default_palette[seq_along(genes)], genes)
  }
  
  # ── 5. Shared x-axis factor ──────────────────────────────────
  ct_labels <- setNames(gsub("\\s*\\(.*\\)", "", cell_types), cell_types)
  ct_factor <- factor(ct_labels[cell_types], levels = ct_labels[cell_types])
  
  # ── 6. Per-gene individual bar plots ────────────────────────
  make_gene_plot <- function(gene) {
    df <- expr_df %>%
      group_by(.data[[metadata_col]]) %>%
      summarise(
        n_total = n(),
        n_pos   = sum(.data[[gene]] > expr_threshold),
        pct_pos = 100 * n_pos / n_total,
        .groups = "drop"
      ) %>%
      mutate(cell_label = factor(ct_labels[.data[[metadata_col]]],
                                 levels = levels(ct_factor)))
    
    ggplot(df, aes(x = cell_label, y = pct_pos)) +
      geom_col(fill = gene_colors[[gene]], color = "white",
               width = bar_width, linewidth = 0.3) +
      geom_text(aes(label = paste0(round(pct_pos, 1), "%\n(n=", n_pos, ")")),
                vjust = -0.3,
                size  = (text_size - 3) / ggplot2::.pt,
                color = "grey25") +
      scale_y_continuous(labels = function(x) paste0(x, "%"),
                         expand = expansion(mult = c(0, 0.22))) +
      labs(title = paste0(gene, " Expression"), x = NULL,
           y = "% Cells Expressing") +
      theme_classic(base_size = text_size) +
      theme(axis.text.x        = element_text(angle = 30, hjust = 1),
            plot.title         = element_text(face = "bold"),
            panel.grid.major.y = element_line(color = "grey92"))
  }
  
  gene_plots <- lapply(genes, make_gene_plot)
  
  # ── 7. Co-expression: DOUBLE-POSITIVE ONLY bar plots ────────
  # Only shows % of cells expressing BOTH genes simultaneously
  gene_pairs <- combn(genes, 2, simplify = FALSE)
  
  make_coexpr_plot <- function(g1, g2) {
    df <- expr_df %>%
      group_by(.data[[metadata_col]]) %>%
      summarise(
        n_total   = n(),
        n_coexpr  = sum(.data[[g1]] > expr_threshold &
                          .data[[g2]] > expr_threshold),
        pct_coexpr = 100 * n_coexpr / n_total,
        .groups   = "drop"
      ) %>%
      mutate(cell_label = factor(ct_labels[.data[[metadata_col]]],
                                 levels = levels(ct_factor)))
    
    ggplot(df, aes(x = cell_label, y = pct_coexpr)) +
      geom_col(fill = coexpr_color, color = "white",
               width = bar_width, linewidth = 0.3) +
      geom_text(aes(label = paste0(round(pct_coexpr, 2), "%\n(n=", n_coexpr, ")")),
                vjust = -0.3,
                size  = (text_size - 3) / ggplot2::.pt,
                color = "grey25") +
      scale_y_continuous(labels = function(x) paste0(x, "%"),
                         expand = expansion(mult = c(0, 0.25))) +
      labs(title    = paste0("Co-expression: ", g1, " \u00d7 ", g2),
           subtitle = paste0("% of cells expressing both ", g1, " and ", g2),
           x = NULL, y = "% Cells Co-expressing") +
      theme_classic(base_size = text_size) +
      theme(axis.text.x        = element_text(angle = 30, hjust = 1),
            plot.title         = element_text(face = "bold"),
            panel.grid.major.y = element_line(color = "grey92"))
  }
  
  coexpr_plots <- lapply(gene_pairs, function(p) make_coexpr_plot(p[1], p[2]))
  
  # ── 8. Stack all panels vertically ──────────────────────────
  all_plots   <- c(gene_plots, coexpr_plots)
  n_panels    <- length(all_plots)
  final_title <- title %||% paste0(
    "Expression & Co-localization  |  ",
    paste(genes, collapse = ", "),
    "  \u2014  ",
    paste(gsub("\\s*\\(.*\\)", "", cell_types), collapse = ", ")
  )
  
  final_plot <- wrap_plots(all_plots, ncol = 1) +
    plot_annotation(
      title = final_title,
      theme = theme(
        plot.title = element_text(size = text_size + 3, face = "bold",
                                  hjust = 0.5, margin = margin(b = 8))
      )
    )
  
  invisible(list(
    plot         = final_plot,
    n_panels     = n_panels,
    total_height = n_panels * plot_height_per,
    plot_width   = plot_width
  ))
}

# ── Convenience wrapper ──────────────────────────────────────
plot_coexpr <- function(...) {
  result <- plot_coexpression(...)
  print(result$plot)
  invisible(result)
}

table(merged_filt@meta.data[["cell_type_KNDy_like"]])

arc_pops <- c(
  "Tac2+/Pdyn+ neurons (KNDy-like)",
  "POMC+ Neurons (ARC)",
  "AGRP+ Neurons (ARC)"
)

arc_pops <- c(
  "Astrocytes"
)

# Default colors
result <- plot_coexpr(
  seurat_obj   = merged_filt,
  metadata_col = "cell_type_KNDy_like",
  cell_types   = arc_pops,
  genes        = c("Ar", "Esr1")
)

# Custom colors
result <- plot_coexpr(
  seurat_obj   = merged_filt,
  metadata_col = "cell_type_KNDy_like",
  cell_types   = arc_pops,
  genes        = c("Ar", "Esr1"),
  gene_colors  = c(Ar = "#D62728", Esr1 = "#1F77B4"),
  coexpr_color = "#9467BD"
)


################################################################################
################################################################################
################################################################################

# Analysis Post review
# =============================================================================
# ARC ANNOTATION — ALL 8 ANIMALS, ONE AT A TIME
#
# Run this ENTIRE block in an interactive Windows R session.
#
# - Reuses saved lightweight bundles.
# - If needed, loads Seurat ONCE to create missing bundles.
# - Releases Seurat before interactive annotation.
# - Displays existing AGRP/POMC annotations, not expression values.
# - Never overwrites polygon CSVs.
# - Records one approved polygon per mouse in an approval manifest.
# - Resumes from that manifest on subsequent runs.
#
# Each animal is assumed to be represented by ONE polygon here.
# Do not bridge disconnected anatomical components merely to fit one polygon.
# =============================================================================

local({
  
  # 01_CONFIGURATION -----------------------------------------------------------
  
  options(error = NULL)
  
  input_file <- paste0(
    "E:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/objects/",
    "merged_filt_KNDy_reclassified.qs2"
  )
  
  output_dir <- paste0(
    "E:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/Dataout/ARC_annotation"
  )
  
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  
  manifest_file <- file.path(
    output_dir,
    "approved_ARC_polygons.csv"
  )
  
  animals <- data.frame(
    sample_id = c(
      "sample_992_986", "sample_992_986",
      "sample_993_987", "sample_993_987",
      "sample_979_984", "sample_979_984",
      "sample_TL_982",  "sample_TL_982"
    ),
    mouse_id = c(
      "986", "992", "987", "993",
      "979", "984", "TL", "982"
    ),
    treatment = c(
      "ctrl", "E2", "ctrl", "E2",
      "DHT", "DHT+E2", "DHT", "DHT+E2"
    ),
    stringsAsFactors = FALSE
  )
  
  if (.Platform$OS.type != "windows" || !interactive()) {
    stop("Run in an interactive Windows R session.")
  }
  
  bundle_path <- function(image_name) {
    file.path(
      output_dir,
      paste0(image_name, "_annotation_bundle.rds")
    )
  }
  
  
  # 02_VALIDATE_LIGHTWEIGHT_BUNDLE ----------------------------------------------
  
  validate_bundle <- function(b, expected_image) {
    
    required <- c(
      "image_name", "image", "image_width",
      "image_height", "lowres_scale", "points"
    )
    
    point_columns <- c(
      "barcode", "sample_id", "mouse_id", "treatment",
      "cell_type_detailed",
      "x_fullres", "y_fullres", "x_lowres", "y_lowres"
    )
    
    if (
      !is.list(b) ||
      !all(required %in% names(b)) ||
      !identical(b$image_name, expected_image)
    ) {
      stop("Invalid bundle for image: ", expected_image)
    }
    
    if (
      !is.data.frame(b$points) ||
      nrow(b$points) == 0L ||
      !all(point_columns %in% names(b$points))
    ) {
      stop("Incomplete spatial metadata: ", expected_image)
    }
    
    if (
      length(b$lowres_scale) != 1L ||
      !is.finite(b$lowres_scale) ||
      b$lowres_scale <= 0
    ) {
      stop("Invalid image scale: ", expected_image)
    }
    
    if (
      length(b$image_width) != 1L ||
      length(b$image_height) != 1L ||
      any(!is.finite(c(b$image_width, b$image_height))) ||
      any(c(b$image_width, b$image_height) <= 0)
    ) {
      stop("Invalid image dimensions: ", expected_image)
    }
    
    if (any(
      !is.finite(b$points$x_lowres) |
      !is.finite(b$points$y_lowres)
    )) {
      stop("Invalid coordinates: ", expected_image)
    }
    
    invisible(TRUE)
  }
  
  
  # 03_EXTRACT_ONE_BUNDLE_WITHOUT_MODIFYING_SEURAT -------------------------------
  
  extract_bundle <- function(s, image_name) {
    
    if (!inherits(s, "Seurat")) {
      stop("Input is not a Seurat object.")
    }
    
    if (!image_name %in% names(s@images)) {
      stop("Image not found: ", image_name)
    }
    
    img <- s@images[[image_name]]
    
    if (!all(
      c("image", "scale.factors") %in% methods::slotNames(img)
    )) {
      stop("Unsupported image structure: ", image_name)
    }
    
    sf <- methods::slot(img, "scale.factors")
    
    if (is.list(sf)) {
      scale_value <- sf[["lowres"]]
    } else if (
      isS4(sf) &&
      "lowres" %in% methods::slotNames(sf)
    ) {
      scale_value <- methods::slot(sf, "lowres")
    } else {
      stop("Cannot read scale factors: ", image_name)
    }
    
    scale_value <- as.numeric(scale_value)
    
    if (
      length(scale_value) != 1L ||
      !is.finite(scale_value) ||
      scale_value <= 0
    ) {
      stop("Invalid lowres scale: ", image_name)
    }
    
    columns <- c(
      "sample_id", "mouse_id", "treatment",
      "imagecol", "imagerow", "cell_type_detailed"
    )
    
    if (!all(columns %in% colnames(s@meta.data))) {
      stop("Required metadata columns are missing.")
    }
    
    sample_ids <- s@meta.data[["sample_id"]]
    
    idx <- which(
      !is.na(sample_ids) &
        as.character(sample_ids) == image_name
    )
    
    if (!length(idx)) {
      stop("No bins found for image: ", image_name)
    }
    
    pts <- s@meta.data[idx, columns, drop = FALSE]
    
    pts$barcode <- rownames(pts)
    pts$x_fullres <- as.numeric(pts$imagecol)
    pts$y_fullres <- as.numeric(pts$imagerow)
    pts$x_lowres <- pts$x_fullres * scale_value
    pts$y_lowres <- pts$y_fullres * scale_value
    
    image_array <- methods::slot(img, "image")
    dims <- dim(image_array)
    
    if (length(dims) < 2L) {
      stop("Invalid stored image: ", image_name)
    }
    
    list(
      image_name = image_name,
      image = grDevices::as.raster(image_array),
      image_width = dims[2L],
      image_height = dims[1L],
      lowres_scale = scale_value,
      points = pts
    )
  }
  
  
  # 04_CREATE_MISSING_BUNDLES_IN_ONE_SEURAT_LOAD ---------------------------------
  
  images <- unique(animals$sample_id)
  
  missing_images <- images[
    !vapply(images, function(x) file.exists(bundle_path(x)), logical(1))
  ]
  
  if (length(missing_images)) {
    
    if (!requireNamespace("qs2", quietly = TRUE) ||
        !requireNamespace("SeuratObject", quietly = TRUE)) {
      stop("Packages qs2 and SeuratObject are required for extraction.")
    }
    
    loadNamespace("SeuratObject")
    
    if (!exists(
      "merged_filt_KNDy_reclassified",
      envir = .GlobalEnv,
      inherits = FALSE
    )) {
      
      if (!file.exists(input_file)) {
        stop("QS2 file not found: ", input_file)
      }
      
      gc(full = TRUE)
      
      cat("\nLoading Seurat ONCE to extract missing image bundles...\n")
      
      assign(
        "merged_filt_KNDy_reclassified",
        qs2::qs_read(input_file, nthreads = 1),
        envir = .GlobalEnv
      )
    }
    
    for (image_name in missing_images) {
      
      cat("\nExtracting: ", image_name, "\n", sep = "")
      
      b <- extract_bundle(
        get("merged_filt_KNDy_reclassified", envir = .GlobalEnv),
        image_name
      )
      
      validate_bundle(b, image_name)
      
      saveRDS(b, bundle_path(image_name))
      
      check <- readRDS(bundle_path(image_name))
      validate_bundle(check, image_name)
      
      if (!identical(check$points$barcode, b$points$barcode)) {
        stop("Bundle verification failed: ", image_name)
      }
      
      rm(b, check)
      gc(full = TRUE)
    }
    
  } else {
    
    cat("\nAll image bundles already exist. Seurat will NOT be loaded.\n")
  }
  
  # Release known full-object references before interactive drawing.
  release_names <- intersect(
    c(
      "merged_filt_KNDy_reclassified", "obj",
      "md", "astro_md", "plot_md",
      "img", "plots", "p_tissue", "p_mouse", "arc_review"
    ),
    ls(envir = .GlobalEnv)
  )
  
  if (length(release_names)) {
    rm(list = release_names, envir = .GlobalEnv)
  }
  
  gc(full = TRUE)
  
  
  # 05_LOAD_APPROVAL_MANIFEST ---------------------------------------------------
  
  if (file.exists(manifest_file)) {
    
    approved <- read.csv(
      manifest_file,
      colClasses = "character",
      stringsAsFactors = FALSE
    )
    
    if (!all(
      c("sample_id", "mouse_id", "treatment", "polygon_id", "polygon_file")
      %in% names(approved)
    )) {
      stop("Approval manifest has unexpected columns.")
    }
    
    if (anyDuplicated(approved$mouse_id)) {
      stop("Manifest contains multiple approved entries for one mouse.")
    }
    
  } else {
    
    approved <- data.frame(
      sample_id = character(),
      mouse_id = character(),
      treatment = character(),
      polygon_id = character(),
      polygon_file = character(),
      stringsAsFactors = FALSE
    )
  }
  
  # Reuse the specific outline you already reviewed and saved.
  known_file <- file.path(
    output_dir,
    "986_ARC_02_vertices.csv"
  )
  
  if (
    !"986" %in% approved$mouse_id &&
    file.exists(known_file)
  ) {
    
    known <- read.csv(
      known_file,
      colClasses = "character",
      stringsAsFactors = FALSE
    )
    
    if (
      !all(c("sample_id", "mouse_id", "polygon_id") %in% names(known)) ||
      nrow(known) < 3L ||
      !all(known$mouse_id == "986") ||
      !all(known$sample_id == "sample_992_986") ||
      !all(known$polygon_id == "986_ARC_02")
    ) {
      stop("Previously approved 986_ARC_02 file failed identity checks.")
    }
    
    approved <- rbind(
      approved,
      data.frame(
        sample_id = "sample_992_986",
        mouse_id = "986",
        treatment = "ctrl",
        polygon_id = "986_ARC_02",
        polygon_file = known_file,
        stringsAsFactors = FALSE
      )
    )
    
    write.csv(approved, manifest_file, row.names = FALSE)
    
    cat("\nReusing your approved 986_ARC_02 polygon.\n")
  }
  
  if (
    nrow(approved) &&
    any(!file.exists(approved$polygon_file))
  ) {
    stop("An approved polygon file listed in the manifest is missing.")
  }
  
  
  # 06_DRAW_ONE_MOUSE -----------------------------------------------------------
  
  draw_mouse <- function(b, target_mouse) {
    
    colors <- c(
      "AGRP+ Neurons (ARC)" = "#00BFC4",
      "POMC+ Neurons (ARC)" = "#FF00A6"
    )
    
    mouse <- as.character(b$points$mouse_id)
    labels <- as.character(b$points$cell_type_detailed)
    
    selected <- (
      !is.na(mouse) &
        mouse == target_mouse &
        !is.na(labels) &
        labels %in% names(colors)
    )
    
    graphics::par(mar = c(1, 1, 4, 1))
    graphics::plot.new()
    
    graphics::plot.window(
      xlim = c(0, b$image_width),
      ylim = c(b$image_height, 0),
      asp = 1,
      xaxs = "i",
      yaxs = "i"
    )
    
    graphics::rasterImage(
      b$image,
      xleft = 0,
      ybottom = b$image_height,
      xright = b$image_width,
      ytop = 0,
      interpolate = FALSE
    )
    
    graphics::points(
      b$points$x_lowres[selected],
      b$points$y_lowres[selected],
      pch = 16,
      cex = 0.45,
      col = unname(colors[labels[selected]])
    )
    
    graphics::legend(
      "topright",
      legend = c("AGRP annotation", "POMC annotation"),
      col = unname(colors),
      pch = 16,
      bg = "white",
      cex = 0.8
    )
    
    graphics::title(
      main = paste(b$image_name, "| Mouse", target_mouse),
      sub = "Confirm alignment; outline ARC using anatomy and landmarks"
    )
  }
  
  
  # 07_SEQUENTIAL_ANNOTATION ----------------------------------------------------
  
  annotation_device <- NULL
  stop_requested <- FALSE
  
  for (i in seq_len(nrow(animals))) {
    
    image_name <- animals$sample_id[i]
    target_mouse <- animals$mouse_id[i]
    treatment <- animals$treatment[i]
    
    if (target_mouse %in% approved$mouse_id) {
      cat("\nSkipping approved mouse: ", target_mouse, "\n", sep = "")
      next
    }
    
    # Load only the current image's lightweight bundle.
    b <- readRDS(bundle_path(image_name))
    validate_bundle(b, image_name)
    
    mouse <- as.character(b$points$mouse_id)
    labels <- as.character(b$points$cell_type_detailed)
    
    target_rows <- !is.na(mouse) & mouse == target_mouse
    
    if (!any(target_rows)) {
      stop("Mouse not found in bundle: ", target_mouse)
    }
    
    actual_treatments <- unique(
      as.character(b$points$treatment[target_rows])
    )
    
    if (
      anyNA(actual_treatments) ||
      !identical(actual_treatments, treatment)
    ) {
      stop("Unexpected treatment assignment for mouse: ", target_mouse)
    }
    
    landmark_rows <- (
      target_rows &
        !is.na(labels) &
        labels %in% c(
          "AGRP+ Neurons (ARC)",
          "POMC+ Neurons (ARC)"
        )
    )
    
    if (!any(landmark_rows)) {
      stop("No AGRP/POMC landmarks found for mouse: ", target_mouse)
    }
    
    outside <- with(
      b$points,
      x_lowres < 0 | x_lowres > b$image_width |
        y_lowres < 0 | y_lowres > b$image_height
    )
    
    if (any(outside)) {
      stop("Out-of-image coordinates in bundle: ", image_name)
    }
    
    cat(
      "\n------------------------------------------------------------",
      "\nAnimal ", i, " of ", nrow(animals),
      "\nMouse: ", target_mouse,
      "\nTreatment: ", treatment,
      "\nImage: ", image_name,
      "\n------------------------------------------------------------\n",
      sep = ""
    )
    
    print(table(labels[landmark_rows]))
    
    # Reuse a single graphics window while it remains open.
    if (
      is.null(annotation_device) ||
      !annotation_device %in% grDevices::dev.list()
    ) {
      grDevices::windows(width = 12, height = 9)
      annotation_device <- grDevices::dev.cur()
    } else {
      grDevices::dev.set(annotation_device)
    }
    
    repeat {
      
      draw_mouse(b, target_mouse)
      
      cat(
        "\nConfirm that landmarks align with the intended tissue.",
        "\nLeft-click boundary vertices in order.",
        "\nRight-click and select Stop to finish drawing.\n"
      )
      
      clicks <- graphics::locator(
        n = 200,
        type = "o",
        pch = 16,
        cex = 0.6,
        col = "#00A000",
        lwd = 2
      )
      
      valid <- (
        !is.null(clicks) &&
          nrow(unique(data.frame(x = clicks$x, y = clicks$y))) >= 3L
      )
      
      if (valid) {
        valid <- !any(
          !is.finite(clicks$x) |
            !is.finite(clicks$y) |
            clicks$x < 0 |
            clicks$x > b$image_width |
            clicks$y < 0 |
            clicks$y > b$image_height
        )
      }
      
      if (!valid) {
        
        answer <- tolower(trimws(readline(
          "\nInvalid/cancelled outline. Type redraw to retry, or stop to pause: "
        )))
        
        if (answer == "redraw") {
          next
        }
        
        stop_requested <- TRUE
        break
      }
      
      # Choose an unused filename without overwriting earlier attempts.
      number <- 1L
      
      repeat {
        
        polygon_id <- sprintf(
          "%s_ARC_%02d",
          target_mouse,
          number
        )
        
        polygon_file <- file.path(
          output_dir,
          paste0(polygon_id, "_vertices.csv")
        )
        
        if (!file.exists(polygon_file)) break
        
        number <- number + 1L
      }
      
      candidate <- data.frame(
        sample_id = image_name,
        mouse_id = target_mouse,
        region = "ARC",
        polygon_id = polygon_id,
        vertex_order = seq_along(clicks$x),
        x_lowres = clicks$x,
        y_lowres = clicks$y,
        x_fullres = clicks$x / b$lowres_scale,
        y_fullres = clicks$y / b$lowres_scale,
        stringsAsFactors = FALSE
      )
      
      draw_mouse(b, target_mouse)
      
      graphics::polygon(
        candidate$x_lowres,
        candidate$y_lowres,
        border = "#00A000",
        col = NA,
        lwd = 2
      )
      
      graphics::text(
        mean(candidate$x_lowres),
        mean(candidate$y_lowres),
        labels = polygon_id,
        col = "#006600",
        cex = 0.8,
        pos = 3
      )
      
      repeat {
        
        answer <- tolower(trimws(readline(
          paste0(
            "\nReview mouse ", target_mouse,
            ". Type yes to save, redraw to retry, or stop to pause: "
          )
        )))
        
        if (answer %in% c("yes", "redraw", "stop")) break
        
        cat("\nPlease enter yes, redraw, or stop.\n")
      }
      
      if (answer == "redraw") next
      
      if (answer == "stop") {
        stop_requested <- TRUE
        break
      }
      
      if (file.exists(polygon_file)) {
        stop("Output file already exists. Nothing overwritten.")
      }
      
      write.csv(candidate, polygon_file, row.names = FALSE)
      
      # Verify the saved vertex coordinates before recording approval.
      check <- read.csv(
        polygon_file,
        colClasses = c(
          sample_id = "character",
          mouse_id = "character",
          region = "character",
          polygon_id = "character"
        ),
        stringsAsFactors = FALSE
      )
      
      if (!isTRUE(all.equal(
        check,
        candidate,
        check.attributes = FALSE,
        tolerance = 1e-10
      ))) {
        stop("Polygon verification failed: ", polygon_file)
      }
      
      approved <- rbind(
        approved,
        data.frame(
          sample_id = image_name,
          mouse_id = target_mouse,
          treatment = treatment,
          polygon_id = polygon_id,
          polygon_file = polygon_file,
          stringsAsFactors = FALSE
        )
      )
      
      # Update the small approval manifest after EACH saved animal.
      write.csv(approved, manifest_file, row.names = FALSE)
      
      cat(
        "\nSaved and approved: ", polygon_id,
        "\nApproved animals: ", nrow(approved), "/8\n",
        sep = ""
      )
      
      break
    }
    
    rm(b)
    gc(full = TRUE)
    
    if (stop_requested) break
  }
  
  
  # 08_SUMMARY -----------------------------------------------------------------
  
  cat("\nAPPROVED ARC OUTLINES\n")
  
  print(
    approved[, c("mouse_id", "treatment", "polygon_id")],
    row.names = FALSE
  )
  
  remaining <- animals$mouse_id[
    !animals$mouse_id %in% approved$mouse_id
  ]
  
  if (length(remaining)) {
    
    cat(
      "\nPaused. Remaining mice: ",
      paste(remaining, collapse = ", "),
      "\nRerun this complete script to resume.",
      "\nApproved animals will be skipped.\n",
      sep = ""
    )
    
  } else {
    
    cat(
      "\nAll eight animals have approved ARC polygons.",
      "\nUse approved_ARC_polygons.csv to select the intended outlines.",
      "\nOlder unapproved polygon CSVs are NOT included automatically.\n"
    )
  }
  
})


# =============================================================================
# ARC POLYGON-TO-BIN ASSIGNMENT AND ASTROCYTE COVERAGE QC
#
# INPUTS
#   approved_ARC_polygons.csv
#   Approved polygon vertex CSVs
#   Four lightweight annotation bundles
#
# OUTPUTS
#   Bin-to-region assignments for each capture area
#   Combined astrocyte-bin assignments
#   Per-mouse coverage summaries
#   Eight tissue/astrocyte/polygon QC images
#
# MEMORY
#   Does NOT load Seurat.
#   Processes one image bundle at a time.
#
# REGION LABELS
#   ARC        = bin center inside/on the approved polygon for its own mouse
#   Unassigned = outside the ARC; not a validated comparator region
# =============================================================================

local({
  
  options(error = NULL)
  
  # 01_CONFIGURATION -----------------------------------------------------------
  
  annotation_dir <- paste0(
    "E:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/Dataout/ARC_annotation"
  )
  
  manifest_file <- file.path(
    annotation_dir,
    "approved_ARC_polygons.csv"
  )
  
  run_name <- paste0(
    "ARC_bin_assignment_",
    format(Sys.time(), "%Y%m%d_%H%M%S")
  )
  
  result_dir <- file.path(annotation_dir, run_name)
  
  if (dir.exists(result_dir)) {
    stop("Output directory already exists. Run again after one second.")
  }
  
  if (!file.exists(manifest_file)) {
    stop("Approval manifest not found: ", manifest_file)
  }
  
  # Install sp only if it is missing.
  if (!requireNamespace("sp", quietly = TRUE)) {
    install.packages(
      "sp",
      repos = "https://cloud.r-project.org"
    )
  }
  
  if (!requireNamespace("sp", quietly = TRUE)) {
    stop("Package sp could not be loaded.")
  }
  
  expected <- data.frame(
    sample_id = c(
      "sample_992_986", "sample_992_986",
      "sample_993_987", "sample_993_987",
      "sample_979_984", "sample_979_984",
      "sample_TL_982", "sample_TL_982"
    ),
    mouse_id = c(
      "986", "992", "987", "993",
      "979", "984", "TL", "982"
    ),
    treatment = c(
      "ctrl", "E2", "ctrl", "E2",
      "DHT", "DHT+E2", "DHT", "DHT+E2"
    ),
    stringsAsFactors = FALSE
  )
  
  
  # 02_VALIDATE_APPROVAL_MANIFEST -----------------------------------------------
  
  approved <- read.csv(
    manifest_file,
    colClasses = "character",
    stringsAsFactors = FALSE
  )
  
  manifest_columns <- c(
    "sample_id", "mouse_id", "treatment",
    "polygon_id", "polygon_file"
  )
  
  if (
    !all(manifest_columns %in% names(approved)) ||
    anyNA(approved[, manifest_columns, drop = FALSE])
  ) {
    stop("Approval manifest has missing columns or missing values.")
  }
  
  if (
    nrow(approved) != 8L ||
    anyDuplicated(approved$mouse_id) ||
    !setequal(approved$mouse_id, expected$mouse_id)
  ) {
    stop("Expected exactly one approved polygon for each of the eight mice.")
  }
  
  approved <- approved[
    match(expected$mouse_id, approved$mouse_id),
    ,
    drop = FALSE
  ]
  
  if (
    !identical(approved$sample_id, expected$sample_id) ||
    !identical(approved$treatment, expected$treatment)
  ) {
    stop("Manifest sample/treatment assignments do not match the known design.")
  }
  
  if (any(!file.exists(approved$polygon_file))) {
    stop("At least one approved polygon file is missing.")
  }
  
  images <- unique(approved$sample_id)
  
  bundle_files <- file.path(
    annotation_dir,
    paste0(images, "_annotation_bundle.rds")
  )
  
  if (any(!file.exists(bundle_files))) {
    stop("At least one lightweight image bundle is missing.")
  }
  
  dir.create(result_dir, recursive = TRUE)
  dir.create(file.path(result_dir, "assignments"))
  dir.create(file.path(result_dir, "QC_images"))
  
  # Preserve the exact set of approved polygons used for this run.
  write.csv(
    approved,
    file.path(result_dir, "approved_polygons_used.csv"),
    row.names = FALSE
  )
  
  
  # 03_QC_IMAGE_FUNCTION --------------------------------------------------------
  
  save_qc_image <- function(b, pts, poly, mouse_id, treatment, filename) {
    
    grDevices::png(
      filename = filename,
      width = 1800,
      height = 1300,
      res = 160
    )
    
    on.exit(grDevices::dev.off(), add = TRUE)
    
    graphics::par(mar = c(1, 1, 4, 1))
    graphics::plot.new()
    
    graphics::plot.window(
      xlim = c(0, b$image_width),
      ylim = c(b$image_height, 0),
      asp = 1,
      xaxs = "i",
      yaxs = "i"
    )
    
    graphics::rasterImage(
      b$image,
      xleft = 0,
      ybottom = b$image_height,
      xright = b$image_width,
      ytop = 0,
      interpolate = FALSE
    )
    
    astro <- (
      as.character(pts$mouse_id) == mouse_id &
        !is.na(pts$cell_type_detailed) &
        as.character(pts$cell_type_detailed) == "Astrocytes"
    )
    
    inside <- astro & pts$anatomical_region == "ARC"
    outside <- astro & pts$anatomical_region == "Unassigned"
    
    graphics::points(
      pts$x_lowres[outside],
      pts$y_lowres[outside],
      pch = 16,
      cex = 0.22,
      col = grDevices::adjustcolor("#00BFC4", alpha.f = 0.45)
    )
    
    graphics::points(
      pts$x_lowres[inside],
      pts$y_lowres[inside],
      pch = 16,
      cex = 0.35,
      col = "#FF00A6"
    )
    
    graphics::polygon(
      poly$x_lowres,
      poly$y_lowres,
      border = "#00A000",
      col = NA,
      lwd = 2
    )
    
    graphics::legend(
      "topright",
      legend = c(
        paste0("ARC astrocyte bins: ", sum(inside)),
        paste0("Outside ARC, unassigned: ", sum(outside)),
        "Approved ARC outline"
      ),
      col = c("#FF00A6", "#00BFC4", "#00A000"),
      pch = c(16, 16, NA),
      lty = c(NA, NA, 1),
      lwd = c(NA, NA, 2),
      bg = "white",
      cex = 0.75
    )
    
    graphics::title(
      main = paste("Mouse", mouse_id, "|", treatment),
      sub = paste(b$image_name, "| ARC astrocyte coverage QC")
    )
  }
  
  
  # 04_PROCESS_ONE_IMAGE_AT_A_TIME ----------------------------------------------
  
  summaries <- list()
  astro_tables <- list()
  all_barcode_lists <- list()
  
  for (image_name in images) {
    
    cat("\nProcessing image: ", image_name, "\n", sep = "")
    
    b <- readRDS(
      file.path(
        annotation_dir,
        paste0(image_name, "_annotation_bundle.rds")
      )
    )
    
    required <- c(
      "barcode", "sample_id", "mouse_id", "treatment",
      "cell_type_detailed",
      "x_fullres", "y_fullres", "x_lowres", "y_lowres"
    )
    
    if (
      !identical(b$image_name, image_name) ||
      !is.data.frame(b$points) ||
      !all(required %in% names(b$points))
    ) {
      stop("Invalid bundle: ", image_name)
    }
    
    pts <- b$points[, required, drop = FALSE]
    
    for (column in c(
      "barcode", "sample_id", "mouse_id",
      "treatment", "cell_type_detailed"
    )) {
      pts[[column]] <- as.character(pts[[column]])
    }
    
    if (
      anyNA(pts$barcode) ||
      anyDuplicated(pts$barcode) ||
      anyNA(pts$mouse_id) ||
      anyNA(pts$sample_id) ||
      any(pts$sample_id != image_name)
    ) {
      stop("Invalid barcodes or sample/mouse assignments: ", image_name)
    }
    
    coordinate_columns <- c(
      "x_fullres", "y_fullres", "x_lowres", "y_lowres"
    )
    
    if (any(!is.finite(as.matrix(pts[, coordinate_columns])))) {
      stop("Invalid spatial coordinates: ", image_name)
    }
    
    image_manifest <- approved[
      approved$sample_id == image_name,
      ,
      drop = FALSE
    ]
    
    if (!setequal(unique(pts$mouse_id), image_manifest$mouse_id)) {
      stop("Bundle mouse IDs do not match the manifest: ", image_name)
    }
    
    pts$anatomical_region <- "Unassigned"
    pts$ARC_polygon_id <- NA_character_
    pts$ARC_boundary_bin <- FALSE
    
    for (j in seq_len(nrow(image_manifest))) {
      
      entry <- image_manifest[j, , drop = FALSE]
      mouse_id <- entry$mouse_id
      
      poly <- read.csv(
        entry$polygon_file,
        colClasses = c(
          sample_id = "character",
          mouse_id = "character",
          region = "character",
          polygon_id = "character"
        ),
        stringsAsFactors = FALSE
      )
      
      polygon_columns <- c(
        "sample_id", "mouse_id", "region", "polygon_id",
        "vertex_order",
        "x_fullres", "y_fullres", "x_lowres", "y_lowres"
      )
      
      if (
        !all(polygon_columns %in% names(poly)) ||
        nrow(poly) < 3L ||
        anyNA(poly[, polygon_columns, drop = FALSE])
      ) {
        stop("Incomplete polygon: ", entry$polygon_id)
      }
      
      if (
        !all(poly$sample_id == image_name) ||
        !all(poly$mouse_id == mouse_id) ||
        !all(poly$region == "ARC") ||
        !all(poly$polygon_id == entry$polygon_id)
      ) {
        stop("Polygon identity mismatch: ", entry$polygon_id)
      }
      
      if (
        anyDuplicated(poly$vertex_order) ||
        any(!is.finite(as.matrix(
          poly[, c(
            "vertex_order", "x_fullres", "y_fullres",
            "x_lowres", "y_lowres"
          )]
        )))
      ) {
        stop("Invalid polygon vertices: ", entry$polygon_id)
      }
      
      poly <- poly[order(poly$vertex_order), , drop = FALSE]
      
      if (nrow(unique(poly[, c("x_fullres", "y_fullres")])) < 3L) {
        stop("Fewer than three distinct vertices: ", entry$polygon_id)
      }
      
      # Check that saved display and original coordinates agree.
      if (
        any(abs(poly$x_lowres - poly$x_fullres * b$lowres_scale) > 1e-5) ||
        any(abs(poly$y_lowres - poly$y_fullres * b$lowres_scale) > 1e-5)
      ) {
        stop("Polygon coordinate-scale mismatch: ", entry$polygon_id)
      }
      
      mouse_rows <- which(pts$mouse_id == mouse_id)
      
      observed_treatment <- unique(pts$treatment[mouse_rows])
      
      if (
        anyNA(observed_treatment) ||
        !identical(observed_treatment, entry$treatment)
      ) {
        stop("Treatment mismatch for mouse: ", mouse_id)
      }
      
      # sp returns:
      # 0 = outside, 1 = inside, 2 = edge, 3 = vertex.
      # Include inside, edge, and vertex locations in ARC.
      membership <- sp::point.in.polygon(
        point.x = pts$x_fullres[mouse_rows],
        point.y = pts$y_fullres[mouse_rows],
        pol.x = poly$x_fullres,
        pol.y = poly$y_fullres
      )
      
      arc_rows <- mouse_rows[membership > 0L]
      
      pts$anatomical_region[arc_rows] <- "ARC"
      pts$ARC_polygon_id[arc_rows] <- entry$polygon_id
      pts$ARC_boundary_bin[mouse_rows] <- membership %in% c(2L, 3L)
      
      is_astro <- (
        !is.na(pts$cell_type_detailed[mouse_rows]) &
          pts$cell_type_detailed[mouse_rows] == "Astrocytes"
      )
      
      n_total <- length(mouse_rows)
      n_arc <- sum(membership > 0L)
      n_astro <- sum(is_astro)
      n_arc_astro <- sum(is_astro & membership > 0L)
      n_outside_astro <- sum(is_astro & membership == 0L)
      
      # Geometric polygon area in image-coordinate units, NOT micrometres.
      xx <- poly$x_fullres
      yy <- poly$y_fullres
      next_vertex <- c(seq.int(2L, length(xx)), 1L)
      
      polygon_area <- abs(sum(
        xx * yy[next_vertex] - yy * xx[next_vertex]
      )) / 2
      
      summaries[[mouse_id]] <- data.frame(
        sample_id = image_name,
        mouse_id = mouse_id,
        treatment = entry$treatment,
        polygon_id = entry$polygon_id,
        total_bins = n_total,
        ARC_bins = n_arc,
        unassigned_bins = n_total - n_arc,
        total_astrocyte_bins = n_astro,
        ARC_astrocyte_bins = n_arc_astro,
        unassigned_astrocyte_bins = n_outside_astro,
        pct_astrocyte_bins_in_ARC = if (n_astro > 0) {
          100 * n_arc_astro / n_astro
        } else {
          NA_real_
        },
        pct_ARC_bins_annotated_astrocytes = if (n_arc > 0) {
          100 * n_arc_astro / n_arc
        } else {
          NA_real_
        },
        boundary_bins = sum(membership %in% c(2L, 3L)),
        polygon_area_fullres_pixel_squared = polygon_area,
        stringsAsFactors = FALSE
      )
      
      if (n_arc_astro == 0L) {
        warning("No ARC astrocyte bins selected for mouse ", mouse_id)
      }
      
      save_qc_image(
        b = b,
        pts = pts,
        poly = poly,
        mouse_id = mouse_id,
        treatment = entry$treatment,
        filename = file.path(
          result_dir,
          "QC_images",
          paste0("mouse_", mouse_id, "_ARC_astrocytes_QC.png")
        )
      )
      
      cat(
        "  Mouse ", mouse_id,
        ": ", n_arc, " ARC bins; ",
        n_arc_astro, " ARC astrocyte bins.\n",
        sep = ""
      )
    }
    
    # Save full regional assignments for this capture area.
    saveRDS(
      pts,
      file.path(
        result_dir,
        "assignments",
        paste0(image_name, "_bin_regions.rds")
      )
    )
    
    write.csv(
      pts,
      file.path(
        result_dir,
        "assignments",
        paste0(image_name, "_bin_regions.csv")
      ),
      row.names = FALSE
    )
    
    astro_tables[[image_name]] <- pts[
      !is.na(pts$cell_type_detailed) &
        pts$cell_type_detailed == "Astrocytes",
      ,
      drop = FALSE
    ]
    
    all_barcode_lists[[image_name]] <- pts$barcode
    
    rm(b, pts)
    gc(full = TRUE)
  }
  
  
  # 05_COMBINE_AND_SAVE_SUMMARIES -----------------------------------------------
  
  all_barcodes <- unlist(all_barcode_lists, use.names = FALSE)
  
  if (anyDuplicated(all_barcodes)) {
    stop(
      "Duplicated barcodes across capture areas. ",
      "Resolve before joining assignments to expression data."
    )
  }
  
  summary_table <- do.call(rbind, summaries)
  rownames(summary_table) <- NULL
  
  summary_table <- summary_table[
    match(expected$mouse_id, summary_table$mouse_id),
    ,
    drop = FALSE
  ]
  
  astro_assignments <- do.call(rbind, astro_tables)
  rownames(astro_assignments) <- NULL
  
  saveRDS(
    astro_assignments,
    file.path(result_dir, "all_astrocyte_bin_regions.rds")
  )
  
  write.csv(
    astro_assignments,
    file.path(result_dir, "all_astrocyte_bin_regions.csv"),
    row.names = FALSE
  )
  
  write.csv(
    summary_table,
    file.path(result_dir, "ARC_coverage_summary_by_mouse.csv"),
    row.names = FALSE
  )
  
  treatment_summary <- aggregate(
    summary_table[
      ,
      c(
        "total_bins", "ARC_bins",
        "total_astrocyte_bins", "ARC_astrocyte_bins"
      )
    ],
    by = list(treatment = summary_table$treatment),
    FUN = sum
  )
  
  treatment_summary$n_mice <- as.integer(
    table(summary_table$treatment)[treatment_summary$treatment]
  )
  
  write.csv(
    treatment_summary,
    file.path(result_dir, "ARC_coverage_summary_by_treatment.csv"),
    row.names = FALSE
  )
  
  capture.output(
    sessionInfo(),
    file = file.path(result_dir, "sessionInfo.txt")
  )
  
  cat("\nARC COVERAGE BY MOUSE\n")
  
  print(
    summary_table[
      ,
      c(
        "mouse_id", "treatment", "ARC_bins",
        "ARC_astrocyte_bins",
        "unassigned_astrocyte_bins",
        "pct_astrocyte_bins_in_ARC"
      )
    ],
    row.names = FALSE
  )
  
  cat(
    "\nCompleted polygon-to-bin assignment.",
    "\nOutput folder: ", result_dir,
    "\nReview all eight images in QC_images.",
    "\nOutside-ARC bins remain Unassigned.",
    "\nNo Seurat object was loaded or modified.\n",
    sep = ""
  )
  
})

# =============================================================================
# COMPLETE ARC ASTROCYTE ANALYSIS
# REBUILD SPATIAL LABELS + ALL SIX DGE COMPARISONS + GO/REACTOME ORA
#
# Run in a fresh R session WITHOUT restoring .RData.
# Run this ENTIRE block or save it as a script and source it.
#
# DOES NOT DEPEND ON:
#   ARC_bin_assignment_20261027_095317
#
# REQUIRED INPUTS:
#   Original merged_filt_KNDy_reclassified.qs2
#   ARC_annotation/approved_ARC_polygons.csv
#   Approved polygon CSVs referenced by the manifest
#   Four ARC_annotation/*_annotation_bundle.rds files
#
# OUTPUTS:
#   ARC_annotation/ARC_analysis/Cache/
#   ARC_annotation/ARC_analysis/Run_<timestamp>/
#
# DGE:
#   Pooled-bin Wilcoxon tests using Seurat FindMarkers()
#   Positive log2FC = higher expression in group1
#
# LIMITATIONS:
#   Bins are not necessarily individual cells.
#   Animal replication and spatial correlation are not modeled.
#   Outside_ARC means remaining sampled tissue.
#   Separate location tests are not a regional interaction.
#
# MEMORY:
#   Full Seurat object is loaded only if a matching cache is unavailable.
#   Full object is released before normalization and downstream analysis.
#   No full-object update, image plotting, scaling, PCA, or integration.
# =============================================================================

local({
  
  options(
    error = NULL,
    repos = c(CRAN = "https://cloud.r-project.org"),
    timeout = 1800
  )
  
  set.seed(1234)
  
  
  # 01_CONFIGURATION -----------------------------------------------------------
  
  base_dir <- paste0(
    "E:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output"
  )
  
  source_file <- file.path(
    base_dir,
    "objects",
    "merged_filt_KNDy_reclassified.qs2"
  )
  
  annotation_dir <- file.path(
    base_dir,
    "Dataout",
    "ARC_annotation"
  )
  
  manifest_file <- file.path(
    annotation_dir,
    "approved_ARC_polygons.csv"
  )
  
  analysis_root <- file.path(
    annotation_dir,
    "ARC_analysis"
  )
  
  cache_dir <- file.path(analysis_root, "Cache")
  
  cache_file <- file.path(
    cache_dir,
    "astrocyte_RNA_LogNormalize.rds"
  )
  
  cache_info_file <- file.path(
    cache_dir,
    "astrocyte_cache_provenance.rds"
  )
  
  INSTALL_MISSING_PACKAGES <- TRUE
  
  MIN_PCT <- 0.10
  DEG_FDR <- 0.05
  DEG_LOG2FC <- 0.25
  
  ORA_FDR <- 0.05
  MIN_GENE_SET_SIZE <- 10L
  MAX_GENE_SET_SIZE <- 500L
  
  comparisons <- data.frame(
    contrast = c(
      "DHT_vs_ctrl",
      "DHT_vs_DHTplusE2",
      "DHT_vs_E2",
      "DHTplusE2_vs_ctrl",
      "DHTplusE2_vs_E2",
      "E2_vs_ctrl"
    ),
    group1 = c(
      "DHT", "DHT", "DHT",
      "DHT+E2", "DHT+E2", "E2"
    ),
    group2 = c(
      "ctrl", "DHT+E2", "E2",
      "ctrl", "E2", "ctrl"
    ),
    stringsAsFactors = FALSE
  )
  
  locations <- c("Inside_ARC", "Outside_ARC")
  
  expected <- data.frame(
    sample_id = c(
      "sample_992_986", "sample_993_987",
      "sample_992_986", "sample_993_987",
      "sample_979_984", "sample_979_984",
      "sample_TL_982", "sample_TL_982"
    ),
    mouse_id = c(
      "986", "987", "992", "993",
      "979", "984", "TL", "982"
    ),
    treatment = c(
      "ctrl", "ctrl", "E2", "E2",
      "DHT", "DHT+E2", "DHT", "DHT+E2"
    ),
    stringsAsFactors = FALSE
  )
  
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  
  
  # 02_PACKAGES ----------------------------------------------------------------
  
  cran_packages <- c(
    "Seurat", "SeuratObject", "Matrix", "qs2", "future", "sp"
  )
  
  bioc_packages <- c(
    "AnnotationDbi", "org.Mm.eg.db",
    "clusterProfiler", "ReactomePA"
  )
  
  available <- function(pkg) {
    requireNamespace(pkg, quietly = TRUE)
  }
  
  missing_cran <- cran_packages[
    !vapply(cran_packages, available, logical(1))
  ]
  
  missing_bioc <- bioc_packages[
    !vapply(bioc_packages, available, logical(1))
  ]
  
  if (length(c(missing_cran, missing_bioc))) {
    
    if (!INSTALL_MISSING_PACKAGES) {
      stop(
        "Missing packages: ",
        paste(c(missing_cran, missing_bioc), collapse = ", ")
      )
    }
    
    if (length(missing_cran)) {
      install.packages(missing_cran)
    }
    
    if (length(missing_bioc)) {
      
      if (!available("BiocManager")) {
        install.packages("BiocManager")
      }
      
      BiocManager::install(
        missing_bioc,
        ask = FALSE,
        update = FALSE
      )
    }
  }
  
  for (pkg in c(cran_packages, bioc_packages)) {
    if (!available(pkg)) {
      stop("Package unavailable: ", pkg)
    }
  }
  
  future::plan(future::sequential)
  
  OrgDb <- getExportedValue(
    "org.Mm.eg.db",
    "org.Mm.eg.db"
  )
  
  
  # 03_VALIDATE_MANIFEST_AND_INPUT_FILES ----------------------------------------
  
  if (!file.exists(manifest_file)) {
    stop("Approval manifest missing: ", manifest_file)
  }
  
  approved <- read.csv(
    manifest_file,
    colClasses = "character",
    stringsAsFactors = FALSE
  )
  
  required_manifest <- c(
    "sample_id", "mouse_id", "treatment",
    "polygon_id", "polygon_file"
  )
  
  if (
    !all(required_manifest %in% names(approved)) ||
    anyNA(approved[, required_manifest, drop = FALSE])
  ) {
    stop("Approval manifest is incomplete.")
  }
  
  if (
    nrow(approved) != 8L ||
    anyDuplicated(approved$mouse_id) ||
    !setequal(approved$mouse_id, expected$mouse_id)
  ) {
    stop("Expected one approved polygon for each of the eight mice.")
  }
  
  approved <- approved[
    match(expected$mouse_id, approved$mouse_id),
    ,
    drop = FALSE
  ]
  
  if (
    !identical(approved$sample_id, expected$sample_id) ||
    !identical(approved$treatment, expected$treatment)
  ) {
    stop("Manifest sample/treatment identities do not match the design.")
  }
  
  # Resolve paths if polygon files were moved with the annotation directory.
  polygon_paths <- vapply(
    approved$polygon_file,
    function(path) {
      
      if (file.exists(path)) return(path)
      
      fallback <- file.path(
        annotation_dir,
        basename(gsub("\\\\", "/", path))
      )
      
      if (!file.exists(fallback)) {
        stop("Approved polygon missing: ", path)
      }
      
      fallback
    },
    character(1)
  )
  
  approved$polygon_file <- unname(polygon_paths)
  
  images <- unique(approved$sample_id)
  
  bundle_paths <- file.path(
    annotation_dir,
    paste0(images, "_annotation_bundle.rds")
  )
  
  if (any(!file.exists(bundle_paths))) {
    stop(
      "A lightweight image bundle is missing. ",
      "Keep all four annotation bundles in ARC_annotation."
    )
  }
  
  # Cache identity depends on the actual input files.
  source_identity <- if (file.exists(source_file)) {
    info <- file.info(source_file)
    list(
      path = normalizePath(source_file, winslash = "/"),
      size = unname(info$size),
      mtime = as.character(info$mtime)
    )
  } else {
    NULL
  }
  
  signature <- list(
    manifest_md5 = unname(tools::md5sum(manifest_file)),
    polygon_md5 = unname(tools::md5sum(approved$polygon_file)),
    bundle_md5 = unname(tools::md5sum(bundle_paths)),
    source = source_identity,
    assay = "RNA",
    layer = "counts",
    normalization = "LogNormalize",
    scale_factor = 10000
  )
  
  
  # 04_CREATE_NEW_RUN_STRUCTURE -------------------------------------------------
  
  run_dir <- file.path(
    analysis_root,
    paste0("Run_", format(Sys.time(), "%Y%m%d_%H%M%S"))
  )
  
  if (dir.exists(run_dir)) {
    stop("Run folder already exists. Retry after one second.")
  }
  
  dir.create(run_dir, recursive = TRUE)
  
  for (subdir in c(
    "Spatial_assignments", "Gene_mapping",
    "Mouse_expression", "Summaries"
  )) {
    dir.create(file.path(run_dir, subdir))
  }
  
  for (location in locations) {
    
    for (contrast in comparisons$contrast) {
      
      comparison_dir <- file.path(
        run_dir, location, contrast
      )
      
      dir.create(
        file.path(comparison_dir, "DGE"),
        recursive = TRUE
      )
      
      for (direction in c("UP", "DOWN")) {
        
        for (database in c("GO_BP", "Reactome")) {
          
          dir.create(
            file.path(
              comparison_dir, "ORA", direction, database
            ),
            recursive = TRUE
          )
        }
      }
    }
  }
  
  write.csv(
    approved,
    file.path(run_dir, "Spatial_assignments", "approved_polygons_used.csv"),
    row.names = FALSE
  )
  
  write.csv(
    comparisons,
    file.path(run_dir, "Summaries", "comparisons.csv"),
    row.names = FALSE
  )
  
  
  # 05_REBUILD_ASTROCYTE_SPATIAL_ASSIGNMENTS ------------------------------------
  # Processes one lightweight image bundle at a time.
  # Includes bin centers inside/on the boundary of their own mouse's polygon.
  
  astro_tables <- list()
  coverage_rows <- list()
  
  for (image_name in images) {
    
    cat("\nAssigning ARC locations: ", image_name, "\n", sep = "")
    
    b <- readRDS(
      file.path(
        annotation_dir,
        paste0(image_name, "_annotation_bundle.rds")
      )
    )
    
    required_points <- c(
      "barcode", "sample_id", "mouse_id",
      "treatment", "cell_type_detailed",
      "x_fullres", "y_fullres"
    )
    
    if (
      !identical(b$image_name, image_name) ||
      !all(required_points %in% names(b$points))
    ) {
      stop("Invalid bundle: ", image_name)
    }
    
    pts <- b$points[, required_points, drop = FALSE]
    
    for (column in c(
      "barcode", "sample_id", "mouse_id",
      "treatment", "cell_type_detailed"
    )) {
      pts[[column]] <- as.character(pts[[column]])
    }
    
    if (
      anyNA(pts[, c("barcode", "sample_id", "mouse_id", "treatment")]) ||
      anyDuplicated(pts$barcode) ||
      any(pts$sample_id != image_name) ||
      any(!is.finite(pts$x_fullres)) ||
      any(!is.finite(pts$y_fullres))
    ) {
      stop("Invalid bin identities/coordinates: ", image_name)
    }
    
    image_manifest <- approved[
      approved$sample_id == image_name,
      ,
      drop = FALSE
    ]
    
    if (!setequal(unique(pts$mouse_id), image_manifest$mouse_id)) {
      stop("Unexpected mouse IDs in bundle: ", image_name)
    }
    
    pts$ARC_location <- "Outside_ARC"
    pts$ARC_polygon_id <- NA_character_
    pts$ARC_boundary_bin <- FALSE
    
    for (j in seq_len(nrow(image_manifest))) {
      
      entry <- image_manifest[j, , drop = FALSE]
      
      poly <- read.csv(
        entry$polygon_file,
        colClasses = c(
          sample_id = "character",
          mouse_id = "character",
          region = "character",
          polygon_id = "character"
        ),
        stringsAsFactors = FALSE
      )
      
      required_poly <- c(
        "sample_id", "mouse_id", "region", "polygon_id",
        "vertex_order", "x_fullres", "y_fullres"
      )
      
      if (
        !all(required_poly %in% names(poly)) ||
        nrow(poly) < 3L ||
        anyNA(poly[, required_poly, drop = FALSE])
      ) {
        stop("Invalid polygon: ", entry$polygon_id)
      }
      
      if (
        !all(poly$sample_id == image_name) ||
        !all(poly$mouse_id == entry$mouse_id) ||
        !all(poly$region == "ARC") ||
        !all(poly$polygon_id == entry$polygon_id) ||
        anyDuplicated(poly$vertex_order) ||
        any(!is.finite(poly$x_fullres)) ||
        any(!is.finite(poly$y_fullres))
      ) {
        stop("Polygon identity/coordinate mismatch: ", entry$polygon_id)
      }
      
      poly <- poly[order(poly$vertex_order), , drop = FALSE]
      
      if (nrow(unique(poly[, c("x_fullres", "y_fullres")])) < 3L) {
        stop("Polygon has fewer than three distinct vertices.")
      }
      
      idx <- which(pts$mouse_id == entry$mouse_id)
      
      actual_treatment <- unique(pts$treatment[idx])
      
      if (!identical(actual_treatment, entry$treatment)) {
        stop("Treatment mismatch: ", entry$mouse_id)
      }
      
      membership <- sp::point.in.polygon(
        point.x = pts$x_fullres[idx],
        point.y = pts$y_fullres[idx],
        pol.x = poly$x_fullres,
        pol.y = poly$y_fullres
      )
      
      inside_idx <- idx[membership > 0L]
      
      pts$ARC_location[inside_idx] <- "Inside_ARC"
      pts$ARC_polygon_id[inside_idx] <- entry$polygon_id
      pts$ARC_boundary_bin[idx] <- membership %in% c(2L, 3L)
      
      astro <- (
        !is.na(pts$cell_type_detailed[idx]) &
          pts$cell_type_detailed[idx] == "Astrocytes"
      )
      
      coverage_rows[[entry$mouse_id]] <- data.frame(
        sample_id = image_name,
        mouse_id = entry$mouse_id,
        treatment = entry$treatment,
        polygon_id = entry$polygon_id,
        total_bins = length(idx),
        ARC_bins = sum(membership > 0L),
        ARC_astrocyte_bins = sum(astro & membership > 0L),
        outside_astrocyte_bins = sum(astro & membership == 0L),
        stringsAsFactors = FALSE
      )
    }
    
    astro_tables[[image_name]] <- pts[
      !is.na(pts$cell_type_detailed) &
        pts$cell_type_detailed == "Astrocytes",
      ,
      drop = FALSE
    ]
    
    rm(b, pts)
    gc(full = TRUE)
  }
  
  annotations <- do.call(rbind, astro_tables)
  rownames(annotations) <- NULL
  
  if (anyDuplicated(annotations$barcode)) {
    stop("Duplicate astrocyte barcodes across image bundles.")
  }
  
  rownames(annotations) <- annotations$barcode
  
  coverage <- do.call(rbind, coverage_rows)
  rownames(coverage) <- NULL
  
  write.csv(
    coverage,
    file.path(run_dir, "Spatial_assignments", "ARC_coverage_by_mouse.csv"),
    row.names = FALSE
  )
  
  saveRDS(
    annotations,
    file.path(run_dir, "Spatial_assignments", "astrocyte_bin_regions.rds")
  )
  
  write.csv(
    annotations,
    file.path(run_dir, "Spatial_assignments", "astrocyte_bin_regions.csv"),
    row.names = FALSE
  )
  
  cat("\nREBUILT ARC COVERAGE\n")
  print(coverage, row.names = FALSE)
  
  rm(astro_tables, coverage_rows)
  gc(full = TRUE)
  
  
  # 06_LOAD_OR_BUILD_ASTROCYTE_EXPRESSION_CACHE ---------------------------------
  
  use_cache <- FALSE
  
  if (file.exists(cache_file) && file.exists(cache_info_file)) {
    
    old_signature <- readRDS(cache_info_file)
    
    use_cache <- identical(old_signature, signature)
  }
  
  if (use_cache) {
    
    cat("\nLoading matching astrocyte-only cache...\n")
    astro <- readRDS(cache_file)
    
  } else {
    
    if (!file.exists(source_file)) {
      stop("Original QS2 file is required to build the cache.")
    }
    
    # A fresh R session is recommended so no unrelated full objects remain.
    gc(full = TRUE)
    
    cat("\nLoading full Seurat object ONCE...\n")
    
    s <- qs2::qs_read(source_file, nthreads = 1)
    
    if (!inherits(s, "Seurat") || !"RNA" %in% names(s@assays)) {
      stop("Expected a Seurat object with an RNA assay.")
    }
    
    if (!"counts" %in% SeuratObject::Layers(s[["RNA"]])) {
      stop("Expected a joined RNA counts layer.")
    }
    
    idx <- match(
      annotations$barcode,
      rownames(s@meta.data)
    )
    
    if (anyNA(idx)) {
      stop("Assigned astrocyte barcodes are missing from Seurat.")
    }
    
    identity_columns <- c(
      "sample_id", "mouse_id", "treatment", "cell_type_detailed"
    )
    
    if (!all(identity_columns %in% names(s@meta.data))) {
      stop("Source Seurat metadata is incomplete.")
    }
    
    for (column in identity_columns) {
      
      if (!identical(
        as.character(s@meta.data[[column]][idx]),
        as.character(annotations[[column]])
      )) {
        stop("Source metadata mismatch: ", column)
      }
    }
    
    counts <- SeuratObject::LayerData(
      s[["RNA"]],
      layer = "counts"
    )[, annotations$barcode, drop = FALSE]
    
    if (!inherits(counts, "sparseMatrix")) {
      stop("Expected sparse counts. Stopped to avoid dense processing.")
    }
    
    if (
      !identical(colnames(counts), annotations$barcode) ||
      any(!is.finite(counts@x)) ||
      any(counts@x < 0) ||
      any(abs(counts@x - round(counts@x)) > 1e-8)
    ) {
      stop("Invalid or misaligned astrocyte counts.")
    }
    
    # Release full expression object before constructing the smaller object.
    rm(s, idx)
    gc(full = TRUE)
    
    astro <- SeuratObject::CreateSeuratObject(
      counts = counts,
      assay = "RNA",
      meta.data = annotations,
      min.cells = 0,
      min.features = 0,
      project = "ARC_astrocyte_DGE"
    )
    
    rm(counts)
    gc(full = TRUE)
    
    if (any(astro$nCount_RNA <= 0)) {
      stop("Zero-count bins found. Resolve before normalization.")
    }
    
    astro <- Seurat::NormalizeData(
      astro,
      assay = "RNA",
      normalization.method = "LogNormalize",
      scale.factor = 10000,
      verbose = FALSE
    )
    
    saveRDS(astro, cache_file)
    saveRDS(signature, cache_info_file)
    
    cat("\nAstrocyte-only cache saved.\n")
  }
  
  if (
    !inherits(astro, "Seurat") ||
    !identical(colnames(astro), annotations$barcode) ||
    !all(c("counts", "data") %in%
         SeuratObject::Layers(astro[["RNA"]]))
  ) {
    stop("Invalid astrocyte cache.")
  }
  
  md <- astro[[]]
  
  for (column in c(
    "sample_id", "mouse_id", "treatment",
    "cell_type_detailed", "ARC_location"
  )) {
    
    if (
      !column %in% names(md) ||
      !identical(
        as.character(md[[column]]),
        as.character(annotations[[column]])
      )
    ) {
      stop("Cache metadata mismatch: ", column)
    }
  }
  
  group_counts <- as.data.frame(
    with(md, table(mouse_id, treatment, ARC_location))
  )
  
  group_counts <- group_counts[group_counts$Freq > 0, ]
  
  write.csv(
    group_counts,
    file.path(run_dir, "Summaries", "bin_counts_by_mouse.csv"),
    row.names = FALSE
  )
  
  
  # 07_GENE_MAPPING ------------------------------------------------------------
  
  genes <- rownames(astro[["RNA"]])
  
  valid_symbols <- intersect(
    genes,
    AnnotationDbi::keys(OrgDb, keytype = "SYMBOL")
  )
  
  if (!length(valid_symbols)) {
    stop("No mouse gene-symbol matches found.")
  }
  
  mapping_raw <- AnnotationDbi::select(
    OrgDb,
    keys = valid_symbols,
    keytype = "SYMBOL",
    columns = "ENTREZID"
  )
  
  mapping_raw <- unique(
    mapping_raw[
      !is.na(mapping_raw$SYMBOL) &
        !is.na(mapping_raw$ENTREZID),
      c("SYMBOL", "ENTREZID"),
      drop = FALSE
    ]
  )
  
  ambiguous <- names(which(table(mapping_raw$SYMBOL) > 1L))
  
  mapping <- mapping_raw[
    !mapping_raw$SYMBOL %in% ambiguous,
    ,
    drop = FALSE
  ]
  
  write.csv(
    mapping,
    file.path(run_dir, "Gene_mapping", "SYMBOL_to_ENTREZID_used.csv"),
    row.names = FALSE
  )
  
  write.csv(
    data.frame(
      gene = genes,
      status = ifelse(
        genes %in% ambiguous,
        "Ambiguous_excluded",
        ifelse(genes %in% mapping$SYMBOL, "Mapped", "Unmapped")
      )
    ),
    file.path(run_dir, "Gene_mapping", "mapping_audit.csv"),
    row.names = FALSE
  )
  
  map_ids <- function(symbols) {
    unique(mapping$ENTREZID[mapping$SYMBOL %in% symbols])
  }
  
  
  # 08_RUN_ALL_DGE_FIRST --------------------------------------------------------
  # Complete and save all 12 DGE analyses before enrichment begins.
  
  dge_summary <- list()
  
  for (location in locations) {
    
    for (k in seq_len(nrow(comparisons))) {
      
      contrast <- comparisons$contrast[k]
      group1 <- comparisons$group1[k]
      group2 <- comparisons$group2[k]
      
      comparison_dir <- file.path(run_dir, location, contrast)
      dge_dir <- file.path(comparison_dir, "DGE")
      
      cells1 <- rownames(md)[
        md$ARC_location == location & md$treatment == group1
      ]
      
      cells2 <- rownames(md)[
        md$ARC_location == location & md$treatment == group2
      ]
      
      if (length(cells1) < 3L || length(cells2) < 3L) {
        stop("Insufficient bins: ", location, " / ", contrast)
      }
      
      cat(
        "\nDGE: ", location, " / ", contrast,
        "\n", group1, ": ", length(cells1),
        " bins; ", group2, ": ", length(cells2), " bins.\n",
        sep = ""
      )
      
      de <- Seurat::FindMarkers(
        object = astro[["RNA"]],
        cells.1 = cells1,
        cells.2 = cells2,
        slot = "data",
        fc.slot = "data",
        norm.method = "LogNormalize",
        test.use = "wilcox",
        logfc.threshold = 0,
        min.pct = MIN_PCT,
        only.pos = FALSE,
        densify = FALSE,
        base = 2,
        fc.name = "avg_log2FC",
        verbose = FALSE
      )
      
      if (
        !nrow(de) ||
        !all(c("p_val", "avg_log2FC") %in% names(de))
      ) {
        stop("Unexpected DGE output: ", contrast, " / ", location)
      }
      
      de$gene <- rownames(de)
      de$FDR_BH <- stats::p.adjust(de$p_val, method = "BH")
      de$contrast <- contrast
      de$group1 <- group1
      de$group2 <- group2
      de$ARC_location <- location
      de$direction <- "Not_selected"
      
      selected <- (
        !is.na(de$FDR_BH) &
          de$FDR_BH < DEG_FDR &
          abs(de$avg_log2FC) >= DEG_LOG2FC
      )
      
      de$direction[selected & de$avg_log2FC > 0] <- "UP"
      de$direction[selected & de$avg_log2FC < 0] <- "DOWN"
      
      de <- de[
        order(de$FDR_BH, -abs(de$avg_log2FC)),
        ,
        drop = FALSE
      ]
      
      saveRDS(de, file.path(dge_dir, "all_tested_genes.rds"))
      
      write.csv(
        de,
        file.path(dge_dir, "all_tested_genes.csv"),
        row.names = FALSE
      )
      
      for (direction in c("UP", "DOWN")) {
        
        write.csv(
          de[de$direction == direction, , drop = FALSE],
          file.path(dge_dir, paste0(direction, "_DEGs.csv")),
          row.names = FALSE
        )
      }
      
      key <- paste(location, contrast, sep = "__")
      
      dge_summary[[key]] <- data.frame(
        ARC_location = location,
        contrast = contrast,
        group1 = group1,
        group2 = group2,
        bins_group1 = length(cells1),
        bins_group2 = length(cells2),
        tested_genes = nrow(de),
        UP = sum(de$direction == "UP"),
        DOWN = sum(de$direction == "DOWN"),
        stringsAsFactors = FALSE
      )
      
      write.csv(
        do.call(rbind, dge_summary),
        file.path(run_dir, "Summaries", "DGE_summary.csv"),
        row.names = FALSE
      )
      
      rm(de)
      gc(full = TRUE)
    }
  }
  
  
  # 09_PER_MOUSE_EXPRESSION_SUMMARIES -------------------------------------------
  # Descriptive summaries, not replicate-aware statistical tests.
  
  cat("\nSaving expression summaries by animal and location...\n")
  
  expression <- SeuratObject::LayerData(
    astro[["RNA"]],
    layer = "data"
  )
  
  for (location in locations) {
    
    for (mouse_id in expected$mouse_id) {
      
      cells <- rownames(md)[
        as.character(md$mouse_id) == mouse_id &
          md$ARC_location == location
      ]
      
      if (!length(cells)) next
      
      mouse_dir <- file.path(
        run_dir, "Mouse_expression", location, mouse_id
      )
      
      dir.create(mouse_dir, recursive = TRUE)
      
      values <- expression[, cells, drop = FALSE]
      detected <- Matrix::rowMeans(values > 0)
      
      values@x <- expm1(values@x)
      
      write.csv(
        data.frame(
          gene = rownames(values),
          mouse_id = mouse_id,
          treatment = unique(as.character(md[cells, "treatment"])),
          ARC_location = location,
          n_bins = length(cells),
          mean_normalized_expression = Matrix::rowMeans(values),
          fraction_detected = detected,
          stringsAsFactors = FALSE
        ),
        file.path(mouse_dir, "gene_expression_summary.csv"),
        row.names = FALSE
      )
      
      rm(values, detected)
    }
  }
  
  # Expression object no longer needed for ORA.
  rm(expression, astro)
  gc(full = TRUE)
  
  
  # 10_ORA_PLOTTING_FUNCTION ----------------------------------------------------
  
  plot_ora <- function(tab, filename, title) {
    
    sig <- tab[
      !is.na(tab$p.adjust) & tab$p.adjust < ORA_FDR,
      ,
      drop = FALSE
    ]
    
    if (!nrow(sig)) return(invisible(NULL))
    
    sig <- head(sig[order(sig$p.adjust), , drop = FALSE], 15L)
    sig <- sig[nrow(sig):1L, , drop = FALSE]
    
    grDevices::pdf(filename, width = 11, height = 7)
    on.exit(grDevices::dev.off(), add = TRUE)
    
    graphics::par(mar = c(5, 22, 4, 2))
    
    graphics::barplot(
      -log10(pmax(sig$p.adjust, .Machine$double.xmin)),
      names.arg = sig$Description,
      horiz = TRUE,
      las = 1,
      cex.names = 0.65,
      col = "#0072B2",
      border = NA,
      xlab = "-log10(BH-adjusted ORA P value)",
      main = title
    )
  }
  
  
  # 11_GO_AND_REACTOME_ORA ------------------------------------------------------
  # Failures are logged per analysis so other ORA jobs can continue.
  
  ora_summary <- list()
  
  for (location in locations) {
    
    for (contrast in comparisons$contrast) {
      
      comparison_dir <- file.path(run_dir, location, contrast)
      
      de <- readRDS(
        file.path(comparison_dir, "DGE", "all_tested_genes.rds")
      )
      
      universe <- map_ids(de$gene)
      
      write.csv(
        data.frame(ENTREZID = universe),
        file.path(comparison_dir, "ORA", "background_ENTREZID.csv"),
        row.names = FALSE
      )
      
      for (direction in c("UP", "DOWN")) {
        
        selected_symbols <- de$gene[de$direction == direction]
        
        selected_ids <- intersect(
          map_ids(selected_symbols),
          universe
        )
        
        direction_dir <- file.path(
          comparison_dir, "ORA", direction
        )
        
        write.csv(
          data.frame(
            gene = selected_symbols,
            ENTREZID = mapping$ENTREZID[
              match(selected_symbols, mapping$SYMBOL)
            ]
          ),
          file.path(direction_dir, "input_gene_mapping.csv"),
          row.names = FALSE
        )
        
        for (database in c("GO_BP", "Reactome")) {
          
          database_dir <- file.path(direction_dir, database)
          
          cat(
            "\nORA: ", location, " / ", contrast,
            " / ", direction, " / ", database, "\n",
            sep = ""
          )
          
          status <- "Completed"
          error_message <- ""
          enrichment <- NULL
          
          if (!length(universe)) {
            
            status <- "No_mapped_background"
            
          } else if (!length(selected_ids)) {
            
            status <- "No_mapped_selected_genes"
            
          } else {
            
            enrichment <- tryCatch(
              {
                if (database == "GO_BP") {
                  
                  clusterProfiler::enrichGO(
                    gene = selected_ids,
                    universe = universe,
                    OrgDb = OrgDb,
                    keyType = "ENTREZID",
                    ont = "BP",
                    pAdjustMethod = "BH",
                    pvalueCutoff = 1,
                    qvalueCutoff = 1,
                    minGSSize = MIN_GENE_SET_SIZE,
                    maxGSSize = MAX_GENE_SET_SIZE,
                    readable = TRUE
                  )
                  
                } else {
                  
                  ReactomePA::enrichPathway(
                    gene = selected_ids,
                    universe = universe,
                    organism = "mouse",
                    pAdjustMethod = "BH",
                    pvalueCutoff = 1,
                    qvalueCutoff = 1,
                    minGSSize = MIN_GENE_SET_SIZE,
                    maxGSSize = MAX_GENE_SET_SIZE,
                    readable = TRUE
                  )
                }
              },
              error = function(e) {
                status <<- "ERROR"
                error_message <<- conditionMessage(e)
                NULL
              }
            )
          }
          
          tab <- data.frame(
            ID = character(),
            Description = character(),
            p.adjust = numeric()
          )
          
          if (!is.null(enrichment)) {
            
            saveRDS(
              enrichment,
              file.path(database_dir, "enrichment_object.rds")
            )
            
            returned <- as.data.frame(enrichment)
            
            if (nrow(returned)) {
              tab <- returned
            } else if (status == "Completed") {
              status <- "No_terms_returned"
            }
            
          } else if (status == "Completed") {
            
            status <- "No_terms_returned"
          }
          
          sig <- tab[
            !is.na(tab$p.adjust) & tab$p.adjust < ORA_FDR,
            ,
            drop = FALSE
          ]
          
          write.csv(
            tab,
            file.path(database_dir, "all_returned_terms.csv"),
            row.names = FALSE
          )
          
          write.csv(
            sig,
            file.path(database_dir, "significant_terms.csv"),
            row.names = FALSE
          )
          
          writeLines(
            c(
              paste("Status:", status),
              paste("Error:", error_message),
              paste("Selected symbols:", length(selected_symbols)),
              paste("Mapped selected Entrez IDs:", length(selected_ids)),
              paste("Background Entrez IDs:", length(universe)),
              paste("Significant terms:", nrow(sig))
            ),
            file.path(database_dir, "status.txt")
          )
          
          plot_ora(
            tab,
            file.path(database_dir, "top_significant_terms.pdf"),
            paste(contrast, location, direction, database, sep = " | ")
          )
          
          key <- paste(
            location, contrast, direction, database,
            sep = "__"
          )
          
          ora_summary[[key]] <- data.frame(
            ARC_location = location,
            contrast = contrast,
            direction = direction,
            database = database,
            selected_symbols = length(selected_symbols),
            selected_Entrez = length(selected_ids),
            background_Entrez = length(universe),
            significant_terms = nrow(sig),
            status = status,
            error_message = error_message,
            stringsAsFactors = FALSE
          )
          
          write.csv(
            do.call(rbind, ora_summary),
            file.path(run_dir, "Summaries", "ORA_summary.csv"),
            row.names = FALSE
          )
        }
      }
      
      rm(de)
      gc(full = TRUE)
    }
  }
  
  
  # 12_DOCUMENTATION_AND_FINAL_REPORT ------------------------------------------
  
  saveRDS(
    signature,
    file.path(run_dir, "Summaries", "input_provenance.rds")
  )
  
  writeLines(
    c(
      "Exploratory pooled spatial-bin Wilcoxon DGE.",
      "Six pairwise treatment comparisons in each spatial location.",
      "Positive log2FC indicates higher expression in group1.",
      "Animal replication and spatial correlation are not modeled.",
      "Treatment/capture-area confounding remains.",
      "Separate location tests do not establish a regional interaction.",
      "Outside_ARC means remaining sampled tissue.",
      "DEG selection uses BH adjustment within each contrast.",
      "Seurat p_val_adj is retained separately.",
      "ORA universe is the mapped genes tested in that contrast.",
      "Ambiguous SYMBOL-to-Entrez mappings are excluded.",
      "ORA corrections are separate by contrast, direction, and database.",
      "No experiment-wide correction across all analyses is applied.",
      "UP/DOWN enrichment does not establish pathway activation/inhibition.",
      paste("MIN_PCT:", MIN_PCT),
      paste("DEG_FDR:", DEG_FDR),
      paste("DEG_LOG2FC:", DEG_LOG2FC),
      paste("ORA_FDR:", ORA_FDR),
      "Spatial assignments were rebuilt from approved polygons and bundles.",
      "The old ARC_bin_assignment folder was not used as an input."
    ),
    file.path(run_dir, "Summaries", "README_analysis_settings.txt")
  )
  
  capture.output(
    sessionInfo(),
    file = file.path(run_dir, "Summaries", "sessionInfo.txt")
  )
  
  cat("\nDGE SUMMARY\n")
  print(do.call(rbind, dge_summary), row.names = FALSE)
  
  ora_table <- do.call(rbind, ora_summary)
  n_errors <- sum(ora_table$status == "ERROR")
  
  cat(
    "\nAnalysis finished.",
    "\nORA jobs with errors: ", n_errors,
    "\nCheck Summaries/ORA_summary.csv for status details.",
    "\n\nNEW RESULTS FOLDER:\n", run_dir,
    "\n\nCACHE FOLDER:\n", cache_dir,
    "\n\nOriginal QS2, bundles, polygons, and old results were not deleted.\n",
    sep = ""
  )
  
})

# =============================================================================
# PVN ANNOTATION — ONE MULTICOLOR IMAGE PER MOUSE
#
# Markers displayed simultaneously:
#   Crh  = orange open circle
#   Sim1 = blue open triangle
#   Otp  = purple plus
#   Trh  = green cross
#
# Commands:
#   draw   : draw a polygon directly on the multicolor image
#   undo   : remove the last unsaved polygon
#   save   : approve this mouse and advance
#   absent : record that PVN cannot be confidently assigned
#   stop   : pause; previously approved mice remain saved
#
# Starts from an empty R environment.
# Reuses an existing compatible marker cache when available.
# Otherwise reads the source QS2 once to extract marker expression.
#
# Annotation only: no DGE or automatic anatomical classification.
# =============================================================================

local({
  
  # 01_CONFIGURATION ----------------------------------------------------------
  
  BASE <- paste0(
    "F:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output"
  )
  
  BUNDLE_DIR <- file.path(
    BASE, "Dataout", "ARC_annotation"
  )
  
  SOURCE <- file.path(
    BASE, "objects",
    "merged_filt_KNDy_reclassified.qs2"
  )
  
  # Separate output folder for this multicolor workflow.
  ROOT <- file.path(
    BASE, "Dataout", "PVN_multicolor_annotation"
  )
  
  QC_DIR <- file.path(ROOT, "QC")
  
  MANIFEST_FILE <- file.path(
    ROOT, "PVN_multicolor_manifest.rds"
  )
  
  CACHE_FILE <- file.path(
    ROOT, "PVN_four_marker_expression_cache.rds"
  )
  
  # Compatible caches from the preceding scripts can be reused.
  PREVIOUS_CACHES <- c(
    file.path(
      BASE, "Dataout", "PVN_marker_review",
      "PVN_four_marker_expression_cache.rds"
    ),
    file.path(
      BASE, "Dataout", "PVN_marker_review",
      "PVN_marker_expression_cache.rds"
    )
  )
  
  IMAGE_NAMES <- c(
    "sample_992_986",
    "sample_993_987",
    "sample_979_984",
    "sample_TL_982"
  )
  
  GENES <- c("Crh", "Sim1", "Otp", "Trh")
  
  MARKER_COLORS <- c(
    Crh  = "#E69F00",
    Sim1 = "#0072B2",
    Otp  = "#CC00CC",
    Trh  = "#009E73"
  )
  
  MARKER_SYMBOLS <- c(
    Crh  = 1,
    Sim1 = 2,
    Otp  = 3,
    Trh  = 4
  )
  
  REBUILD_CACHE <- FALSE
  
  # Display settings only; these do not modify cached expression.
  MIN_RAW_COUNT_DISPLAY <- 1
  DISPLAY_QUANTILE <- 0.99
  POINT_SIZE <- 0.65
  
  if (!interactive()) {
    stop("Run this script in an interactive R session.")
  }
  
  if (!dir.exists(BASE)) {
    stop("Project folder not found: ", BASE)
  }
  
  if (!dir.exists(BUNDLE_DIR)) {
    stop("Image-bundle folder not found: ", BUNDLE_DIR)
  }
  
  if (!file.exists(SOURCE)) {
    stop("Source QS2 not found: ", SOURCE)
  }
  
  dir.create(ROOT, recursive = TRUE, showWarnings = FALSE)
  dir.create(QC_DIR, recursive = TRUE, showWarnings = FALSE)
  
  if (!dir.exists(QC_DIR)) {
    stop("Could not create output folders.")
  }
  
  
  # 02_FIND_IMAGE_BUNDLES ------------------------------------------------------
  
  all_files <- list.files(
    BUNDLE_DIR,
    recursive = TRUE,
    full.names = TRUE
  )
  
  bundle_paths <- setNames(
    vapply(IMAGE_NAMES, function(image_name) {
      
      filename <- paste0(
        image_name, "_annotation_bundle.rds"
      )
      
      direct <- file.path(BUNDLE_DIR, filename)
      
      if (file.exists(direct)) {
        return(direct)
      }
      
      hits <- all_files[
        basename(all_files) == filename
      ]
      
      if (length(hits) != 1L) {
        stop(
          "Expected one bundle for ", image_name,
          "; found ", length(hits), "."
        )
      }
      
      hits
    }, character(1)),
    IMAGE_NAMES
  )
  
  
  # 03_READ_AND_VALIDATE_BUNDLES -----------------------------------------------
  
  read_bundle <- function(image_name) {
    
    b <- readRDS(bundle_paths[[image_name]])
    
    required_fields <- c(
      "image_name", "image", "image_width",
      "image_height", "lowres_scale", "points"
    )
    
    required_columns <- c(
      "barcode", "sample_id", "mouse_id", "treatment",
      "x_fullres", "y_fullres",
      "x_lowres", "y_lowres"
    )
    
    if (
      !is.list(b) ||
      !all(required_fields %in% names(b)) ||
      !identical(b$image_name, image_name) ||
      !is.data.frame(b$points) ||
      !nrow(b$points) ||
      !all(required_columns %in% names(b$points))
    ) {
      stop("Invalid image bundle: ", image_name)
    }
    
    identity_columns <- c(
      "barcode", "sample_id", "mouse_id", "treatment"
    )
    
    for (column in identity_columns) {
      b$points[[column]] <- as.character(
        b$points[[column]]
      )
    }
    
    if (
      anyNA(b$points[, identity_columns]) ||
      anyDuplicated(b$points$barcode) ||
      !all(b$points$sample_id == image_name)
    ) {
      stop("Invalid bundle identities: ", image_name)
    }
    
    coordinates <- b$points[, c(
      "x_fullres", "y_fullres",
      "x_lowres", "y_lowres"
    ), drop = FALSE]
    
    if (
      !all(vapply(coordinates, is.numeric, logical(1))) ||
      any(!is.finite(as.matrix(coordinates)))
    ) {
      stop("Invalid coordinates: ", image_name)
    }
    
    if (
      length(b$lowres_scale) != 1L ||
      !is.finite(b$lowres_scale) ||
      b$lowres_scale <= 0
    ) {
      stop("Invalid low-resolution scale: ", image_name)
    }
    
    dimensions <- c(b$image_width, b$image_height)
    
    if (
      length(dimensions) != 2L ||
      any(!is.finite(dimensions)) ||
      any(dimensions <= 0)
    ) {
      stop("Invalid image dimensions: ", image_name)
    }
    
    b
  }
  
  
  # 04_DERIVE_MOUSE_IDENTITIES_FROM_BUNDLES -------------------------------------
  
  animal_tables <- list()
  barcode_tables <- list()
  
  for (image_name in IMAGE_NAMES) {
    
    b <- read_bundle(image_name)
    
    animal_tables[[image_name]] <- unique(
      b$points[, c(
        "sample_id", "mouse_id", "treatment"
      )]
    )
    
    barcode_tables[[image_name]] <- b$points$barcode
    
    rm(b)
  }
  
  animals <- unique(do.call(rbind, animal_tables))
  rownames(animals) <- NULL
  
  animal_keys <- paste(
    animals$sample_id,
    animals$mouse_id,
    sep = "__"
  )
  
  if (anyDuplicated(animal_keys)) {
    stop("Conflicting treatment assignments for a mouse.")
  }
  
  barcodes <- unlist(
    barcode_tables,
    use.names = FALSE
  )
  
  if (anyDuplicated(barcodes)) {
    stop("Duplicate barcodes across image bundles.")
  }
  
  jobs <- animals
  jobs$region <- "PVN"
  
  jobs$key <- paste(
    jobs$sample_id,
    jobs$mouse_id,
    jobs$region,
    sep = "__"
  )
  
  cat("\nMICE TO REVIEW\n")
  print(jobs, row.names = FALSE)
  
  write.csv(
    animals,
    file.path(ROOT, "animal_design.csv"),
    row.names = FALSE
  )
  
  
  # 05_VALIDATE_OR_BUILD_SMALL_MARKER_CACHE ------------------------------------
  # Display normalization:
  # log1p(marker counts / total RNA counts per bin * 10,000)
  
  source_info <- file.info(SOURCE)
  
  source_signature <- list(
    source = normalizePath(
      SOURCE,
      winslash = "/",
      mustWork = TRUE
    ),
    size = unname(source_info$size),
    mtime = as.numeric(source_info$mtime),
    normalization = "log1p(counts/library_size*10000)"
  )
  
  cache_matches <- function(x) {
    
    if (
      !is.list(x) ||
      !is.list(x$signature) ||
      !is.matrix(x$raw) ||
      !is.matrix(x$expression)
    ) {
      return(FALSE)
    }
    
    signature_ok <- all(vapply(
      names(source_signature),
      function(field) {
        identical(
          x$signature[[field]],
          source_signature[[field]]
        )
      },
      logical(1)
    ))
    
    signature_ok &&
      identical(dimnames(x$raw), dimnames(x$expression)) &&
      all(GENES %in% rownames(x$raw)) &&
      all(barcodes %in% colnames(x$raw)) &&
      all(is.finite(x$raw)) &&
      all(x$raw >= 0) &&
      all(is.finite(x$expression)) &&
      all(x$expression >= 0)
  }
  
  cache <- NULL
  
  if (!REBUILD_CACHE) {
    
    for (candidate in unique(c(
      CACHE_FILE,
      PREVIOUS_CACHES
    ))) {
      
      if (!file.exists(candidate)) {
        next
      }
      
      temporary <- tryCatch(
        readRDS(candidate),
        error = function(e) NULL
      )
      
      if (cache_matches(temporary)) {
        
        cache <- list(
          signature = source_signature,
          raw = temporary$raw[
            GENES, barcodes, drop = FALSE
          ],
          expression = temporary$expression[
            GENES, barcodes, drop = FALSE
          ]
        )
        
        cat("\nUsing existing marker cache:\n", candidate, "\n")
        
        rm(temporary)
        break
      }
      
      rm(temporary)
    }
  }
  
  if (is.null(cache)) {
    
    packages <- c("qs2", "SeuratObject", "Matrix")
    
    missing_packages <- packages[
      !vapply(
        packages,
        requireNamespace,
        logical(1),
        quietly = TRUE
      )
    ]
    
    if (length(missing_packages)) {
      stop(
        "Install required packages first: ",
        paste(missing_packages, collapse = ", ")
      )
    }
    
    build_cache <- function() {
      
      cat(
        "\nLoading source QS2 once.",
        "\nPlease allow sufficient time and RAM.\n"
      )
      
      object <- qs2::qs_read(
        SOURCE,
        nthreads = 1
      )
      
      if (
        !inherits(object, "Seurat") ||
        !"RNA" %in% names(object@assays)
      ) {
        stop("Expected a Seurat object with an RNA assay.")
      }
      
      if (!"counts" %in% SeuratObject::Layers(object[["RNA"]])) {
        stop("A joined RNA layer named 'counts' is required.")
      }
      
      counts <- SeuratObject::LayerData(
        object[["RNA"]],
        layer = "counts"
      )
      
      if (!inherits(counts, "sparseMatrix")) {
        stop("Expected sparse RNA counts.")
      }
      
      if (!all(barcodes %in% colnames(counts))) {
        stop("Bundle barcodes are missing from RNA counts.")
      }
      
      missing_genes <- setdiff(
        GENES,
        rownames(counts)
      )
      
      if (length(missing_genes)) {
        stop(
          "Missing genes: ",
          paste(missing_genes, collapse = ", ")
        )
      }
      
      md <- object[[]]
      
      for (image_name in IMAGE_NAMES) {
        
        b <- read_bundle(image_name)
        
        index <- match(
          b$points$barcode,
          rownames(md)
        )
        
        if (anyNA(index)) {
          stop("Source metadata are missing bundle barcodes.")
        }
        
        for (column in c(
          "sample_id", "mouse_id", "treatment"
        )) {
          
          if (
            !column %in% names(md) ||
            !identical(
              as.character(md[[column]][index]),
              as.character(b$points[[column]])
            )
          ) {
            stop("Source/bundle identity mismatch: ", column)
          }
        }
        
        rm(b)
      }
      
      cat("\nCalculating library sizes and extracting markers...\n")
      
      libraries <- Matrix::colSums(counts)
      
      libraries <- libraries[
        match(barcodes, colnames(counts))
      ]
      
      raw <- as.matrix(
        counts[
          GENES,
          barcodes,
          drop = FALSE
        ]
      )
      
      if (
        any(!is.finite(libraries) | libraries < 0) ||
        any(!is.finite(raw) | raw < 0)
      ) {
        stop("Invalid counts or library sizes.")
      }
      
      expression <- log1p(
        sweep(
          raw,
          MARGIN = 2,
          STATS = ifelse(libraries > 0, libraries, 1),
          FUN = "/"
        ) * 10000
      )
      
      list(
        signature = source_signature,
        raw = raw,
        expression = expression
      )
    }
    
    cache <- build_cache()
    
    gc(full = TRUE)
  }
  
  saveRDS(cache, CACHE_FILE)
  
  
  # 06_DISPLAY_SCALES ----------------------------------------------------------
  # Each gene has a fixed scale across mice.
  # Different genes are scaled separately.
  
  display_caps <- setNames(
    vapply(GENES, function(gene) {
      
      values <- cache$expression[
        gene,
        cache$expression[gene, ] > 0
      ]
      
      if (!length(values)) {
        return(1)
      }
      
      as.numeric(stats::quantile(
        values,
        probs = DISPLAY_QUANTILE,
        names = FALSE
      ))
    }, numeric(1)),
    GENES
  )
  
  
  # 07_RESTORE_SAVED_PROGRESS --------------------------------------------------
  
  reviewed <- if (file.exists(MANIFEST_FILE)) {
    readRDS(MANIFEST_FILE)
  } else {
    list()
  }
  
  if (!is.list(reviewed)) {
    stop("Invalid saved manifest.")
  }
  
  for (i in seq_len(nrow(jobs))) {
    
    job <- jobs[i, , drop = FALSE]
    entry <- reviewed[[job$key]]
    
    if (is.null(entry)) {
      next
    }
    
    if (
      !is.list(entry) ||
      !all(c(
        "job", "status", "reason", "polygons"
      ) %in% names(entry))
    ) {
      stop("Invalid saved entry: ", job$key)
    }
    
    for (column in c(
      "sample_id", "mouse_id", "treatment", "region", "key"
    )) {
      
      if (!identical(
        as.character(entry$job[[column]]),
        as.character(job[[column]])
      )) {
        stop("Saved mouse identity mismatch: ", job$key)
      }
    }
    
    if (
      !entry$status %in% c("Approved", "Not_assigned") ||
      (
        entry$status == "Approved" &&
        !length(entry$polygons)
      )
    ) {
      stop("Invalid saved status: ", job$key)
    }
  }
  
  
  # 08_DRAW_ONE_LARGE_MULTICOLOR_IMAGE -----------------------------------------
  # Same plotting function for viewing, drawing, and QC export.
  
  draw_multicolor <- function(
    b,
    job,
    polygons = list()
  ) {
    
    p <- b$points
    
    own <- (
      p$mouse_id ==
        as.character(job$mouse_id)
    )
    
    index <- match(
      p$barcode,
      colnames(cache$expression)
    )
    
    if (anyNA(index)) {
      stop("Marker cache is missing bundle barcodes.")
    }
    
    # Full tissue image: no cropping or coordinate transformation.
    graphics::par(
      mfrow = c(1, 1),
      mar = c(3, 1, 4, 9),
      xpd = FALSE
    )
    
    graphics::plot.new()
    
    graphics::plot.window(
      xlim = c(0, b$image_width),
      ylim = c(b$image_height, 0),
      asp = 1,
      xaxs = "i",
      yaxs = "i"
    )
    
    graphics::rasterImage(
      b$image,
      0,
      b$image_height,
      b$image_width,
      0,
      interpolate = FALSE
    )
    
    marker_counts <- setNames(
      integer(length(GENES)),
      GENES
    )
    
    layers <- list()
    
    for (gene in GENES) {
      
      values <- as.numeric(
        cache$expression[
          gene,
          index,
          drop = TRUE
        ]
      )
      
      raw_values <- as.numeric(
        cache$raw[
          gene,
          index,
          drop = TRUE
        ]
      )
      
      keep <- (
        own &
          raw_values >= MIN_RAW_COUNT_DISPLAY &
          values > 0
      )
      
      marker_counts[gene] <- sum(keep)
      
      if (!any(keep)) {
        next
      }
      
      layers[[gene]] <- data.frame(
        x = p$x_lowres[keep],
        y = p$y_lowres[keep],
        gene = gene,
        strength = pmin(
          values[keep] / display_caps[[gene]],
          1
        ),
        stringsAsFactors = FALSE
      )
    }
    
    if (length(layers)) {
      
      points_to_draw <- do.call(
        rbind,
        layers
      )
      
      # Interleave genes by strength to reduce fixed drawing-order bias.
      points_to_draw <- points_to_draw[
        order(points_to_draw$strength),
        ,
        drop = FALSE
      ]
      
      graphics::points(
        points_to_draw$x,
        points_to_draw$y,
        pch = unname(
          MARKER_SYMBOLS[points_to_draw$gene]
        ),
        col = grDevices::adjustcolor(
          unname(
            MARKER_COLORS[points_to_draw$gene]
          ),
          alpha.f = 0.80
        ),
        cex = POINT_SIZE * (
          0.60 + 0.65 * points_to_draw$strength
        ),
        lwd = 1
      )
    }
    
    for (j in seq_along(polygons)) {
      
      polygon <- polygons[[j]]
      
      graphics::polygon(
        polygon$x_lowres,
        polygon$y_lowres,
        border = "#FF2020",
        col = NA,
        lwd = 2.5
      )
      
      graphics::text(
        mean(polygon$x_lowres),
        mean(polygon$y_lowres),
        labels = paste0("ROI ", j),
        col = "#FF2020",
        cex = 0.9,
        font = 2
      )
    }
    
    limits <- graphics::par("usr")
    
    graphics::legend(
      x = limits[2] + 0.02 * diff(limits[1:2]),
      y = limits[4],
      xjust = 0,
      yjust = 1,
      xpd = NA,
      legend = c(
        paste0(
          GENES,
          " (",
          marker_counts[GENES],
          " bins)"
        ),
        "ROI boundary"
      ),
      col = c(
        unname(MARKER_COLORS[GENES]),
        "#FF2020"
      ),
      pch = c(
        unname(MARKER_SYMBOLS[GENES]),
        NA
      ),
      lty = c(
        rep(NA, length(GENES)),
        1
      ),
      lwd = c(
        rep(1, length(GENES)),
        2.5
      ),
      pt.cex = 1.2,
      cex = 0.85,
      bg = "white",
      title = "Marker expression"
    )
    
    graphics::title(
      main = paste0(
        "PVN annotation | Mouse ", job$mouse_id,
        " | ", job$treatment,
        "\nCrh + Sim1 + Otp + Trh"
      ),
      sub = paste0(
        "Draw directly on this multicolor image",
        " | raw counts >= ", MIN_RAW_COUNT_DISPLAY,
        "\nMarker sizes are scaled separately within each gene."
      ),
      cex.main = 1.05,
      cex.sub = 0.75
    )
    
    invisible(NULL)
  }
  
  
  # 09_SAVE_MANIFEST_AND_READABLE_EXPORTS --------------------------------------
  
  save_progress <- function() {
    
    saveRDS(
      reviewed,
      MANIFEST_FILE
    )
    
    keys <- intersect(
      jobs$key,
      names(reviewed)
    )
    
    summary_rows <- lapply(keys, function(key) {
      
      entry <- reviewed[[key]]
      
      data.frame(
        entry$job,
        status = entry$status,
        reason = entry$reason,
        n_polygons = length(entry$polygons),
        stringsAsFactors = FALSE
      )
    })
    
    if (length(summary_rows)) {
      
      write.csv(
        do.call(rbind, summary_rows),
        file.path(ROOT, "PVN_review_summary.csv"),
        row.names = FALSE
      )
    }
    
    vertex_rows <- list()
    
    for (key in keys) {
      
      entry <- reviewed[[key]]
      
      for (j in seq_along(entry$polygons)) {
        
        vertex_rows[[paste(key, j)]] <- data.frame(
          sample_id = entry$job$sample_id,
          mouse_id = entry$job$mouse_id,
          treatment = entry$job$treatment,
          region = "PVN",
          polygon_number = j,
          entry$polygons[[j]],
          stringsAsFactors = FALSE
        )
      }
    }
    
    if (length(vertex_rows)) {
      
      write.csv(
        do.call(rbind, vertex_rows),
        file.path(
          ROOT,
          "PVN_approved_polygon_vertices.csv"
        ),
        row.names = FALSE
      )
    }
    
    invisible(NULL)
  }
  
  
  # 10_GRAPHICS_DEVICE ---------------------------------------------------------
  
  annotation_device <- NULL
  
  ensure_device <- function() {
    
    if (
      is.null(annotation_device) ||
      !annotation_device %in% grDevices::dev.list()
    ) {
      
      if (.Platform$OS.type == "windows") {
        
        grDevices::windows(
          width = 15,
          height = 11
        )
        
      } else {
        
        grDevices::dev.new(
          width = 15,
          height = 11
        )
      }
      
      annotation_device <<- grDevices::dev.cur()
      
    } else {
      
      grDevices::dev.set(annotation_device)
    }
  }
  
  
  # 11_INTERACTIVE_ANNOTATION --------------------------------------------------
  
  cat(
    "\nONE MULTICOLOR IMAGE PER MOUSE",
    "\nCommands: draw / undo / save / absent / stop",
    "\nMaximize the graphics window before drawing if needed.\n"
  )
  
  for (i in seq_len(nrow(jobs))) {
    
    job <- jobs[i, , drop = FALSE]
    
    if (!is.null(reviewed[[job$key]])) {
      next
    }
    
    b <- read_bundle(job$sample_id)
    polygons <- list()
    
    repeat {
      
      ensure_device()
      
      draw_multicolor(
        b,
        job,
        polygons
      )
      
      command <- tolower(trimws(readline(
        paste0(
          "\nMouse ", job$mouse_id,
          "\ndraw / undo / save / absent / stop: "
        )
      )))
      
      if (command == "stop") {
        
        cat(
          "\nPaused.",
          "\nPreviously approved mice remain saved.",
          "\nCurrent unsaved polygons are not saved.\n"
        )
        
        return(invisible(NULL))
      }
      
      if (command == "undo") {
        
        if (length(polygons)) {
          
          polygons <- polygons[-length(polygons)]
          
        } else {
          
          cat("\nNo unsaved polygons to remove.\n")
        }
        
        next
      }
      
      if (command == "absent") {
        
        if (length(polygons)) {
          
          cat(
            "\nRemove candidate polygons with undo first,",
            " or approve them with save.\n"
          )
          
          next
        }
        
        reason <- trimws(readline(
          "Reason PVN cannot be confidently assigned: "
        ))
        
        if (!nzchar(reason)) {
          next
        }
        
        reviewed[[job$key]] <- list(
          job = job,
          status = "Not_assigned",
          reason = reason,
          polygons = list(),
          markers = GENES
        )
        
        save_progress()
        
        break
      }
      
      if (command == "save") {
        
        if (!length(polygons)) {
          
          cat(
            "\nDraw at least one polygon,",
            " or choose absent.\n"
          )
          
          next
        }
        
        answer <- tolower(trimws(readline(
          "Approve these PVN boundaries? yes/no: "
        )))
        
        if (answer != "yes") {
          next
        }
        
        reviewed[[job$key]] <- list(
          job = job,
          status = "Approved",
          reason = "",
          polygons = polygons,
          markers = GENES,
          display_mode = "Multicolor overlay"
        )
        
        save_progress()
        
        grDevices::png(
          filename = file.path(
            QC_DIR,
            paste0(job$key, "__multicolor.png")
          ),
          width = 2400,
          height = 1800,
          res = 160
        )
        
        tryCatch(
          draw_multicolor(
            b,
            job,
            polygons
          ),
          finally = grDevices::dev.off()
        )
        
        cat(
          "\nApproved mouse ", job$mouse_id,
          "\nReviewed: ",
          sum(jobs$key %in% names(reviewed)),
          "/", nrow(jobs),
          "\n",
          sep = ""
        )
        
        break
      }
      
      if (command != "draw") {
        
        cat(
          "\nChoose draw, undo, save, absent, or stop.\n"
        )
        
        next
      }
      
      # The same multicolor image remains active for drawing.
      cat(
        "\nClick boundary vertices on the multicolor image.",
        "\nRight-click and choose Stop to finish.\n"
      )
      
      clicks <- graphics::locator(
        n = 200,
        type = "o",
        pch = 16,
        col = "#FF2020",
        lwd = 2
      )
      
      if (is.null(clicks)) {
        next
      }
      
      xy <- data.frame(
        x = clicks$x,
        y = clicks$y
      )
      
      if (
        nrow(unique(xy)) < 3L ||
        any(!is.finite(as.matrix(xy))) ||
        any(clicks$x < 0 | clicks$x > b$image_width) ||
        any(clicks$y < 0 | clicks$y > b$image_height)
      ) {
        
        cat(
          "\nInvalid polygon.",
          " Use at least three distinct vertices",
          " inside the image.\n"
        )
        
        next
      }
      
      candidate <- data.frame(
        vertex_order = seq_along(clicks$x),
        x_lowres = clicks$x,
        y_lowres = clicks$y,
        x_fullres = clicks$x / b$lowres_scale,
        y_fullres = clicks$y / b$lowres_scale
      )
      
      draw_multicolor(
        b,
        job,
        c(polygons, list(candidate))
      )
      
      answer <- tolower(trimws(readline(
        "Keep this polygon? yes/no: "
      )))
      
      if (answer == "yes") {
        polygons[[length(polygons) + 1L]] <- candidate
      }
    }
    
    rm(b)
    gc(full = TRUE)
  }
  
  
  # 12_FINISH -----------------------------------------------------------------
  
  cat(
    "\nPVN annotation complete.",
    "\nNo DGE was performed.",
    "\n\nOutput folder:\n",
    ROOT,
    "\n\nSaved review manifest:\n",
    MANIFEST_FILE,
    "\n",
    sep = ""
  )
  
})

#Check
local({
  
  root <- paste0(
    "F:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/Dataout/",
    "PVN_multicolor_annotation"
  )
  
  manifest_file <- file.path(
    root,
    "PVN_multicolor_manifest.rds"
  )
  
  stopifnot(file.exists(manifest_file))
  
  manifest <- readRDS(manifest_file)
  
  summary_table <- do.call(
    rbind,
    lapply(manifest, function(entry) {
      
      data.frame(
        sample_id = as.character(entry$job$sample_id),
        mouse_id = as.character(entry$job$mouse_id),
        treatment = as.character(entry$job$treatment),
        status = entry$status,
        n_ROIs = length(entry$polygons),
        stringsAsFactors = FALSE
      )
    })
  )
  
  rownames(summary_table) <- NULL
  
  print(summary_table, row.names = FALSE)
  
  cat(
    "\nMice:", nrow(summary_table),
    "\nTotal ROIs:", sum(summary_table$n_ROIs),
    "\nAll approved:", all(summary_table$status == "Approved"),
    "\nTwo ROIs per mouse:", all(summary_table$n_ROIs == 2L),
    "\n"
  )
  
})

# =============================================================================
# PVN ALL-CELL-TYPE DGE + ORA | QLab
# Run the entire script in R. No objects in .GlobalEnv are required.
# Inputs: approved PVN_multicolor_manifest.rds, ARC image bundles, source QS2.
# Outputs: timestamped results; original annotation files are never modified.
# Statistical model: exploratory pooled spatial-bin Wilcoxon, NOT mouse-level DE.
# =============================================================================
local({
  
  # 01 SETTINGS ---------------------------------------------------------------
  BASE <- "F:/ST_hypo_study/Bioinformatics Core/visium_analysis_output"
  ANNOTATION <- file.path(BASE, "Dataout", "PVN_multicolor_annotation")
  MANIFEST <- file.path(ANNOTATION, "PVN_multicolor_manifest.rds")
  BUNDLE_DIR <- file.path(BASE, "Dataout", "ARC_annotation")
  SOURCE <- file.path(BASE, "objects", "merged_filt_KNDy_reclassified.qs2")
  OUTPUT <- file.path(BASE, "Dataout", "PVN_AllCellTypes")
  CACHE_DIR <- file.path(OUTPUT, "Cache")
  CELLTYPE_COLUMN <- "cell_type_detailed"
  INSTALL_MISSING <- FALSE
  REBUILD_CACHE <- FALSE
  MIN_BINS_PER_GROUP <- 3L
  MIN_MICE_PER_GROUP <- 2L
  MIN_PCT <- 0.10
  DEG_FDR <- 0.05
  DEG_LOG2FC <- 0.25
  ORA_FDR <- 0.05
  MIN_ORA_GENES <- 5L
  MIN_GENESET_SIZE <- 10L
  MAX_GENESET_SIZE <- 500L
  RUN_KEGG <- TRUE  # Requires internet; failures are logged, not fatal.
  comparisons <- data.frame(
    comparison=c("E2_vs_ctrl", "DHTplusE2_vs_E2"),
    group1=c("E2", "DHT+E2"), group2=c("ctrl", "E2"),
    stringsAsFactors=FALSE
  )
  set.seed(123)
  options(timeout=max(600, getOption("timeout", 60)))
  cran <- c("Seurat", "SeuratObject", "Matrix", "qs2", "sp",
            "ggplot2", "ggrepel", "future")
  bioc <- c("AnnotationDbi", "org.Mm.eg.db", "clusterProfiler")
  installed <- function(p) requireNamespace(p, quietly=TRUE)
  miss_c <- cran[!vapply(cran, installed, logical(1))]
  miss_b <- bioc[!vapply(bioc, installed, logical(1))]
  if(length(c(miss_c, miss_b))) {
    if(!INSTALL_MISSING) stop("Missing packages: ", paste(c(miss_c,miss_b),collapse=", "),
                              ". Set INSTALL_MISSING <- TRUE to install, then rerun.")
    if(length(miss_c)) install.packages(miss_c, repos="https://cloud.r-project.org")
    if(length(miss_b)) {
      if(!installed("BiocManager")) install.packages("BiocManager",repos="https://cloud.r-project.org")
      BiocManager::install(miss_b, ask=FALSE, update=FALSE)
    }
  }
  for(p in c(cran,bioc)) if(!installed(p)) stop("Package unavailable: ",p)
  future::plan(future::sequential)
  OrgDb <- getExportedValue("org.Mm.eg.db", "org.Mm.eg.db")
  for(p in c(MANIFEST,SOURCE)) if(!file.exists(p)) stop("Missing input: ",p)
  if(!dir.exists(BUNDLE_DIR)) stop("Missing bundle directory: ",BUNDLE_DIR)
  dir.create(CACHE_DIR,recursive=TRUE,showWarnings=FALSE)
  run <- file.path(OUTPUT,paste0("Run_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  if(dir.exists(run)) stop("Run folder already exists: ",run)
  dir.create(run,recursive=TRUE)
  for(d in c("QC","Summaries","Gene_mapping")) dir.create(file.path(run,d))
  csv <- function(x,path) utils::write.csv(x,path,row.names=FALSE,na="")
  status_file <- function(path,status,detail="") writeLines(
    c(paste("Status:",status),paste("Detail:",detail)),path)
  file_identity <- function(paths) {
    info <- file.info(paths)
    data.frame(path=normalizePath(paths,winslash="/",mustWork=TRUE),
               size=unname(info$size),mtime=as.numeric(info$mtime),stringsAsFactors=FALSE)
  }
  
  # 02 VALIDATE MANIFEST AND BUILD SPATIAL ASSIGNMENTS --------------------------
  manifest <- readRDS(MANIFEST)
  if(!is.list(manifest) || !length(manifest)) stop("Empty/invalid manifest")
  jobs <- list()
  for(i in seq_along(manifest)) {
    e <- manifest[[i]]
    if(!is.list(e) || !all(c("job","status","polygons") %in% names(e))) stop("Invalid manifest entry")
    if(!is.data.frame(e$job) || nrow(e$job)!=1L ||
       !all(c("sample_id","mouse_id","treatment","region") %in% names(e$job))) stop("Invalid job")
    j <- e$job[,c("sample_id","mouse_id","treatment","region"),drop=FALSE]
    j[] <- lapply(j,as.character)
    if(anyNA(j) || j$region!="PVN") stop("Manifest contains invalid/non-PVN identity")
    if(!e$status %in% c("Approved","Not_assigned")) stop("Invalid status")
    if(e$status=="Approved" && !length(e$polygons)) stop("Approved entry has no polygons")
    j$entry_index <- i; j$status <- e$status
    jobs[[i]] <- j
  }
  jobs <- do.call(rbind,jobs); rownames(jobs) <- NULL
  if(anyDuplicated(paste(jobs$sample_id,jobs$mouse_id))) stop("Duplicate mouse/image entries")
  if(anyDuplicated(jobs$mouse_id)) stop("Mouse IDs repeat across images; review design before analysis")
  images <- unique(jobs$sample_id)
  all_paths <- list.files(BUNDLE_DIR,recursive=TRUE,full.names=TRUE)
  bundle_paths <- setNames(vapply(images,function(image) {
    name <- paste0(image,"_annotation_bundle.rds")
    direct <- file.path(BUNDLE_DIR,name)
    if(file.exists(direct)) return(direct)
    hit <- all_paths[basename(all_paths)==name]
    if(length(hit)!=1L) stop("Cannot uniquely locate bundle: ",name)
    hit
  },character(1)),images)
  tables <- list(); cover <- list(); vertices <- list(); kcover <- 0L
  for(image in images) {
    b <- readRDS(bundle_paths[[image]])
    cols <- c("barcode","sample_id","mouse_id","treatment",CELLTYPE_COLUMN,"x_fullres","y_fullres")
    if(!identical(b$image_name,image) || !is.data.frame(b$points) ||
       !all(cols %in% names(b$points))) stop("Invalid bundle: ",image)
    pts <- b$points[,cols,drop=FALSE]
    for(nm in c("barcode","sample_id","mouse_id","treatment",CELLTYPE_COLUMN)) pts[[nm]] <- as.character(pts[[nm]])
    if(anyNA(pts[,c("barcode","sample_id","mouse_id","treatment")]) ||
       anyDuplicated(pts$barcode) || !all(pts$sample_id==image) ||
       any(!is.finite(pts$x_fullres)) || any(!is.finite(pts$y_fullres))) stop("Invalid bundle points")
    image_jobs <- jobs[jobs$sample_id==image,,drop=FALSE]
    if(!setequal(unique(pts$mouse_id),image_jobs$mouse_id)) stop("Manifest/bundle mice mismatch: ",image)
    inside <- rep(FALSE,nrow(pts)); roi_ids <- rep("",nrow(pts)); boundary <- rep(FALSE,nrow(pts))
    for(z in seq_len(nrow(image_jobs))) {
      j <- image_jobs[z,,drop=FALSE]; e <- manifest[[j$entry_index]]
      idx <- which(pts$mouse_id==j$mouse_id)
      if(!identical(unique(pts$treatment[idx]),j$treatment)) stop("Treatment mismatch: ",j$mouse_id)
      for(r in seq_along(e$polygons)) {
        poly <- e$polygons[[r]]
        if(!all(c("vertex_order","x_fullres","y_fullres") %in% names(poly)) || nrow(poly)<3L) stop("Invalid polygon")
        poly <- poly[order(poly$vertex_order),,drop=FALSE]
        xy <- poly[,c("x_fullres","y_fullres"),drop=FALSE]
        if(any(!is.finite(as.matrix(xy))) || nrow(unique(xy))<3L) stop("Invalid polygon vertices")
        if(all(c("x_lowres","y_lowres") %in% names(poly))) {
          if(any(abs(poly$x_lowres-poly$x_fullres*b$lowres_scale)>1e-5) ||
             any(abs(poly$y_lowres-poly$y_fullres*b$lowres_scale)>1e-5)) stop("Polygon scale mismatch")
        }
        hit <- sp::point.in.polygon(pts$x_fullres[idx],pts$y_fullres[idx],poly$x_fullres,poly$y_fullres)
        selected <- idx[hit>0L]
        if(e$status!="Approved") stop("Unapproved entry contains polygons")
        inside[selected] <- TRUE
        roi_ids[selected] <- ifelse(nzchar(roi_ids[selected]),paste(roi_ids[selected],r,sep=";"),as.character(r))
        boundary[idx] <- boundary[idx] | hit %in% c(2L,3L)
        vertices[[paste(image,j$mouse_id,r,sep="__")]] <- data.frame(
          sample_id=image,mouse_id=j$mouse_id,treatment=j$treatment,region="PVN",polygon_number=r,poly)
      }
      kcover <- kcover+1L
      cover[[kcover]] <- data.frame(sample_id=image,mouse_id=j$mouse_id,treatment=j$treatment,
                                    status=e$status,n_polygons=length(e$polygons),total_sampled_bins=length(idx),
                                    PVN_bins=if(e$status=="Approved") sum(inside[idx]) else NA_integer_)
    }
    pts$region <- "PVN"; pts$ROI_ids <- roi_ids; pts$on_polygon_boundary <- boundary
    tables[[image]] <- pts[inside,,drop=FALSE]
    rm(b,pts); gc(full=TRUE)
  }
  annotations <- do.call(rbind,tables); rownames(annotations) <- NULL
  if(!nrow(annotations)) stop("No bins selected by the approved polygons")
  if(anyDuplicated(annotations$barcode)) stop("Duplicate PVN barcodes")
  annotations <- annotations[order(annotations$sample_id,annotations$mouse_id,annotations$barcode),,drop=FALSE]
  rownames(annotations) <- annotations$barcode
  csv(annotations,file.path(run,"QC","PVN_bin_assignments.csv"))
  csv(do.call(rbind,cover),file.path(run,"QC","PVN_coverage_by_mouse.csv"))
  if(length(vertices)) csv(do.call(rbind,vertices),file.path(run,"QC","approved_polygon_vertices.csv"))
  saveRDS(manifest,file.path(run,"QC","approved_manifest_snapshot.rds"))
  valid_type <- !is.na(annotations[[CELLTYPE_COLUMN]]) & nzchar(trimws(annotations[[CELLTYPE_COLUMN]]))
  csv(annotations[!valid_type,,drop=FALSE],file.path(run,"QC","bins_without_celltype.csv"))
  annotations <- annotations[valid_type,,drop=FALSE]
  if(!nrow(annotations)) stop("No annotated cell types in PVN")
  celltypes <- sort(unique(annotations[[CELLTYPE_COLUMN]]))
  clean_name <- function(x) {
    y <- gsub("[^A-Za-z0-9_-]+","_",x)
    y <- gsub("^_+|_+$","",y)
    ifelse(nzchar(y),substr(y,1,100),"Celltype")
  }
  type_map <- data.frame(celltype=celltypes,folder=make.unique(clean_name(celltypes),sep="_"))
  csv(type_map,file.path(run,"QC","celltype_folder_mapping.csv"))
  count_rows <- list(); n <- 0L
  for(i in seq_len(nrow(jobs))) for(ct in celltypes) {
    j <- jobs[i,]; n <- n+1L
    count_rows[[n]] <- data.frame(sample_id=j$sample_id,mouse_id=j$mouse_id,treatment=j$treatment,
                                  celltype=ct,annotation_status=j$status,
                                  bins=if(j$status=="Approved") sum(annotations$sample_id==j$sample_id &
                                                                      annotations$mouse_id==j$mouse_id & annotations[[CELLTYPE_COLUMN]]==ct) else NA_integer_)
  }
  csv(do.call(rbind,count_rows),file.path(run,"QC","counts_by_mouse_treatment_celltype.csv"))
  
  # 03 LOAD OR BUILD PVN-ONLY NORMALIZED EXPRESSION CACHE ------------------------
  signature <- list(manifest_md5=unname(tools::md5sum(MANIFEST)),
                    bundles=file_identity(unname(bundle_paths)),source=file_identity(SOURCE),
                    barcodes=annotations$barcode,celltype_column=CELLTYPE_COLUMN,
                    normalization="LogNormalize",scale_factor=10000)
  cache_file <- file.path(CACHE_DIR,"PVN_allcelltypes_RNA_LogNormalize.rds")
  cache_info <- file.path(CACHE_DIR,"PVN_allcelltypes_cache_signature.rds")
  use_cache <- !REBUILD_CACHE && file.exists(cache_file) && file.exists(cache_info) &&
    identical(readRDS(cache_info),signature)
  if(use_cache) {
    cat("\nReading matching PVN-only expression cache...\n")
    obj <- readRDS(cache_file)
  } else {
    cat("\nLoading source QS2 once to build a PVN-only cache...\n")
    source <- qs2::qs_read(SOURCE,nthreads=1)
    if(!inherits(source,"Seurat") || !"RNA" %in% names(source@assays)) stop("Invalid source object")
    md0 <- source[[]]; idx <- match(annotations$barcode,rownames(md0))
    if(anyNA(idx)) stop("PVN barcodes missing from source")
    for(nm in c("sample_id","mouse_id","treatment",CELLTYPE_COLUMN)) {
      if(!nm %in% names(md0) || !identical(as.character(md0[[nm]][idx]),as.character(annotations[[nm]])))
        stop("Source/bundle metadata mismatch: ",nm)
    }
    if(!"counts" %in% SeuratObject::Layers(source[["RNA"]])) stop("Joined RNA counts layer required")
    counts <- SeuratObject::LayerData(source[["RNA"]],layer="counts")[,annotations$barcode,drop=FALSE]
    if(!inherits(counts,"sparseMatrix") || any(!is.finite(counts@x)) || any(counts@x<0) ||
       any(abs(counts@x-round(counts@x))>1e-8)) stop("Invalid sparse RNA counts")
    rm(source,md0,idx); gc(full=TRUE)
    obj <- SeuratObject::CreateSeuratObject(counts=counts,meta.data=annotations,
                                            assay="RNA",min.cells=0,min.features=0,project="PVN_AllCellTypes")
    rm(counts); gc(full=TRUE)
    if(any(obj$nCount_RNA<=0)) stop("Zero-count PVN bins detected")
    obj <- Seurat::NormalizeData(obj,assay="RNA",normalization.method="LogNormalize",scale.factor=10000,verbose=FALSE)
    saveRDS(obj,cache_file); saveRDS(signature,cache_info)
  }
  if(!inherits(obj,"Seurat") || !identical(colnames(obj),annotations$barcode) ||
     !all(c("counts","data") %in% SeuratObject::Layers(obj[["RNA"]]))) stop("Invalid PVN cache")
  md <- obj[[]]
  for(nm in c("sample_id","mouse_id","treatment",CELLTYPE_COLUMN))
    if(!identical(as.character(md[[nm]]),as.character(annotations[[nm]]))) stop("Cache metadata mismatch: ",nm)
  if(!all(unique(c(comparisons$group1,comparisons$group2)) %in% md$treatment))
    stop("Required treatment labels absent; inspect metadata")
  
  # 04 DGE FOR ALL CELL TYPES FIRST -------------------------------------------
  dge_summary <- list()
  for(i in seq_len(nrow(type_map))) for(k in seq_len(nrow(comparisons))) {
    ct <- type_map$celltype[i]; folder <- type_map$folder[i]; cmp <- comparisons[k,]
    out <- file.path(run,folder,"DGE",cmp$comparison)
    ora_out <- file.path(run,folder,"ORA",cmp$comparison)
    dir.create(out,recursive=TRUE); dir.create(ora_out,recursive=TRUE)
    c1 <- rownames(md)[md[[CELLTYPE_COLUMN]]==ct & md$treatment==cmp$group1]
    c2 <- rownames(md)[md[[CELLTYPE_COLUMN]]==ct & md$treatment==cmp$group2]
    n1 <- length(c1); n2 <- length(c2)
    m1 <- length(unique(md[c1,"mouse_id"])); m2 <- length(unique(md[c2,"mouse_id"]))
    rec <- data.frame(celltype=ct,folder=folder,comparison=cmp$comparison,group1=cmp$group1,group2=cmp$group2,
                      bins_group1=n1,bins_group2=n2,mice_group1=m1,mice_group2=m2,
                      status="Pending",tested_genes=NA_integer_,UP=NA_integer_,DOWN=NA_integer_,error_message="")
    cat("\n",ct," | ",cmp$comparison," | bins ",n1," vs ",n2,"\n",sep="")
    if(min(n1,n2)<MIN_BINS_PER_GROUP) {
      rec$status <- "Skipped_insufficient_bins"
    } else if(min(m1,m2)<MIN_MICE_PER_GROUP) {
      rec$status <- "Skipped_insufficient_mice"
    } else {
      err <- ""
      de <- tryCatch(Seurat::FindMarkers(object=obj[["RNA"]],cells.1=c1,cells.2=c2,
                                         slot="data",fc.slot="data",norm.method="LogNormalize",test.use="wilcox",
                                         logfc.threshold=0,min.pct=MIN_PCT,only.pos=FALSE,return.thresh=Inf,
                                         densify=FALSE,base=2,fc.name="avg_log2FC",verbose=FALSE),
                     error=function(e) {err <<- conditionMessage(e); NULL})
      if(is.null(de)) {rec$status <- "DGE_error"; rec$error_message <- err
      } else if(!nrow(de)) {rec$status <- "No_tested_genes"; rec$tested_genes <- 0L
      } else {
        de$gene <- rownames(de)
        de$FDR_BH <- p.adjust(de$p_val,method="BH")
        de$celltype <- ct; de$comparison <- cmp$comparison
        de$group1 <- cmp$group1; de$group2 <- cmp$group2
        de$direction <- "NS"
        valid <- is.finite(de$avg_log2FC) & !is.na(de$FDR_BH)
        de$direction[which(valid & de$FDR_BH<DEG_FDR & de$avg_log2FC>=DEG_LOG2FC & de$avg_log2FC>0)] <- "UP"
        de$direction[which(valid & de$FDR_BH<DEG_FDR & de$avg_log2FC<= -DEG_LOG2FC & de$avg_log2FC<0)] <- "DOWN"
        de <- de[order(de$FDR_BH,-abs(de$avg_log2FC),na.last=TRUE),,drop=FALSE]
        csv(de,file.path(out,"all_tested_genes.csv")); saveRDS(de,file.path(out,"all_tested_genes.rds"))
        csv(de[de$direction!="NS",,drop=FALSE],file.path(out,"significant_DEGs.csv"))
        for(d in c("UP","DOWN")) csv(de[de$direction==d,,drop=FALSE],file.path(out,paste0(d,"_DEGs.csv")))
        rec$status <- "Completed"; rec$tested_genes <- nrow(de)
        rec$UP <- sum(de$direction=="UP"); rec$DOWN <- sum(de$direction=="DOWN")
        plot_error <- tryCatch({
          de$neglog10 <- -log10(pmax(de$FDR_BH,.Machine$double.xmin))
          labs <- do.call(rbind,lapply(c("UP","DOWN"),function(d) head(de[de$direction==d,,drop=FALSE],10)))
          p <- ggplot2::ggplot(de,ggplot2::aes(avg_log2FC,neglog10,color=direction))+
            ggplot2::geom_point(size=1.1,alpha=.65,na.rm=TRUE)+
            ggplot2::scale_color_manual(values=c(UP="#C64545",DOWN="#4682B4",NS="grey75"))+
            ggplot2::geom_vline(xintercept=c(-DEG_LOG2FC,DEG_LOG2FC),linetype="dashed",color="grey40")+
            ggplot2::geom_hline(yintercept=-log10(DEG_FDR),linetype="dashed",color="grey40")+
            ggrepel::geom_text_repel(data=labs,ggplot2::aes(label=gene),size=3,max.overlaps=Inf,seed=123,na.rm=TRUE)+
            ggplot2::labs(title=paste("PVN",ct,sep=" | "),
                          subtitle=paste0(cmp$group1," vs ",cmp$group2," | bins ",n1," vs ",n2,
                                          " | mice ",m1," vs ",m2,"\nExploratory pooled-bin Wilcoxon"),
                          x="log2 fold change (group1 / group2)",y="-log10(BH-adjusted P value)",color="Regulation")+
            ggplot2::theme_classic(base_size=14)
          ggplot2::ggsave(file.path(out,"volcano.pdf"),p,width=10,height=7)
          ggplot2::ggsave(file.path(out,"volcano.png"),p,width=10,height=7,dpi=300)
          ""
        },error=function(e) conditionMessage(e))
        if(nzchar(plot_error)) status_file(file.path(out,"plot_status.txt"),"Plot_error",plot_error)
      }
    }
    status_file(file.path(out,"status.txt"),rec$status,rec$error_message)
    if(rec$status!="Completed") status_file(file.path(ora_out,"status.txt"),"Not_run",rec$status)
    dge_summary[[paste(folder,cmp$comparison,sep="__")]] <- rec
    csv(do.call(rbind,dge_summary),file.path(run,"Summaries","DGE_summary_all_celltypes.csv"))
  }
  dge_table <- do.call(rbind,dge_summary)
  csv(dge_table[,c("celltype","comparison","bins_group1","bins_group2","mice_group1","mice_group2","status")],
      file.path(run,"QC","celltype_analysis_eligibility.csv"))
  genes <- rownames(obj[["RNA"]])
  rm(obj,md); gc(full=TRUE)
  
  # 05 MOUSE SYMBOL -> ENTREZ MAPPING -----------------------------------------
  symbols <- intersect(genes,AnnotationDbi::keys(OrgDb,keytype="SYMBOL"))
  if(!length(symbols)) stop("No mouse gene symbols matched; DGE is saved, but ORA requires gene-ID review")
  mapping <- AnnotationDbi::select(OrgDb,keys=symbols,keytype="SYMBOL",columns="ENTREZID")
  mapping <- unique(mapping[!is.na(mapping$SYMBOL) & !is.na(mapping$ENTREZID),c("SYMBOL","ENTREZID")])
  ambiguous <- names(which(table(mapping$SYMBOL)>1L))
  mapping <- mapping[!mapping$SYMBOL %in% ambiguous,,drop=FALSE]
  csv(mapping,file.path(run,"Gene_mapping","SYMBOL_to_ENTREZID_used.csv"))
  csv(data.frame(gene=genes,status=ifelse(genes %in% ambiguous,"Ambiguous_excluded",
                                          ifelse(genes %in% mapping$SYMBOL,"Mapped","Unmapped"))),file.path(run,"Gene_mapping","mapping_audit.csv"))
  ids <- function(x) unique(as.character(mapping$ENTREZID[mapping$SYMBOL %in% x]))
  
  # 06 ORA: UP AND DOWN SEPARATELY; PLOT SIGNIFICANT TERMS ONLY -----------------
  databases <- c("GO_BP","GO_CC","GO_MF",if(RUN_KEGG) "KEGG")
  ora_summary <- list()
  completed <- dge_table[dge_table$status=="Completed",,drop=FALSE]
  for(i in seq_len(nrow(completed))) {
    row <- completed[i,]; ct <- row$celltype; cmp <- row$comparison
    de <- readRDS(file.path(run,row$folder,"DGE",cmp,"all_tested_genes.rds"))
    base <- file.path(run,row$folder,"ORA",cmp)
    # Use only genes with valid test P values in this cell type/contrast.
    tested <- de$gene[is.finite(de$p_val) & de$p_val>=0 & de$p_val<=1]
    universe <- ids(tested)
    csv(data.frame(gene=tested),file.path(base,"background_tested_symbols.csv"))
    csv(data.frame(ENTREZID=universe),file.path(base,"background_ENTREZID.csv"))
    for(direction in c("UP","DOWN")) {
      selected_symbols <- intersect(de$gene[de$direction==direction],tested)
      selected_ids <- intersect(ids(selected_symbols),universe)
      direction_dir <- file.path(base,direction); dir.create(direction_dir,recursive=TRUE)
      csv(data.frame(gene=selected_symbols,ENTREZID=mapping$ENTREZID[match(selected_symbols,mapping$SYMBOL)]),
          file.path(direction_dir,"input_gene_mapping.csv"))
      for(database in databases) {
        out <- file.path(direction_dir,database); dir.create(out)
        cat("\nORA | ",ct," | ",cmp," | ",direction," | ",database,"\n",sep="")
        status <- "Completed"; err <- ""; enrichment <- NULL
        tab <- data.frame(ID=character(),Description=character(),pvalue=numeric(),p.adjust=numeric())
        if(!length(universe)) {
          status <- "No_mapped_background"
        } else if(length(selected_ids)<MIN_ORA_GENES) {
          status <- "Too_few_mapped_selected_genes"
        } else {
          enrichment <- tryCatch({
            if(database=="KEGG") {
              clusterProfiler::enrichKEGG(gene=selected_ids,universe=universe,
                                          organism="mmu",keyType="ncbi-geneid",pAdjustMethod="BH",pvalueCutoff=1,qvalueCutoff=1,
                                          minGSSize=MIN_GENESET_SIZE,maxGSSize=MAX_GENESET_SIZE)
            } else {
              clusterProfiler::enrichGO(gene=selected_ids,universe=universe,OrgDb=OrgDb,
                                        keyType="ENTREZID",ont=sub("GO_","",database),readable=TRUE,
                                        pAdjustMethod="BH",pvalueCutoff=1,qvalueCutoff=1,
                                        minGSSize=MIN_GENESET_SIZE,maxGSSize=MAX_GENESET_SIZE)
            }
          },error=function(e) {status <<- "ERROR"; err <<- conditionMessage(e); NULL})
          if(!is.null(enrichment)) {
            saveRDS(enrichment,file.path(out,"enrichment_object.rds"))
            returned <- as.data.frame(enrichment)
            if(nrow(returned)) tab <- returned
          }
          if(status=="Completed" && !nrow(tab)) status <- "No_terms_returned"
        }
        sig <- tab[!is.na(tab$p.adjust) & tab$p.adjust<ORA_FDR,,drop=FALSE]
        csv(tab,file.path(out,"all_returned_terms.csv"))
        csv(sig,file.path(out,"significant_terms.csv"))
        if(status=="Completed" && !nrow(sig)) status <- "No_significant_terms"
        plot_error <- ""
        if(nrow(sig)) {
          plot_error <- tryCatch({
            top <- head(sig[order(sig$p.adjust),,drop=FALSE],15)
            top$label <- make.unique(as.character(top$Description))
            top$label <- factor(top$label,levels=rev(top$label))
            top$score <- -log10(pmax(top$p.adjust,.Machine$double.xmin))
            p <- ggplot2::ggplot(top,ggplot2::aes(label,score))+
              ggplot2::geom_col(fill=if(direction=="UP") "#C64545" else "#4682B4")+
              ggplot2::coord_flip()+ggplot2::theme_classic(base_size=11)+
              ggplot2::scale_x_discrete(labels=function(x) vapply(x,function(y) paste(strwrap(y,65),collapse="\n"),character(1)))+
              ggplot2::labs(title=paste("PVN",ct,sep=" | "),subtitle=paste(cmp,direction,database,sep=" | "),
                            x=NULL,y="-log10(BH-adjusted ORA P value)")
            ggplot2::ggsave(file.path(out,"top_significant_terms.pdf"),p,width=12,height=9)
            ggplot2::ggsave(file.path(out,"top_significant_terms.png"),p,width=12,height=9,dpi=300)
            ""
          },error=function(e) conditionMessage(e))
        }
        writeLines(c(paste("Status:",status),paste("Error:",err),paste("Plot error:",plot_error),
                     paste("Selected symbols:",length(selected_symbols)),paste("Mapped selected IDs:",length(selected_ids)),
                     paste("Mapped tested background IDs:",length(universe)),paste("Significant terms:",nrow(sig)),
                     "The database further restricts this background to annotated genes."),file.path(out,"status.txt"))
        key <- paste(row$folder,cmp,direction,database,sep="__")
        ora_summary[[key]] <- data.frame(celltype=ct,comparison=cmp,direction=direction,database=database,
                                         selected_symbols=length(selected_symbols),mapped_selected=length(selected_ids),mapped_background=length(universe),
                                         significant_terms=nrow(sig),status=status,error_message=err,plot_error=plot_error)
        csv(do.call(rbind,ora_summary),file.path(run,"Summaries","ORA_summary_all_celltypes.csv"))
      }
    }
    status_file(file.path(base,"status.txt"),"ORA_jobs_finished","Inspect database-specific status files for errors/skips.")
  }
  if(!length(ora_summary)) csv(data.frame(status="No_completed_DGE_contrasts"),
                               file.path(run,"Summaries","ORA_summary_all_celltypes.csv"))
  
  # 07 FINAL DOCUMENTATION ----------------------------------------------------
  saveRDS(signature,file.path(run,"Summaries","input_provenance.rds"))
  csv(comparisons,file.path(run,"Summaries","comparisons.csv"))
  writeLines(c(
    "PVN bins assigned using unions of approved polygons within each mouse.",
    "Bins shared by two polygons are counted only once. Boundary bin centers are included.",
    "All nonmissing cell_type_detailed labels in selected PVN bins are considered.",
    "These labels are inherited annotations, not independently validated regional identities.",
    "Exploratory pooled spatial-bin Wilcoxon DGE; positive FC is higher in group1.",
    "No downsampling. LogNormalize scale.factor=10000. logfc.threshold=0 during testing.",
    "Animal replication, capture-area effects, and spatial dependence are NOT modeled.",
    "Two contributing mice are an eligibility rule, NOT an animal-level statistical model.",
    "Treatment/capture-area confounding in this study is not resolved by these tests.",
    "DGE BH adjustment is separate within each cell type/comparison; Seurat p_val_adj is retained separately.",
    "ORA uses UP/DOWN sets separately and the mapped tested genes as the supplied background.",
    "Each ORA database further restricts the background to its annotated genes.",
    "Ambiguous one-symbol-to-multiple-Entrez mappings are excluded; Entrez IDs are deduplicated.",
    "ORA BH corrections are separate by cell type, comparison, direction and database.",
    "No global correction across cell types/contrasts/databases is applied.",
    "No significant ORA terms means no pathway plot; it is not an error.",
    "UP/DOWN enrichment does not demonstrate pathway activation or inhibition.",
    "This run includes GO BP/CC/MF and optional KEGG; it does not include Reactome.",
    "KEGG requires network access; errors are logged and other jobs continue.",
    "DHT-only mice are included in regional QC/counts but not the two selected contrasts.",
    paste("MIN_BINS_PER_GROUP:",MIN_BINS_PER_GROUP),paste("MIN_MICE_PER_GROUP:",MIN_MICE_PER_GROUP),
    paste("MIN_PCT:",MIN_PCT),paste("DEG_FDR:",DEG_FDR),paste("DEG_LOG2FC:",DEG_LOG2FC),
    paste("ORA_FDR:",ORA_FDR),paste("MIN_ORA_GENES:",MIN_ORA_GENES),
    paste("GENESET_SIZE:",MIN_GENESET_SIZE,"to",MAX_GENESET_SIZE)),
    file.path(run,"Summaries","analysis_settings.txt"))
  capture.output(sessionInfo(),file=file.path(run,"Summaries","sessionInfo.txt"))
  cat("\nDGE SUMMARY\n"); print(dge_table,row.names=FALSE)
  cat("\nFinished. Inspect summary/status files for errors and skips.\nResults:\n",run,
      "\nPVN-only expression cache:\n",cache_file,"\n",sep="")
})


# =============================================================================
# LHA ANNOTATION — ONE MULTICOLOR IMAGE PER MOUSE
#
# Markers displayed simultaneously:
#   Hcrt   = orange open circle
#   Pmch   = blue open triangle
#   Nts    = purple plus
#   Gal    = green cross
#   Cartpt = pink open diamond
#
# Commands:
#   draw   : draw a polygon directly on the multicolor image
#   undo   : remove the last unsaved polygon
#   save   : approve this mouse and advance
#   absent : record that LHA cannot be confidently assigned
#   stop   : pause; previously approved mice remain saved
#
# Multiple polygons per mouse are supported.
# Rerunning resumes from the saved review manifest.
#
# Uses existing ARC image/metadata bundles without modifying them.
# Creates a separate LHA marker cache and annotation output folder.
# Annotation only: no DGE or automatic anatomical classification.
# =============================================================================

local({
  
  # 01_CONFIGURATION ----------------------------------------------------------
  
  BASE <- paste0(
    "F:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output"
  )
  
  BUNDLE_DIR <- file.path(
    BASE, "Dataout", "ARC_annotation"
  )
  
  SOURCE <- file.path(
    BASE, "objects",
    "merged_filt_KNDy_reclassified.qs2"
  )
  
  ROOT <- file.path(
    BASE, "Dataout", "LHA_multicolor_annotation"
  )
  
  QC_DIR <- file.path(ROOT, "QC")
  
  MANIFEST_FILE <- file.path(
    ROOT, "LHA_multicolor_manifest.rds"
  )
  
  CACHE_FILE <- file.path(
    ROOT, "LHA_five_marker_expression_cache.rds"
  )
  
  IMAGE_NAMES <- c(
    "sample_992_986",
    "sample_993_987",
    "sample_979_984",
    "sample_TL_982"
  )
  
  REGION <- "LHA"
  
  GENES <- c("Hcrt", "Pmch", "Nts", "Gal", "Cartpt")
  
  MARKER_COLORS <- c(
    Hcrt   = "#E69F00",
    Pmch   = "#0072B2",
    Nts    = "#CC00CC",
    Gal    = "#009E73",
    Cartpt = "#CC79A7"
  )
  
  MARKER_SYMBOLS <- c(
    Hcrt   = 1,
    Pmch   = 2,
    Nts    = 3,
    Gal    = 4,
    Cartpt = 5
  )
  
  REBUILD_CACHE <- FALSE
  
  MIN_RAW_COUNT_DISPLAY <- 1
  DISPLAY_QUANTILE <- 0.99
  POINT_SIZE <- 0.65
  
  if (!interactive()) {
    stop("Run this script in an interactive R session.")
  }
  
  if (!dir.exists(BASE)) {
    stop("Project folder not found: ", BASE)
  }
  
  if (!dir.exists(BUNDLE_DIR)) {
    stop("Image-bundle folder not found: ", BUNDLE_DIR)
  }
  
  if (!file.exists(SOURCE)) {
    stop("Source QS2 not found: ", SOURCE)
  }
  
  dir.create(ROOT, recursive = TRUE, showWarnings = FALSE)
  dir.create(QC_DIR, recursive = TRUE, showWarnings = FALSE)
  
  if (!dir.exists(QC_DIR)) {
    stop("Could not create output folders.")
  }
  
  
  # 02_FIND_IMAGE_BUNDLES ------------------------------------------------------
  
  all_files <- list.files(
    BUNDLE_DIR,
    recursive = TRUE,
    full.names = TRUE
  )
  
  bundle_paths <- setNames(
    vapply(IMAGE_NAMES, function(image_name) {
      
      filename <- paste0(
        image_name, "_annotation_bundle.rds"
      )
      
      direct <- file.path(BUNDLE_DIR, filename)
      
      if (file.exists(direct)) {
        return(direct)
      }
      
      hits <- all_files[basename(all_files) == filename]
      
      if (length(hits) != 1L) {
        stop(
          "Expected one bundle for ", image_name,
          "; found ", length(hits), "."
        )
      }
      
      hits
    }, character(1)),
    IMAGE_NAMES
  )
  
  
  # 03_READ_AND_VALIDATE_BUNDLES -----------------------------------------------
  
  read_bundle <- function(image_name) {
    
    b <- readRDS(bundle_paths[[image_name]])
    
    required_fields <- c(
      "image_name", "image", "image_width",
      "image_height", "lowres_scale", "points"
    )
    
    required_columns <- c(
      "barcode", "sample_id", "mouse_id", "treatment",
      "x_fullres", "y_fullres", "x_lowres", "y_lowres"
    )
    
    if (
      !is.list(b) ||
      !all(required_fields %in% names(b)) ||
      !identical(b$image_name, image_name) ||
      !is.data.frame(b$points) ||
      !nrow(b$points) ||
      !all(required_columns %in% names(b$points))
    ) {
      stop("Invalid image bundle: ", image_name)
    }
    
    identity_columns <- c(
      "barcode", "sample_id", "mouse_id", "treatment"
    )
    
    for (column in identity_columns) {
      b$points[[column]] <- as.character(b$points[[column]])
    }
    
    if (
      anyNA(b$points[, identity_columns]) ||
      anyDuplicated(b$points$barcode) ||
      !all(b$points$sample_id == image_name)
    ) {
      stop("Invalid bundle identities: ", image_name)
    }
    
    coordinates <- b$points[, c(
      "x_fullres", "y_fullres", "x_lowres", "y_lowres"
    ), drop = FALSE]
    
    if (
      !all(vapply(coordinates, is.numeric, logical(1))) ||
      any(!is.finite(as.matrix(coordinates)))
    ) {
      stop("Invalid coordinates: ", image_name)
    }
    
    if (
      length(b$lowres_scale) != 1L ||
      !is.finite(b$lowres_scale) ||
      b$lowres_scale <= 0
    ) {
      stop("Invalid low-resolution scale: ", image_name)
    }
    
    dimensions <- c(b$image_width, b$image_height)
    
    if (
      length(dimensions) != 2L ||
      any(!is.finite(dimensions)) ||
      any(dimensions <= 0)
    ) {
      stop("Invalid image dimensions: ", image_name)
    }
    
    b
  }
  
  
  # 04_DERIVE_MOUSE_IDENTITIES_FROM_BUNDLES -------------------------------------
  
  animal_tables <- list()
  barcode_tables <- list()
  
  for (image_name in IMAGE_NAMES) {
    
    b <- read_bundle(image_name)
    
    animal_tables[[image_name]] <- unique(
      b$points[, c("sample_id", "mouse_id", "treatment")]
    )
    
    barcode_tables[[image_name]] <- b$points$barcode
    
    rm(b)
  }
  
  animals <- unique(do.call(rbind, animal_tables))
  rownames(animals) <- NULL
  
  animal_keys <- paste(
    animals$sample_id, animals$mouse_id, sep = "__"
  )
  
  if (anyDuplicated(animal_keys)) {
    stop("Conflicting treatment assignments for a mouse.")
  }
  
  barcodes <- unlist(barcode_tables, use.names = FALSE)
  
  if (anyDuplicated(barcodes)) {
    stop("Duplicate barcodes across image bundles.")
  }
  
  jobs <- animals
  jobs$region <- REGION
  
  jobs$key <- paste(
    jobs$sample_id, jobs$mouse_id, jobs$region,
    sep = "__"
  )
  
  cat("\nMICE TO REVIEW\n")
  print(jobs, row.names = FALSE)
  
  write.csv(
    animals,
    file.path(ROOT, "animal_design.csv"),
    row.names = FALSE
  )
  
  
  # 05_VALIDATE_OR_BUILD_SMALL_MARKER_CACHE ------------------------------------
  # Display normalization: log1p(counts / library_size * 10,000)
  
  source_info <- file.info(SOURCE)
  
  source_signature <- list(
    source = normalizePath(
      SOURCE,
      winslash = "/",
      mustWork = TRUE
    ),
    size = unname(source_info$size),
    mtime = as.numeric(source_info$mtime),
    normalization = "log1p(counts/library_size*10000)"
  )
  
  cache_matches <- function(x) {
    
    if (
      !is.list(x) ||
      !is.list(x$signature) ||
      !is.matrix(x$raw) ||
      !is.matrix(x$expression)
    ) {
      return(FALSE)
    }
    
    signature_ok <- all(vapply(
      names(source_signature),
      function(field) {
        identical(
          x$signature[[field]],
          source_signature[[field]]
        )
      },
      logical(1)
    ))
    
    signature_ok &&
      identical(dimnames(x$raw), dimnames(x$expression)) &&
      all(GENES %in% rownames(x$raw)) &&
      all(barcodes %in% colnames(x$raw)) &&
      all(is.finite(x$raw)) &&
      all(x$raw >= 0) &&
      all(is.finite(x$expression)) &&
      all(x$expression >= 0)
  }
  
  cache <- NULL
  
  if (!REBUILD_CACHE && file.exists(CACHE_FILE)) {
    
    temporary <- tryCatch(
      readRDS(CACHE_FILE),
      error = function(e) NULL
    )
    
    if (cache_matches(temporary)) {
      
      cache <- list(
        signature = source_signature,
        raw = temporary$raw[GENES, barcodes, drop = FALSE],
        expression = temporary$expression[
          GENES, barcodes, drop = FALSE
        ]
      )
      
      cat("\nUsing existing LHA marker cache:\n", CACHE_FILE, "\n")
    }
    
    rm(temporary)
  }
  
  if (is.null(cache)) {
    
    packages <- c("qs2", "SeuratObject", "Matrix")
    
    missing_packages <- packages[
      !vapply(
        packages,
        requireNamespace,
        logical(1),
        quietly = TRUE
      )
    ]
    
    if (length(missing_packages)) {
      stop(
        "Install required packages first: ",
        paste(missing_packages, collapse = ", ")
      )
    }
    
    build_cache <- function() {
      
      cat(
        "\nLoading source QS2 once.",
        "\nPlease allow sufficient time and RAM.\n"
      )
      
      object <- qs2::qs_read(SOURCE, nthreads = 1)
      
      if (
        !inherits(object, "Seurat") ||
        !"RNA" %in% names(object@assays)
      ) {
        stop("Expected a Seurat object with an RNA assay.")
      }
      
      if (!"counts" %in% SeuratObject::Layers(object[["RNA"]])) {
        stop("A joined RNA layer named 'counts' is required.")
      }
      
      counts <- SeuratObject::LayerData(
        object[["RNA"]],
        layer = "counts"
      )
      
      if (!inherits(counts, "sparseMatrix")) {
        stop("Expected sparse RNA counts.")
      }
      
      if (!all(barcodes %in% colnames(counts))) {
        stop("Bundle barcodes are missing from RNA counts.")
      }
      
      missing_genes <- setdiff(GENES, rownames(counts))
      
      if (length(missing_genes)) {
        stop(
          "Missing genes: ",
          paste(missing_genes, collapse = ", ")
        )
      }
      
      md <- object[[]]
      
      for (image_name in IMAGE_NAMES) {
        
        b <- read_bundle(image_name)
        index <- match(b$points$barcode, rownames(md))
        
        if (anyNA(index)) {
          stop("Source metadata are missing bundle barcodes.")
        }
        
        for (column in c("sample_id", "mouse_id", "treatment")) {
          
          if (
            !column %in% names(md) ||
            !identical(
              as.character(md[[column]][index]),
              as.character(b$points[[column]])
            )
          ) {
            stop(
              "Source/bundle identity mismatch: ",
              image_name, " / ", column
            )
          }
        }
        
        rm(b)
      }
      
      cat("\nCalculating library sizes and extracting LHA markers...\n")
      
      libraries <- Matrix::colSums(counts)
      libraries <- libraries[match(barcodes, colnames(counts))]
      
      raw <- as.matrix(counts[GENES, barcodes, drop = FALSE])
      
      if (
        any(!is.finite(libraries) | libraries < 0) ||
        any(!is.finite(raw) | raw < 0)
      ) {
        stop("Invalid counts or library sizes.")
      }
      
      expression <- log1p(
        sweep(
          raw,
          MARGIN = 2,
          STATS = ifelse(libraries > 0, libraries, 1),
          FUN = "/"
        ) * 10000
      )
      
      list(
        signature = source_signature,
        raw = raw,
        expression = expression
      )
    }
    
    cache <- build_cache()
    gc(full = TRUE)
  }
  
  saveRDS(cache, CACHE_FILE)
  
  
  # 06_DISPLAY_SCALES ----------------------------------------------------------
  
  display_caps <- setNames(
    vapply(GENES, function(gene) {
      
      values <- cache$expression[
        gene, cache$expression[gene, ] > 0
      ]
      
      if (!length(values)) {
        return(1)
      }
      
      as.numeric(stats::quantile(
        values,
        probs = DISPLAY_QUANTILE,
        names = FALSE
      ))
    }, numeric(1)),
    GENES
  )
  
  
  # 07_RESTORE_SAVED_PROGRESS --------------------------------------------------
  
  reviewed <- if (file.exists(MANIFEST_FILE)) {
    readRDS(MANIFEST_FILE)
  } else {
    list()
  }
  
  if (!is.list(reviewed)) {
    stop("Invalid saved manifest.")
  }
  
  for (i in seq_len(nrow(jobs))) {
    
    job <- jobs[i, , drop = FALSE]
    entry <- reviewed[[job$key]]
    
    if (is.null(entry)) {
      next
    }
    
    if (
      !is.list(entry) ||
      !all(c("job", "status", "reason", "polygons") %in% names(entry))
    ) {
      stop("Invalid saved entry: ", job$key)
    }
    
    for (column in c(
      "sample_id", "mouse_id", "treatment", "region", "key"
    )) {
      
      if (!identical(
        as.character(entry$job[[column]]),
        as.character(job[[column]])
      )) {
        stop("Saved mouse identity mismatch: ", job$key)
      }
    }
    
    if (
      !entry$status %in% c("Approved", "Not_assigned") ||
      (entry$status == "Approved" && !length(entry$polygons))
    ) {
      stop("Invalid saved status: ", job$key)
    }
  }
  
  
  # 08_DRAW_ONE_LARGE_MULTICOLOR_IMAGE -----------------------------------------
  
  draw_multicolor <- function(b, job, polygons = list()) {
    
    p <- b$points
    own <- p$mouse_id == as.character(job$mouse_id)
    
    index <- match(p$barcode, colnames(cache$expression))
    
    if (anyNA(index)) {
      stop("Marker cache is missing bundle barcodes.")
    }
    
    graphics::par(
      mfrow = c(1, 1),
      mar = c(4, 1, 4, 9),
      xpd = FALSE
    )
    
    graphics::plot.new()
    
    graphics::plot.window(
      xlim = c(0, b$image_width),
      ylim = c(b$image_height, 0),
      asp = 1,
      xaxs = "i",
      yaxs = "i"
    )
    
    graphics::rasterImage(
      b$image,
      0, b$image_height,
      b$image_width, 0,
      interpolate = FALSE
    )
    
    marker_counts <- setNames(integer(length(GENES)), GENES)
    layers <- list()
    
    for (gene in GENES) {
      
      values <- as.numeric(cache$expression[gene, index])
      raw_values <- as.numeric(cache$raw[gene, index])
      
      keep <- (
        own &
          raw_values >= MIN_RAW_COUNT_DISPLAY &
          values > 0
      )
      
      marker_counts[gene] <- sum(keep)
      
      if (!any(keep)) {
        next
      }
      
      layers[[gene]] <- data.frame(
        x = p$x_lowres[keep],
        y = p$y_lowres[keep],
        gene = gene,
        strength = pmin(values[keep] / display_caps[[gene]], 1),
        stringsAsFactors = FALSE
      )
    }
    
    if (length(layers)) {
      
      points_to_draw <- do.call(rbind, layers)
      
      points_to_draw <- points_to_draw[
        order(points_to_draw$strength), , drop = FALSE
      ]
      
      graphics::points(
        points_to_draw$x,
        points_to_draw$y,
        pch = unname(MARKER_SYMBOLS[points_to_draw$gene]),
        col = grDevices::adjustcolor(
          unname(MARKER_COLORS[points_to_draw$gene]),
          alpha.f = 0.80
        ),
        cex = POINT_SIZE * (
          0.60 + 0.65 * points_to_draw$strength
        ),
        lwd = 1
      )
    }
    
    for (j in seq_along(polygons)) {
      
      polygon <- polygons[[j]]
      
      graphics::polygon(
        polygon$x_lowres,
        polygon$y_lowres,
        border = "#FF2020",
        col = NA,
        lwd = 2.5
      )
      
      graphics::text(
        mean(polygon$x_lowres),
        mean(polygon$y_lowres),
        labels = paste0("LHA ROI ", j),
        col = "#FF2020",
        cex = 0.9,
        font = 2
      )
    }
    
    limits <- graphics::par("usr")
    
    graphics::legend(
      x = limits[2] + 0.02 * diff(limits[1:2]),
      y = limits[4],
      xjust = 0,
      yjust = 1,
      xpd = NA,
      legend = c(
        paste0(GENES, " (", marker_counts[GENES], " bins)"),
        "ROI boundary"
      ),
      col = c(unname(MARKER_COLORS[GENES]), "#FF2020"),
      pch = c(unname(MARKER_SYMBOLS[GENES]), NA),
      lty = c(rep(NA, length(GENES)), 1),
      lwd = c(rep(1, length(GENES)), 2.5),
      pt.cex = 1.2,
      cex = 0.85,
      bg = "white",
      title = "Marker expression"
    )
    
    graphics::title(
      main = paste0(
        "LHA annotation | Mouse ", job$mouse_id,
        " | ", job$treatment,
        "\n", paste(GENES, collapse = " + ")
      ),
      sub = paste0(
        "Draw anatomically reviewed LHA boundaries",
        " | raw counts >= ", MIN_RAW_COUNT_DISPLAY,
        "\nOnly this mouse's markers are shown.",
        " Marker sizes are scaled separately within each gene."
      ),
      cex.main = 1.05,
      cex.sub = 0.75
    )
    
    invisible(NULL)
  }
  
  
  # 09_SAVE_MANIFEST_AND_READABLE_EXPORTS --------------------------------------
  
  save_progress <- function() {
    
    saveRDS(reviewed, MANIFEST_FILE)
    
    keys <- intersect(jobs$key, names(reviewed))
    
    summary_rows <- lapply(keys, function(key) {
      
      entry <- reviewed[[key]]
      
      data.frame(
        entry$job,
        status = entry$status,
        reason = entry$reason,
        n_polygons = length(entry$polygons),
        stringsAsFactors = FALSE
      )
    })
    
    if (length(summary_rows)) {
      write.csv(
        do.call(rbind, summary_rows),
        file.path(ROOT, "LHA_review_summary.csv"),
        row.names = FALSE
      )
    }
    
    vertex_rows <- list()
    
    for (key in keys) {
      
      entry <- reviewed[[key]]
      
      for (j in seq_along(entry$polygons)) {
        
        vertex_rows[[paste(key, j)]] <- data.frame(
          sample_id = entry$job$sample_id,
          mouse_id = entry$job$mouse_id,
          treatment = entry$job$treatment,
          region = REGION,
          polygon_number = j,
          entry$polygons[[j]],
          stringsAsFactors = FALSE
        )
      }
    }
    
    vertex_file <- file.path(
      ROOT, "LHA_approved_polygon_vertices.csv"
    )
    
    if (length(vertex_rows)) {
      
      write.csv(
        do.call(rbind, vertex_rows),
        vertex_file,
        row.names = FALSE
      )
      
    } else {
      
      empty_vertices <- data.frame(
        sample_id = character(),
        mouse_id = character(),
        treatment = character(),
        region = character(),
        polygon_number = integer(),
        vertex_order = integer(),
        x_lowres = numeric(),
        y_lowres = numeric(),
        x_fullres = numeric(),
        y_fullres = numeric()
      )
      
      write.csv(
        empty_vertices,
        vertex_file,
        row.names = FALSE
      )
    }
    
    invisible(NULL)
  }
  
  
  # 10_GRAPHICS_DEVICE ---------------------------------------------------------
  
  annotation_device <- NULL
  
  ensure_device <- function() {
    
    if (
      is.null(annotation_device) ||
      !annotation_device %in% grDevices::dev.list()
    ) {
      
      if (.Platform$OS.type == "windows") {
        grDevices::windows(width = 15, height = 11)
      } else {
        grDevices::dev.new(width = 15, height = 11)
      }
      
      annotation_device <<- grDevices::dev.cur()
      
    } else {
      
      grDevices::dev.set(annotation_device)
    }
  }
  
  
  # 11_INTERACTIVE_ANNOTATION --------------------------------------------------
  
  cat(
    "\nONE MULTICOLOR IMAGE PER MOUSE",
    "\nCommands: draw / undo / save / absent / stop",
    "\nMultiple polygons per mouse are supported.",
    "\nMaximize the graphics window before drawing if needed.",
    "\nPreviously reviewed mice will be skipped.",
    "\nCurrent unsaved polygons are lost if you choose stop.\n"
  )
  
  for (i in seq_len(nrow(jobs))) {
    
    job <- jobs[i, , drop = FALSE]
    
    if (!is.null(reviewed[[job$key]])) {
      next
    }
    
    b <- read_bundle(job$sample_id)
    polygons <- list()
    
    repeat {
      
      ensure_device()
      draw_multicolor(b, job, polygons)
      
      command <- tolower(trimws(readline(
        paste0(
          "\nMouse ", job$mouse_id,
          "\ndraw / undo / save / absent / stop: "
        )
      )))
      
      if (command == "stop") {
        
        cat(
          "\nPaused.",
          "\nPreviously reviewed mice remain saved.",
          "\nCurrent unsaved polygons are not saved.",
          "\nRerun this script to resume.\n"
        )
        
        return(invisible(NULL))
      }
      
      if (command == "undo") {
        
        if (length(polygons)) {
          polygons <- polygons[-length(polygons)]
        } else {
          cat("\nNo unsaved polygons to remove.\n")
        }
        
        next
      }
      
      if (command == "absent") {
        
        if (length(polygons)) {
          
          cat(
            "\nRemove candidate polygons with undo first,",
            " or approve them with save.\n"
          )
          
          next
        }
        
        reason <- trimws(readline(
          "Reason LHA cannot be confidently assigned: "
        ))
        
        if (!nzchar(reason)) {
          cat("\nPlease enter a reason.\n")
          next
        }
        
        reviewed[[job$key]] <- list(
          job = job,
          status = "Not_assigned",
          reason = reason,
          polygons = list(),
          markers = GENES
        )
        
        save_progress()
        break
      }
      
      if (command == "save") {
        
        if (!length(polygons)) {
          
          cat(
            "\nDraw at least one polygon,",
            " or choose absent.\n"
          )
          
          next
        }
        
        answer <- tolower(trimws(readline(
          "Approve these LHA boundaries? yes/no: "
        )))
        
        if (answer != "yes") {
          next
        }
        
        reviewed[[job$key]] <- list(
          job = job,
          status = "Approved",
          reason = "",
          polygons = polygons,
          markers = GENES,
          display_mode = "Multicolor overlay"
        )
        
        save_progress()
        
        # The manifest and vertices are saved before QC export.
        tryCatch(
          {
            grDevices::png(
              filename = file.path(
                QC_DIR,
                paste0(job$key, "__multicolor.png")
              ),
              width = 2400,
              height = 1800,
              res = 160
            )
            
            tryCatch(
              draw_multicolor(b, job, polygons),
              finally = grDevices::dev.off()
            )
          },
          error = function(e) {
            warning(
              "Annotation saved, but QC export failed: ",
              conditionMessage(e),
              call. = FALSE
            )
          }
        )
        
        cat(
          "\nApproved mouse ", job$mouse_id,
          "\nReviewed: ",
          sum(jobs$key %in% names(reviewed)),
          "/", nrow(jobs), "\n",
          sep = ""
        )
        
        break
      }
      
      if (command != "draw") {
        
        cat("\nChoose draw, undo, save, absent, or stop.\n")
        next
      }
      
      cat(
        "\nClick boundary vertices on the multicolor image.",
        "\nRight-click and choose Stop to finish.",
        "\nDraw only the mouse named in the plot title.\n"
      )
      
      clicks <- graphics::locator(
        n = 200,
        type = "o",
        pch = 16,
        col = "#FF2020",
        lwd = 2
      )
      
      if (is.null(clicks)) {
        next
      }
      
      xy <- data.frame(x = clicks$x, y = clicks$y)
      
      if (
        nrow(unique(xy)) < 3L ||
        any(!is.finite(as.matrix(xy))) ||
        any(clicks$x < 0 | clicks$x > b$image_width) ||
        any(clicks$y < 0 | clicks$y > b$image_height)
      ) {
        
        cat(
          "\nInvalid polygon.",
          " Use at least three distinct vertices",
          " inside the image.\n"
        )
        
        next
      }
      
      candidate <- data.frame(
        vertex_order = seq_along(clicks$x),
        x_lowres = clicks$x,
        y_lowres = clicks$y,
        x_fullres = clicks$x / b$lowres_scale,
        y_fullres = clicks$y / b$lowres_scale
      )
      
      draw_multicolor(
        b, job,
        c(polygons, list(candidate))
      )
      
      answer <- tolower(trimws(readline(
        "Keep this polygon? yes/no: "
      )))
      
      if (answer == "yes") {
        polygons[[length(polygons) + 1L]] <- candidate
      }
    }
    
    rm(b)
    gc(full = TRUE)
  }
  
  
  # 12_FINISH -----------------------------------------------------------------
  
  cat(
    "\nLHA annotation review complete.",
    "\nNo DGE was performed.",
    "\nNo spatial-bin assignments were performed.",
    "\nExisting ARC/PVN annotations and source QS2 were not modified.",
    "\n\nOutput folder:\n", ROOT,
    "\n\nSaved review manifest:\n", MANIFEST_FILE,
    "\n\nReview summary:\n",
    file.path(ROOT, "LHA_review_summary.csv"),
    "\n\nApproved polygon coordinates:\n",
    file.path(ROOT, "LHA_approved_polygon_vertices.csv"),
    "\n",
    sep = ""
  )
  
})

# =============================================================================
# LHA POLYGON AUDIT — READ ONLY
# No Seurat loading, DGE, ORA, or file modifications.
# =============================================================================

local({
  
  ROOT <- paste0(
    "F:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/Dataout/LHA_multicolor_annotation"
  )
  
  manifest_file <- file.path(ROOT, "LHA_multicolor_manifest.rds")
  vertices_file <- file.path(ROOT, "LHA_approved_polygon_vertices.csv")
  summary_file  <- file.path(ROOT, "LHA_review_summary.csv")
  
  expected <- data.frame(
    sample_id = c(
      "sample_992_986", "sample_992_986",
      "sample_993_987", "sample_993_987",
      "sample_979_984", "sample_979_984",
      "sample_TL_982", "sample_TL_982"
    ),
    mouse_id = c("986", "992", "993", "987", "984", "979", "982", "TL"),
    treatment = c(
      "ctrl", "E2", "E2", "ctrl",
      "DHT+E2", "DHT", "DHT+E2", "DHT"
    ),
    stringsAsFactors = FALSE
  )
  
  expected$key <- paste(
    expected$sample_id, expected$mouse_id, "LHA",
    sep = "__"
  )
  
  paths <- c(
    manifest = manifest_file,
    polygon_vertices = vertices_file,
    review_summary = summary_file
  )
  
  cat("\nFILE CHECK\n")
  print(data.frame(
    file = names(paths),
    exists = file.exists(paths),
    row.names = NULL
  ))
  
  if (!file.exists(manifest_file) || !file.exists(vertices_file)) {
    stop("Required manifest or polygon-coordinate CSV is missing.")
  }
  
  manifest <- readRDS(manifest_file)
  
  vertices <- read.csv(
    vertices_file,
    colClasses = "character",
    check.names = FALSE
  )
  
  if (!is.list(manifest) || is.null(names(manifest)) ||
      anyDuplicated(names(manifest))) {
    stop("Manifest must be a uniquely named list.")
  }
  
  required <- c(
    "sample_id", "mouse_id", "treatment", "region",
    "polygon_number", "vertex_order",
    "x_lowres", "y_lowres", "x_fullres", "y_fullres"
  )
  
  if (!all(required %in% names(vertices))) {
    stop(
      "Vertex CSV is missing columns: ",
      paste(setdiff(required, names(vertices)), collapse = ", ")
    )
  }
  
  vertex_fields <- c(
    "vertex_order", "x_lowres", "y_lowres",
    "x_fullres", "y_fullres"
  )
  
  valid_polygon <- function(p) {
    
    if (!is.data.frame(p) ||
        !all(vertex_fields %in% names(p)) ||
        nrow(p) < 3L) {
      return(FALSE)
    }
    
    if (!all(vapply(p[, vertex_fields, drop = FALSE],
                    is.numeric, logical(1)))) {
      return(FALSE)
    }
    
    if (any(!is.finite(as.matrix(p[, vertex_fields, drop = FALSE])))) {
      return(FALSE)
    }
    
    if (!identical(as.numeric(p$vertex_order),
                   as.numeric(seq_len(nrow(p))))) {
      return(FALSE)
    }
    
    xy <- unique(p[, c("x_lowres", "y_lowres"), drop = FALSE])
    
    if (nrow(xy) < 3L) {
      return(FALSE)
    }
    
    # Nonzero enclosed area; shift coordinates for numerical stability.
    x <- p$x_lowres - p$x_lowres[1]
    y <- p$y_lowres - p$y_lowres[1]
    next_vertex <- c(seq.int(2L, length(x)), 1L)
    
    area <- abs(sum(
      x * y[next_vertex] - x[next_vertex] * y
    )) / 2
    
    is.finite(area) && area > 0
  }
  
  audit <- lapply(seq_len(nrow(expected)), function(i) {
    
    e <- expected[i, , drop = FALSE]
    entry <- manifest[[e$key]]
    
    result <- data.frame(
      mouse_id = e$mouse_id,
      treatment = e$treatment,
      status = "MISSING",
      n_polygons = 0L,
      n_vertices = 0L,
      identity_ok = FALSE,
      polygons_valid = FALSE,
      csv_matches = FALSE,
      ready = FALSE,
      stringsAsFactors = FALSE
    )
    
    if (!is.list(entry) ||
        !all(c("job", "status", "polygons") %in% names(entry))) {
      return(result)
    }
    
    result$status <- paste(entry$status, collapse = ";")
    
    identity_ok <- all(vapply(
      c("sample_id", "mouse_id", "treatment", "region", "key"),
      function(field) {
        wanted <- if (field == "region") {
          "LHA"
        } else {
          as.character(e[[field]])
        }
        
        identical(as.character(entry$job[[field]]), wanted)
      },
      logical(1)
    ))
    
    result$identity_ok <- identity_ok
    
    polygons <- entry$polygons
    
    if (!is.list(polygons)) {
      return(result)
    }
    
    result$n_polygons <- length(polygons)
    result$n_vertices <- sum(vapply(
      polygons,
      function(p) if (is.data.frame(p)) nrow(p) else 0L,
      integer(1)
    ))
    
    result$polygons_valid <- (
      length(polygons) > 0L &&
        all(vapply(polygons, valid_polygon, logical(1)))
    )
    
    csv_mouse <- vertices[
      !is.na(vertices$sample_id) &
        !is.na(vertices$mouse_id) &
        vertices$sample_id == e$sample_id &
        vertices$mouse_id == e$mouse_id,
      ,
      drop = FALSE
    ]
    
    csv_ok <- result$polygons_valid &&
      nrow(csv_mouse) == result$n_vertices &&
      all(!is.na(csv_mouse$treatment)) &&
      all(csv_mouse$treatment == e$treatment) &&
      all(!is.na(csv_mouse$region)) &&
      all(csv_mouse$region == "LHA") &&
      setequal(
        unique(csv_mouse$polygon_number),
        as.character(seq_along(polygons))
      )
    
    if (isTRUE(csv_ok)) {
      
      csv_ok <- all(vapply(seq_along(polygons), function(j) {
        
        p <- polygons[[j]]
        
        q <- csv_mouse[
          csv_mouse$polygon_number == as.character(j),
          vertex_fields,
          drop = FALSE
        ]
        
        q[] <- lapply(q, function(x) {
          suppressWarnings(as.numeric(x))
        })
        
        if (nrow(q) != nrow(p) ||
            any(!is.finite(as.matrix(q)))) {
          return(FALSE)
        }
        
        q <- q[order(q$vertex_order), , drop = FALSE]
        
        isTRUE(all.equal(
          unname(as.matrix(p[, vertex_fields, drop = FALSE])),
          unname(as.matrix(q)),
          tolerance = 1e-8,
          check.attributes = FALSE
        ))
        
      }, logical(1)))
    }
    
    result$csv_matches <- isTRUE(csv_ok)
    
    result$ready <- (
      identical(result$status, "Approved") &&
        result$identity_ok &&
        result$polygons_valid &&
        result$csv_matches
    )
    
    result
  })
  
  audit <- do.call(rbind, audit)
  
  extra_manifest <- setdiff(names(manifest), expected$key)
  
  csv_keys <- paste(
    vertices$sample_id, vertices$mouse_id, vertices$region,
    sep = "__"
  )
  
  extra_csv <- setdiff(unique(csv_keys), expected$key)
  
  cat("\nLHA POLYGON AUDIT\n")
  print(audit, row.names = FALSE)
  
  cat(
    "\nTotal polygons:", sum(audit$n_polygons),
    "\nTotal manifest vertices:", sum(audit$n_vertices),
    "\nTotal CSV vertices:", nrow(vertices),
    "\nMice ready:", sum(audit$ready), "/", nrow(expected), "\n"
  )
  
  if (length(extra_manifest)) {
    cat("\nUnexpected manifest entries:\n")
    print(extra_manifest)
  }
  
  if (length(extra_csv)) {
    cat("\nUnexpected CSV image/mouse/region entries:\n")
    print(extra_csv)
  }
  
  if (file.exists(summary_file)) {
    cat("\nSAVED REVIEW SUMMARY\n")
    print(
      read.csv(summary_file, colClasses = "character"),
      row.names = FALSE
    )
  }
  
  if (all(audit$ready) &&
      !length(extra_manifest) &&
      !length(extra_csv)) {
    
    cat(
      "\nPASS: All eight mice have approved, structurally valid polygons",
      "\nand matching exported vertex coordinates.",
      "\nThis checks saved data integrity, not anatomical accuracy",
      "\nor how many spatial bins lie inside the boundaries.\n"
    )
    
  } else {
    
    cat(
      "\nCHECK REQUIRED: One or more mice are missing, not approved,",
      "\nhave invalid polygon data, or disagree with the coordinate CSV.",
      "\nDo not start DGE until the audit is reviewed.\n"
    )
  }
  
})

# =============================================================================
# LHA ALL-CELL-TYPE DGE + ORA | QLab
# Run the entire script in R. No objects in .GlobalEnv are required.
# Inputs: approved LHA_multicolor_manifest.rds, ARC image bundles, source QS2.
# Outputs: timestamped results; original annotation files are never modified.
# Statistical model: exploratory pooled spatial-bin Wilcoxon, NOT mouse-level DE.
# =============================================================================
local({
  
  # 01 SETTINGS ---------------------------------------------------------------
  BASE <- "F:/ST_hypo_study/Bioinformatics Core/visium_analysis_output"
  ANNOTATION <- file.path(BASE, "Dataout", "LHA_multicolor_annotation")
  MANIFEST <- file.path(ANNOTATION, "LHA_multicolor_manifest.rds")
  BUNDLE_DIR <- file.path(BASE, "Dataout", "ARC_annotation")
  SOURCE <- file.path(BASE, "objects", "merged_filt_KNDy_reclassified.qs2")
  OUTPUT <- file.path(BASE, "Dataout", "LHA_AllCellTypes")
  CACHE_DIR <- file.path(OUTPUT, "Cache")
  CELLTYPE_COLUMN <- "cell_type_detailed"
  INSTALL_MISSING <- FALSE
  REBUILD_CACHE <- FALSE
  MIN_BINS_PER_GROUP <- 3L
  MIN_MICE_PER_GROUP <- 2L
  MIN_PCT <- 0.10
  DEG_FDR <- 0.05
  DEG_LOG2FC <- 0.25
  ORA_FDR <- 0.05
  MIN_ORA_GENES <- 5L
  MIN_GENESET_SIZE <- 10L
  MAX_GENESET_SIZE <- 500L
  RUN_KEGG <- TRUE  # Requires internet; failures are logged, not fatal.
  comparisons <- data.frame(
    comparison=c("E2_vs_ctrl", "DHTplusE2_vs_E2"),
    group1=c("E2", "DHT+E2"), group2=c("ctrl", "E2"),
    stringsAsFactors=FALSE
  )
  set.seed(123)
  options(timeout=max(600, getOption("timeout", 60)))
  cran <- c("Seurat", "SeuratObject", "Matrix", "qs2", "sp",
            "ggplot2", "ggrepel", "future")
  bioc <- c("AnnotationDbi", "org.Mm.eg.db", "clusterProfiler")
  installed <- function(p) requireNamespace(p, quietly=TRUE)
  miss_c <- cran[!vapply(cran, installed, logical(1))]
  miss_b <- bioc[!vapply(bioc, installed, logical(1))]
  if(length(c(miss_c, miss_b))) {
    if(!INSTALL_MISSING) stop("Missing packages: ", paste(c(miss_c,miss_b),collapse=", "),
                              ". Set INSTALL_MISSING <- TRUE to install, then rerun.")
    if(length(miss_c)) install.packages(miss_c, repos="https://cloud.r-project.org")
    if(length(miss_b)) {
      if(!installed("BiocManager")) install.packages("BiocManager",repos="https://cloud.r-project.org")
      BiocManager::install(miss_b, ask=FALSE, update=FALSE)
    }
  }
  for(p in c(cran,bioc)) if(!installed(p)) stop("Package unavailable: ",p)
  future::plan(future::sequential)
  OrgDb <- getExportedValue("org.Mm.eg.db", "org.Mm.eg.db")
  for(p in c(MANIFEST,SOURCE)) if(!file.exists(p)) stop("Missing input: ",p)
  if(!dir.exists(BUNDLE_DIR)) stop("Missing bundle directory: ",BUNDLE_DIR)
  dir.create(CACHE_DIR,recursive=TRUE,showWarnings=FALSE)
  run <- file.path(OUTPUT,paste0("Run_",format(Sys.time(),"%Y%m%d_%H%M%S")))
  if(dir.exists(run)) stop("Run folder already exists: ",run)
  dir.create(run,recursive=TRUE)
  for(d in c("QC","Summaries","Gene_mapping")) dir.create(file.path(run,d))
  csv <- function(x,path) utils::write.csv(x,path,row.names=FALSE,na="")
  status_file <- function(path,status,detail="") writeLines(
    c(paste("Status:",status),paste("Detail:",detail)),path)
  file_identity <- function(paths) {
    info <- file.info(paths)
    data.frame(path=normalizePath(paths,winslash="/",mustWork=TRUE),
               size=unname(info$size),mtime=as.numeric(info$mtime),stringsAsFactors=FALSE)
  }
  
  # 02 VALIDATE MANIFEST AND BUILD SPATIAL ASSIGNMENTS --------------------------
  manifest <- readRDS(MANIFEST)
  if(!is.list(manifest) || !length(manifest)) stop("Empty/invalid manifest")
  jobs <- list()
  for(i in seq_along(manifest)) {
    e <- manifest[[i]]
    if(!is.list(e) || !all(c("job","status","polygons") %in% names(e))) stop("Invalid manifest entry")
    if(!is.data.frame(e$job) || nrow(e$job)!=1L ||
       !all(c("sample_id","mouse_id","treatment","region") %in% names(e$job))) stop("Invalid job")
    j <- e$job[,c("sample_id","mouse_id","treatment","region"),drop=FALSE]
    j[] <- lapply(j,as.character)
    if(anyNA(j) || j$region!="LHA") stop("Manifest contains invalid/non-LHA identity")
    if(!e$status %in% c("Approved","Not_assigned")) stop("Invalid status")
    if(e$status=="Approved" && !length(e$polygons)) stop("Approved entry has no polygons")
    j$entry_index <- i; j$status <- e$status
    jobs[[i]] <- j
  }
  jobs <- do.call(rbind,jobs); rownames(jobs) <- NULL
  if(anyDuplicated(paste(jobs$sample_id,jobs$mouse_id))) stop("Duplicate mouse/image entries")
  if(anyDuplicated(jobs$mouse_id)) stop("Mouse IDs repeat across images; review design before analysis")
  images <- unique(jobs$sample_id)
  all_paths <- list.files(BUNDLE_DIR,recursive=TRUE,full.names=TRUE)
  bundle_paths <- setNames(vapply(images,function(image) {
    name <- paste0(image,"_annotation_bundle.rds")
    direct <- file.path(BUNDLE_DIR,name)
    if(file.exists(direct)) return(direct)
    hit <- all_paths[basename(all_paths)==name]
    if(length(hit)!=1L) stop("Cannot uniquely locate bundle: ",name)
    hit
  },character(1)),images)
  tables <- list(); cover <- list(); vertices <- list(); kcover <- 0L
  for(image in images) {
    b <- readRDS(bundle_paths[[image]])
    cols <- c("barcode","sample_id","mouse_id","treatment",CELLTYPE_COLUMN,"x_fullres","y_fullres")
    if(!identical(b$image_name,image) || !is.data.frame(b$points) ||
       !all(cols %in% names(b$points))) stop("Invalid bundle: ",image)
    pts <- b$points[,cols,drop=FALSE]
    for(nm in c("barcode","sample_id","mouse_id","treatment",CELLTYPE_COLUMN)) pts[[nm]] <- as.character(pts[[nm]])
    if(anyNA(pts[,c("barcode","sample_id","mouse_id","treatment")]) ||
       anyDuplicated(pts$barcode) || !all(pts$sample_id==image) ||
       any(!is.finite(pts$x_fullres)) || any(!is.finite(pts$y_fullres))) stop("Invalid bundle points")
    image_jobs <- jobs[jobs$sample_id==image,,drop=FALSE]
    if(!setequal(unique(pts$mouse_id),image_jobs$mouse_id)) stop("Manifest/bundle mice mismatch: ",image)
    inside <- rep(FALSE,nrow(pts)); roi_ids <- rep("",nrow(pts)); boundary <- rep(FALSE,nrow(pts))
    for(z in seq_len(nrow(image_jobs))) {
      j <- image_jobs[z,,drop=FALSE]; e <- manifest[[j$entry_index]]
      idx <- which(pts$mouse_id==j$mouse_id)
      if(!identical(unique(pts$treatment[idx]),j$treatment)) stop("Treatment mismatch: ",j$mouse_id)
      for(r in seq_along(e$polygons)) {
        poly <- e$polygons[[r]]
        if(!all(c("vertex_order","x_fullres","y_fullres") %in% names(poly)) || nrow(poly)<3L) stop("Invalid polygon")
        poly <- poly[order(poly$vertex_order),,drop=FALSE]
        xy <- poly[,c("x_fullres","y_fullres"),drop=FALSE]
        if(any(!is.finite(as.matrix(xy))) || nrow(unique(xy))<3L) stop("Invalid polygon vertices")
        if(all(c("x_lowres","y_lowres") %in% names(poly))) {
          if(any(abs(poly$x_lowres-poly$x_fullres*b$lowres_scale)>1e-5) ||
             any(abs(poly$y_lowres-poly$y_fullres*b$lowres_scale)>1e-5)) stop("Polygon scale mismatch")
        }
        hit <- sp::point.in.polygon(pts$x_fullres[idx],pts$y_fullres[idx],poly$x_fullres,poly$y_fullres)
        selected <- idx[hit>0L]
        if(e$status!="Approved") stop("Unapproved entry contains polygons")
        inside[selected] <- TRUE
        roi_ids[selected] <- ifelse(nzchar(roi_ids[selected]),paste(roi_ids[selected],r,sep=";"),as.character(r))
        boundary[idx] <- boundary[idx] | hit %in% c(2L,3L)
        vertices[[paste(image,j$mouse_id,r,sep="__")]] <- data.frame(
          sample_id=image,mouse_id=j$mouse_id,treatment=j$treatment,region="LHA",polygon_number=r,poly)
      }
      kcover <- kcover+1L
      cover[[kcover]] <- data.frame(sample_id=image,mouse_id=j$mouse_id,treatment=j$treatment,
                                    status=e$status,n_polygons=length(e$polygons),total_sampled_bins=length(idx),
                                    LHA_bins=if(e$status=="Approved") sum(inside[idx]) else NA_integer_)
    }
    pts$region <- "LHA"; pts$ROI_ids <- roi_ids; pts$on_polygon_boundary <- boundary
    tables[[image]] <- pts[inside,,drop=FALSE]
    rm(b,pts); gc(full=TRUE)
  }
  annotations <- do.call(rbind,tables); rownames(annotations) <- NULL
  if(!nrow(annotations)) stop("No bins selected by the approved polygons")
  if(anyDuplicated(annotations$barcode)) stop("Duplicate LHA barcodes")
  annotations <- annotations[order(annotations$sample_id,annotations$mouse_id,annotations$barcode),,drop=FALSE]
  rownames(annotations) <- annotations$barcode
  csv(annotations,file.path(run,"QC","LHA_bin_assignments.csv"))
  csv(do.call(rbind,cover),file.path(run,"QC","LHA_coverage_by_mouse.csv"))
  if(length(vertices)) csv(do.call(rbind,vertices),file.path(run,"QC","approved_polygon_vertices.csv"))
  saveRDS(manifest,file.path(run,"QC","approved_manifest_snapshot.rds"))
  valid_type <- !is.na(annotations[[CELLTYPE_COLUMN]]) & nzchar(trimws(annotations[[CELLTYPE_COLUMN]]))
  csv(annotations[!valid_type,,drop=FALSE],file.path(run,"QC","bins_without_celltype.csv"))
  annotations <- annotations[valid_type,,drop=FALSE]
  if(!nrow(annotations)) stop("No annotated cell types in LHA")
  celltypes <- sort(unique(annotations[[CELLTYPE_COLUMN]]))
  clean_name <- function(x) {
    y <- gsub("[^A-Za-z0-9_-]+","_",x)
    y <- gsub("^_+|_+$","",y)
    ifelse(nzchar(y),substr(y,1,100),"Celltype")
  }
  type_map <- data.frame(celltype=celltypes,folder=make.unique(clean_name(celltypes),sep="_"))
  csv(type_map,file.path(run,"QC","celltype_folder_mapping.csv"))
  count_rows <- list(); n <- 0L
  for(i in seq_len(nrow(jobs))) for(ct in celltypes) {
    j <- jobs[i,]; n <- n+1L
    count_rows[[n]] <- data.frame(sample_id=j$sample_id,mouse_id=j$mouse_id,treatment=j$treatment,
                                  celltype=ct,annotation_status=j$status,
                                  bins=if(j$status=="Approved") sum(annotations$sample_id==j$sample_id &
                                                                      annotations$mouse_id==j$mouse_id & annotations[[CELLTYPE_COLUMN]]==ct) else NA_integer_)
  }
  csv(do.call(rbind,count_rows),file.path(run,"QC","counts_by_mouse_treatment_celltype.csv"))
  
  # 03 LOAD OR BUILD LHA-ONLY NORMALIZED EXPRESSION CACHE ------------------------
  signature <- list(manifest_md5=unname(tools::md5sum(MANIFEST)),
                    bundles=file_identity(unname(bundle_paths)),source=file_identity(SOURCE),
                    barcodes=annotations$barcode,celltype_column=CELLTYPE_COLUMN,
                    normalization="LogNormalize",scale_factor=10000)
  cache_file <- file.path(CACHE_DIR,"LHA_allcelltypes_RNA_LogNormalize.rds")
  cache_info <- file.path(CACHE_DIR,"LHA_allcelltypes_cache_signature.rds")
  use_cache <- !REBUILD_CACHE && file.exists(cache_file) && file.exists(cache_info) &&
    identical(readRDS(cache_info),signature)
  if(use_cache) {
    cat("\nReading matching LHA-only expression cache...\n")
    obj <- readRDS(cache_file)
  } else {
    cat("\nLoading source QS2 once to build a LHA-only cache...\n")
    source <- qs2::qs_read(SOURCE,nthreads=1)
    if(!inherits(source,"Seurat") || !"RNA" %in% names(source@assays)) stop("Invalid source object")
    md0 <- source[[]]; idx <- match(annotations$barcode,rownames(md0))
    if(anyNA(idx)) stop("LHA barcodes missing from source")
    for(nm in c("sample_id","mouse_id","treatment",CELLTYPE_COLUMN)) {
      if(!nm %in% names(md0) || !identical(as.character(md0[[nm]][idx]),as.character(annotations[[nm]])))
        stop("Source/bundle metadata mismatch: ",nm)
    }
    if(!"counts" %in% SeuratObject::Layers(source[["RNA"]])) stop("Joined RNA counts layer required")
    counts <- SeuratObject::LayerData(source[["RNA"]],layer="counts")[,annotations$barcode,drop=FALSE]
    if(!inherits(counts,"sparseMatrix") || any(!is.finite(counts@x)) || any(counts@x<0) ||
       any(abs(counts@x-round(counts@x))>1e-8)) stop("Invalid sparse RNA counts")
    rm(source,md0,idx); gc(full=TRUE)
    obj <- SeuratObject::CreateSeuratObject(counts=counts,meta.data=annotations,
                                            assay="RNA",min.cells=0,min.features=0,project="LHA_AllCellTypes")
    rm(counts); gc(full=TRUE)
    if(any(obj$nCount_RNA<=0)) stop("Zero-count LHA bins detected")
    obj <- Seurat::NormalizeData(obj,assay="RNA",normalization.method="LogNormalize",scale.factor=10000,verbose=FALSE)
    saveRDS(obj,cache_file); saveRDS(signature,cache_info)
  }
  if(!inherits(obj,"Seurat") || !identical(colnames(obj),annotations$barcode) ||
     !all(c("counts","data") %in% SeuratObject::Layers(obj[["RNA"]]))) stop("Invalid LHA cache")
  md <- obj[[]]
  for(nm in c("sample_id","mouse_id","treatment",CELLTYPE_COLUMN))
    if(!identical(as.character(md[[nm]]),as.character(annotations[[nm]]))) stop("Cache metadata mismatch: ",nm)
  if(!all(unique(c(comparisons$group1,comparisons$group2)) %in% md$treatment))
    stop("Required treatment labels absent; inspect metadata")
  
  # 04 DGE FOR ALL CELL TYPES FIRST -------------------------------------------
  dge_summary <- list()
  for(i in seq_len(nrow(type_map))) for(k in seq_len(nrow(comparisons))) {
    ct <- type_map$celltype[i]; folder <- type_map$folder[i]; cmp <- comparisons[k,]
    out <- file.path(run,folder,"DGE",cmp$comparison)
    ora_out <- file.path(run,folder,"ORA",cmp$comparison)
    dir.create(out,recursive=TRUE); dir.create(ora_out,recursive=TRUE)
    c1 <- rownames(md)[md[[CELLTYPE_COLUMN]]==ct & md$treatment==cmp$group1]
    c2 <- rownames(md)[md[[CELLTYPE_COLUMN]]==ct & md$treatment==cmp$group2]
    n1 <- length(c1); n2 <- length(c2)
    m1 <- length(unique(md[c1,"mouse_id"])); m2 <- length(unique(md[c2,"mouse_id"]))
    rec <- data.frame(celltype=ct,folder=folder,comparison=cmp$comparison,group1=cmp$group1,group2=cmp$group2,
                      bins_group1=n1,bins_group2=n2,mice_group1=m1,mice_group2=m2,
                      status="Pending",tested_genes=NA_integer_,UP=NA_integer_,DOWN=NA_integer_,error_message="")
    cat("\n",ct," | ",cmp$comparison," | bins ",n1," vs ",n2,"\n",sep="")
    if(min(n1,n2)<MIN_BINS_PER_GROUP) {
      rec$status <- "Skipped_insufficient_bins"
    } else if(min(m1,m2)<MIN_MICE_PER_GROUP) {
      rec$status <- "Skipped_insufficient_mice"
    } else {
      err <- ""
      de <- tryCatch(Seurat::FindMarkers(object=obj[["RNA"]],cells.1=c1,cells.2=c2,
                                         slot="data",fc.slot="data",norm.method="LogNormalize",test.use="wilcox",
                                         logfc.threshold=0,min.pct=MIN_PCT,only.pos=FALSE,return.thresh=Inf,
                                         densify=FALSE,base=2,fc.name="avg_log2FC",verbose=FALSE),
                     error=function(e) {err <<- conditionMessage(e); NULL})
      if(is.null(de)) {rec$status <- "DGE_error"; rec$error_message <- err
      } else if(!nrow(de)) {rec$status <- "No_tested_genes"; rec$tested_genes <- 0L
      } else {
        de$gene <- rownames(de)
        de$FDR_BH <- p.adjust(de$p_val,method="BH")
        de$celltype <- ct; de$comparison <- cmp$comparison
        de$group1 <- cmp$group1; de$group2 <- cmp$group2
        de$direction <- "NS"
        valid <- is.finite(de$avg_log2FC) & !is.na(de$FDR_BH)
        de$direction[which(valid & de$FDR_BH<DEG_FDR & de$avg_log2FC>=DEG_LOG2FC & de$avg_log2FC>0)] <- "UP"
        de$direction[which(valid & de$FDR_BH<DEG_FDR & de$avg_log2FC<= -DEG_LOG2FC & de$avg_log2FC<0)] <- "DOWN"
        de <- de[order(de$FDR_BH,-abs(de$avg_log2FC),na.last=TRUE),,drop=FALSE]
        csv(de,file.path(out,"all_tested_genes.csv")); saveRDS(de,file.path(out,"all_tested_genes.rds"))
        csv(de[de$direction!="NS",,drop=FALSE],file.path(out,"significant_DEGs.csv"))
        for(d in c("UP","DOWN")) csv(de[de$direction==d,,drop=FALSE],file.path(out,paste0(d,"_DEGs.csv")))
        rec$status <- "Completed"; rec$tested_genes <- nrow(de)
        rec$UP <- sum(de$direction=="UP"); rec$DOWN <- sum(de$direction=="DOWN")
        plot_error <- tryCatch({
          de$neglog10 <- -log10(pmax(de$FDR_BH,.Machine$double.xmin))
          labs <- do.call(rbind,lapply(c("UP","DOWN"),function(d) head(de[de$direction==d,,drop=FALSE],10)))
          p <- ggplot2::ggplot(de,ggplot2::aes(avg_log2FC,neglog10,color=direction))+
            ggplot2::geom_point(size=1.1,alpha=.65,na.rm=TRUE)+
            ggplot2::scale_color_manual(values=c(UP="#C64545",DOWN="#4682B4",NS="grey75"))+
            ggplot2::geom_vline(xintercept=c(-DEG_LOG2FC,DEG_LOG2FC),linetype="dashed",color="grey40")+
            ggplot2::geom_hline(yintercept=-log10(DEG_FDR),linetype="dashed",color="grey40")+
            ggrepel::geom_text_repel(data=labs,ggplot2::aes(label=gene),size=3,max.overlaps=Inf,seed=123,na.rm=TRUE)+
            ggplot2::labs(title=paste("LHA",ct,sep=" | "),
                          subtitle=paste0(cmp$group1," vs ",cmp$group2," | bins ",n1," vs ",n2,
                                          " | mice ",m1," vs ",m2,"\nExploratory pooled-bin Wilcoxon"),
                          x="log2 fold change (group1 / group2)",y="-log10(BH-adjusted P value)",color="Regulation")+
            ggplot2::theme_classic(base_size=14)
          ggplot2::ggsave(file.path(out,"volcano.pdf"),p,width=10,height=7)
          ggplot2::ggsave(file.path(out,"volcano.png"),p,width=10,height=7,dpi=300)
          ""
        },error=function(e) conditionMessage(e))
        if(nzchar(plot_error)) status_file(file.path(out,"plot_status.txt"),"Plot_error",plot_error)
      }
    }
    status_file(file.path(out,"status.txt"),rec$status,rec$error_message)
    if(rec$status!="Completed") status_file(file.path(ora_out,"status.txt"),"Not_run",rec$status)
    dge_summary[[paste(folder,cmp$comparison,sep="__")]] <- rec
    csv(do.call(rbind,dge_summary),file.path(run,"Summaries","DGE_summary_all_celltypes.csv"))
  }
  dge_table <- do.call(rbind,dge_summary)
  csv(dge_table[,c("celltype","comparison","bins_group1","bins_group2","mice_group1","mice_group2","status")],
      file.path(run,"QC","celltype_analysis_eligibility.csv"))
  genes <- rownames(obj[["RNA"]])
  rm(obj,md); gc(full=TRUE)
  
  # 05 MOUSE SYMBOL -> ENTREZ MAPPING -----------------------------------------
  symbols <- intersect(genes,AnnotationDbi::keys(OrgDb,keytype="SYMBOL"))
  if(!length(symbols)) stop("No mouse gene symbols matched; DGE is saved, but ORA requires gene-ID review")
  mapping <- AnnotationDbi::select(OrgDb,keys=symbols,keytype="SYMBOL",columns="ENTREZID")
  mapping <- unique(mapping[!is.na(mapping$SYMBOL) & !is.na(mapping$ENTREZID),c("SYMBOL","ENTREZID")])
  ambiguous <- names(which(table(mapping$SYMBOL)>1L))
  mapping <- mapping[!mapping$SYMBOL %in% ambiguous,,drop=FALSE]
  csv(mapping,file.path(run,"Gene_mapping","SYMBOL_to_ENTREZID_used.csv"))
  csv(data.frame(gene=genes,status=ifelse(genes %in% ambiguous,"Ambiguous_excluded",
                                          ifelse(genes %in% mapping$SYMBOL,"Mapped","Unmapped"))),file.path(run,"Gene_mapping","mapping_audit.csv"))
  ids <- function(x) unique(as.character(mapping$ENTREZID[mapping$SYMBOL %in% x]))
  
  # 06 ORA: UP AND DOWN SEPARATELY; PLOT SIGNIFICANT TERMS ONLY -----------------
  databases <- c("GO_BP","GO_CC","GO_MF",if(RUN_KEGG) "KEGG")
  ora_summary <- list()
  completed <- dge_table[dge_table$status=="Completed",,drop=FALSE]
  for(i in seq_len(nrow(completed))) {
    row <- completed[i,]; ct <- row$celltype; cmp <- row$comparison
    de <- readRDS(file.path(run,row$folder,"DGE",cmp,"all_tested_genes.rds"))
    base <- file.path(run,row$folder,"ORA",cmp)
    # Use only genes with valid test P values in this cell type/contrast.
    tested <- de$gene[is.finite(de$p_val) & de$p_val>=0 & de$p_val<=1]
    universe <- ids(tested)
    csv(data.frame(gene=tested),file.path(base,"background_tested_symbols.csv"))
    csv(data.frame(ENTREZID=universe),file.path(base,"background_ENTREZID.csv"))
    for(direction in c("UP","DOWN")) {
      selected_symbols <- intersect(de$gene[de$direction==direction],tested)
      selected_ids <- intersect(ids(selected_symbols),universe)
      direction_dir <- file.path(base,direction); dir.create(direction_dir,recursive=TRUE)
      csv(data.frame(gene=selected_symbols,ENTREZID=mapping$ENTREZID[match(selected_symbols,mapping$SYMBOL)]),
          file.path(direction_dir,"input_gene_mapping.csv"))
      for(database in databases) {
        out <- file.path(direction_dir,database); dir.create(out)
        cat("\nORA | ",ct," | ",cmp," | ",direction," | ",database,"\n",sep="")
        status <- "Completed"; err <- ""; enrichment <- NULL
        tab <- data.frame(ID=character(),Description=character(),pvalue=numeric(),p.adjust=numeric())
        if(!length(universe)) {
          status <- "No_mapped_background"
        } else if(length(selected_ids)<MIN_ORA_GENES) {
          status <- "Too_few_mapped_selected_genes"
        } else {
          enrichment <- tryCatch({
            if(database=="KEGG") {
              clusterProfiler::enrichKEGG(gene=selected_ids,universe=universe,
                                          organism="mmu",keyType="ncbi-geneid",pAdjustMethod="BH",pvalueCutoff=1,qvalueCutoff=1,
                                          minGSSize=MIN_GENESET_SIZE,maxGSSize=MAX_GENESET_SIZE)
            } else {
              clusterProfiler::enrichGO(gene=selected_ids,universe=universe,OrgDb=OrgDb,
                                        keyType="ENTREZID",ont=sub("GO_","",database),readable=TRUE,
                                        pAdjustMethod="BH",pvalueCutoff=1,qvalueCutoff=1,
                                        minGSSize=MIN_GENESET_SIZE,maxGSSize=MAX_GENESET_SIZE)
            }
          },error=function(e) {status <<- "ERROR"; err <<- conditionMessage(e); NULL})
          if(!is.null(enrichment)) {
            saveRDS(enrichment,file.path(out,"enrichment_object.rds"))
            returned <- as.data.frame(enrichment)
            if(nrow(returned)) tab <- returned
          }
          if(status=="Completed" && !nrow(tab)) status <- "No_terms_returned"
        }
        sig <- tab[!is.na(tab$p.adjust) & tab$p.adjust<ORA_FDR,,drop=FALSE]
        csv(tab,file.path(out,"all_returned_terms.csv"))
        csv(sig,file.path(out,"significant_terms.csv"))
        if(status=="Completed" && !nrow(sig)) status <- "No_significant_terms"
        plot_error <- ""
        if(nrow(sig)) {
          plot_error <- tryCatch({
            top <- head(sig[order(sig$p.adjust),,drop=FALSE],15)
            top$label <- make.unique(as.character(top$Description))
            top$label <- factor(top$label,levels=rev(top$label))
            top$score <- -log10(pmax(top$p.adjust,.Machine$double.xmin))
            p <- ggplot2::ggplot(top,ggplot2::aes(label,score))+
              ggplot2::geom_col(fill=if(direction=="UP") "#C64545" else "#4682B4")+
              ggplot2::coord_flip()+ggplot2::theme_classic(base_size=11)+
              ggplot2::scale_x_discrete(labels=function(x) vapply(x,function(y) paste(strwrap(y,65),collapse="\n"),character(1)))+
              ggplot2::labs(title=paste("LHA",ct,sep=" | "),subtitle=paste(cmp,direction,database,sep=" | "),
                            x=NULL,y="-log10(BH-adjusted ORA P value)")
            ggplot2::ggsave(file.path(out,"top_significant_terms.pdf"),p,width=12,height=9)
            ggplot2::ggsave(file.path(out,"top_significant_terms.png"),p,width=12,height=9,dpi=300)
            ""
          },error=function(e) conditionMessage(e))
        }
        writeLines(c(paste("Status:",status),paste("Error:",err),paste("Plot error:",plot_error),
                     paste("Selected symbols:",length(selected_symbols)),paste("Mapped selected IDs:",length(selected_ids)),
                     paste("Mapped tested background IDs:",length(universe)),paste("Significant terms:",nrow(sig)),
                     "The database further restricts this background to annotated genes."),file.path(out,"status.txt"))
        key <- paste(row$folder,cmp,direction,database,sep="__")
        ora_summary[[key]] <- data.frame(celltype=ct,comparison=cmp,direction=direction,database=database,
                                         selected_symbols=length(selected_symbols),mapped_selected=length(selected_ids),mapped_background=length(universe),
                                         significant_terms=nrow(sig),status=status,error_message=err,plot_error=plot_error)
        csv(do.call(rbind,ora_summary),file.path(run,"Summaries","ORA_summary_all_celltypes.csv"))
      }
    }
    status_file(file.path(base,"status.txt"),"ORA_jobs_finished","Inspect database-specific status files for errors/skips.")
  }
  if(!length(ora_summary)) csv(data.frame(status="No_completed_DGE_contrasts"),
                               file.path(run,"Summaries","ORA_summary_all_celltypes.csv"))
  
  # 07 FINAL DOCUMENTATION ----------------------------------------------------
  saveRDS(signature,file.path(run,"Summaries","input_provenance.rds"))
  csv(comparisons,file.path(run,"Summaries","comparisons.csv"))
  writeLines(c(
    "LHA bins assigned using unions of approved polygons within each mouse.",
    "Bins shared by two polygons are counted only once. Boundary bin centers are included.",
    "All nonmissing cell_type_detailed labels in selected LHA bins are considered.",
    "These labels are inherited annotations, not independently validated regional identities.",
    "Exploratory pooled spatial-bin Wilcoxon DGE; positive FC is higher in group1.",
    "No downsampling. LogNormalize scale.factor=10000. logfc.threshold=0 during testing.",
    "Animal replication, capture-area effects, and spatial dependence are NOT modeled.",
    "Two contributing mice are an eligibility rule, NOT an animal-level statistical model.",
    "Treatment/capture-area confounding in this study is not resolved by these tests.",
    "DGE BH adjustment is separate within each cell type/comparison; Seurat p_val_adj is retained separately.",
    "ORA uses UP/DOWN sets separately and the mapped tested genes as the supplied background.",
    "Each ORA database further restricts the background to its annotated genes.",
    "Ambiguous one-symbol-to-multiple-Entrez mappings are excluded; Entrez IDs are deduplicated.",
    "ORA BH corrections are separate by cell type, comparison, direction and database.",
    "No global correction across cell types/contrasts/databases is applied.",
    "No significant ORA terms means no pathway plot; it is not an error.",
    "UP/DOWN enrichment does not demonstrate pathway activation or inhibition.",
    "This run includes GO BP/CC/MF and optional KEGG; it does not include Reactome.",
    "KEGG requires network access; errors are logged and other jobs continue.",
    "DHT-only mice are included in regional QC/counts but not the two selected contrasts.",
    paste("MIN_BINS_PER_GROUP:",MIN_BINS_PER_GROUP),paste("MIN_MICE_PER_GROUP:",MIN_MICE_PER_GROUP),
    paste("MIN_PCT:",MIN_PCT),paste("DEG_FDR:",DEG_FDR),paste("DEG_LOG2FC:",DEG_LOG2FC),
    paste("ORA_FDR:",ORA_FDR),paste("MIN_ORA_GENES:",MIN_ORA_GENES),
    paste("GENESET_SIZE:",MIN_GENESET_SIZE,"to",MAX_GENESET_SIZE)),
    file.path(run,"Summaries","analysis_settings.txt"))
  capture.output(sessionInfo(),file=file.path(run,"Summaries","sessionInfo.txt"))
  cat("\nDGE SUMMARY\n"); print(dge_table,row.names=FALSE)
  cat("\nFinished. Inspect summary/status files for errors and skips.\nResults:\n",run,
      "\nLHA-only expression cache:\n",cache_file,"\n",sep="")
})


#Plotting A
# ============================================================
# PLOTTING A1 — CORRECTED COMPLETE SCRIPT
#
# Outputs:
#   01. Pooled cell-type composition
#   02. Pooled neuronal composition
#   03. Cell-type composition per mouse
#   04. Neuronal composition per mouse
#   05. Subtype counts per mouse
#   06. All-celltype waterfall marker dotplots
#   07. Neuronal waterfall marker dotplots
#
# Figures: PDF and PNG
# Tables: CSV
#
# Marker dotplots pool spatial bins within each condition.
# Per-mouse plots retain individual mouse identity.
#
# No normalization, clustering, annotation changes, or DE tests.
# ============================================================

local({
  
  # ==========================================================
  # 01. CONFIGURATION
  # ==========================================================
  
  options(
    repos = c(CRAN = "https://cloud.r-project.org"),
    timeout = 1800
  )
  
  input_file <- paste0(
    "F:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/objects/",
    "merged_filt_KNDy_reclassified.qs2"
  )
  
  output_parent <- paste0(
    "C:/Users/m.qadir/UF Dropbox/Fahd Qadir/",
    "QLab_unrestrcited/Qlab shared to FMJlab/",
    "Spatial DHT_E2 PCOS Jaime Project/NatCom_Sumbission"
  )
  
  object_name <- "merged_filt_KNDy_reclassified"
  
  celltype_col  <- "cell_type_KNDy_like"
  treatment_col <- "treatment"
  mouse_col     <- "mouse_id"
  assay_name    <- "RNA"
  
  treatment_order <- c("ctrl", "E2", "DHT", "DHT+E2")
  
  # NULL = plot all available conditions.
  # Alternatively: "ctrl", "E2", "DHT", or "DHT+E2".
  condition_to_plot <- NULL
  
  reuse_loaded_object <- TRUE
  cache_loaded_object <- TRUE
  
  # Gene-scaled expression color clipping limit.
  z_limit <- 2
  
  # ==========================================================
  # 02. PACKAGES
  # ==========================================================
  
  required_packages <- c(
    "SeuratObject", "qs2", "Matrix",
    "ggplot2", "dplyr", "tidyr"
  )
  
  missing_packages <- required_packages[
    !vapply(
      required_packages,
      requireNamespace,
      logical(1),
      quietly = TRUE
    )
  ]
  
  if (length(missing_packages)) {
    install.packages(missing_packages)
  }
  
  suppressPackageStartupMessages({
    library(SeuratObject)
    library(Matrix)
    library(ggplot2)
    library(dplyr)
    library(tidyr)
  })
  
  # ==========================================================
  # 03. OUTPUT FOLDERS
  # ==========================================================
  
  dir.create(
    output_parent,
    recursive = TRUE,
    showWarnings = FALSE
  )
  
  if (!dir.exists(output_parent)) {
    stop("Cannot access output parent directory.")
  }
  
  run_dir <- file.path(
    output_parent,
    paste0(
      "A1_Composition_Waterfall_",
      format(Sys.time(), "%Y%m%d_%H%M%S")
    )
  )
  
  if (dir.exists(run_dir)) {
    stop("Output folder exists. Wait one second and rerun.")
  }
  
  if (!dir.create(run_dir, recursive = TRUE)) {
    stop("Cannot create output folder.")
  }
  
  plots_dir <- file.path(run_dir, "Plots")
  tables_dir <- file.path(run_dir, "Tables")
  
  dir.create(plots_dir)
  dir.create(tables_dir)
  
  message("\nOUTPUT DIRECTORY:\n", run_dir, "\n")
  
  write_table <- function(x, filename) {
    write.csv(
      as.data.frame(x),
      file.path(tables_dir, filename),
      row.names = FALSE,
      na = ""
    )
  }
  
  save_plot <- function(p, name, width = 12, height = 8) {
    
    for (extension in c("pdf", "png")) {
      ggplot2::ggsave(
        filename = file.path(
          plots_dir,
          paste0(name, ".", extension)
        ),
        plot = p,
        width = width,
        height = height,
        units = "in",
        dpi = 300,
        bg = "white",
        limitsize = FALSE
      )
    }
  }
  
  # ==========================================================
  # 04. LOAD OR REUSE OBJECT
  # ==========================================================
  
  if (
    reuse_loaded_object &&
    exists(object_name, envir = .GlobalEnv, inherits = FALSE)
  ) {
    
    message("Reusing loaded object: ", object_name)
    
    obj <- get(
      object_name,
      envir = .GlobalEnv,
      inherits = FALSE
    )
    
    input_used <- paste(
      "Global environment object:",
      object_name
    )
    
  } else {
    
    if (!file.exists(input_file)) {
      stop("Object file not found: ", input_file)
    }
    
    message("Loading object: ", input_file)
    
    obj <- qs2::qs_read(input_file)
    input_used <- input_file
  }
  
  if (!inherits(obj, "Seurat")) {
    stop("The loaded object is not a Seurat object.")
  }
  
  if (cache_loaded_object) {
    assign(
      object_name,
      obj,
      envir = .GlobalEnv
    )
  }
  
  if (!assay_name %in% SeuratObject::Assays(obj)) {
    stop("Requested assay not found: ", assay_name)
  }
  
  md <- obj[[]]
  
  required_metadata <- c(
    celltype_col, treatment_col, mouse_col
  )
  
  absent_metadata <- setdiff(
    required_metadata,
    names(md)
  )
  
  if (length(absent_metadata)) {
    
    writeLines(
      names(md),
      file.path(run_dir, "Available_metadata_columns.txt")
    )
    
    stop(
      "Missing metadata columns: ",
      paste(absent_metadata, collapse = ", ")
    )
  }
  
  # ==========================================================
  # 05. COLORS AND MARKER BLOCKS
  #
  # List order controls:
  #   - Rows from top to bottom
  #   - Marker blocks from left to right
  #
  # Exact existing KNDy-like annotation retained.
  # ==========================================================
  
  nature_colors <- c(
    "AGRP+ Neurons (ARC)"              = "#8B4513",
    "POMC+ Neurons (ARC)"              = "#DC143C",
    "Tac2+/Pdyn+ neurons (KNDy-like)"   = "#000000",
    "Magnocellular Neurons (PVN/SON)"  = "#4169E1",
    "Orexin/MCH Neurons (LHA)"         = "#20B2AA",
    "MCH Neurons (LHA)"                = "#00CED1",
    "Glutamatergic Neurons"            = "#696969",
    "GABAergic Neurons"                = "#2F4F4F",
    "CCK+ Neurons"                     = "#FFD700",
    "Parvalbumin+ Interneurons"        = "#9370DB",
    "Astrocytes"                       = "#FF8C00",
    "Oligodendrocytes"                 = "#9999CC",
    "Oligodendrocyte Precursors"       = "#87CEEB",
    "Microglia"                        = "#5F9EA0",
    "Endothelial Cells"                = "#32CD32",
    "Ependymal Cells"                  = "#6B8E23",
    "Choroid Plexus Epithelial"        = "#8FBC8F"
  )
  
  marker_sets <- list(
    "AGRP+ Neurons (ARC)" =
      c("Agrp", "Npy"),
    
    "POMC+ Neurons (ARC)" =
      c("Pomc", "Cartpt"),
    
    "Tac2+/Pdyn+ neurons (KNDy-like)" =
      c("Kiss1", "Tac2", "Pdyn"),
    
    "Magnocellular Neurons (PVN/SON)" =
      c("Avp", "Oxt"),
    
    "Orexin/MCH Neurons (LHA)" =
      c("Hcrt", "C1ql3"),
    
    "MCH Neurons (LHA)" =
      c("Pmch", "Qrfp"),
    
    "Glutamatergic Neurons" =
      c("Slc17a6", "Slc17a7"),
    
    "GABAergic Neurons" =
      c("Slc32a1", "Gad1", "Gad2"),
    
    "CCK+ Neurons" =
      c("Cck", "Ptpn3", "Ntng1"),
    
    "Parvalbumin+ Interneurons" =
      c("Pvalb", "Six3"),
    
    "Astrocytes" =
      c("Agt", "Gja1", "Aqp4"),
    
    "Oligodendrocytes" =
      c("Mog", "Mal", "Cldn11"),
    
    "Oligodendrocyte Precursors" =
      c("Pdgfra", "Gpr17", "Tnr"),
    
    "Microglia" =
      c("Csf1r", "C1qa", "Hexb"),
    
    "Endothelial Cells" =
      c("Cldn5", "Igfbp7", "Itm2a"),
    
    "Ependymal Cells" =
      c("Tmem212", "Ccdc153"),
    
    "Choroid Plexus Epithelial" =
      c("Slc13a4", "Aldh1a2", "Islr")
  )
  
  short_labels <- setNames(
    c(
      "AGRP", "POMC", "KNDy-like", "Magno",
      "Orexin", "MCH", "Glut", "GABA",
      "CCK", "PVALB", "Astro", "Oligo",
      "OPC", "Micro", "Endo", "Epend", "Choroid"
    ),
    names(marker_sets)
  )
  
  stopifnot(
    identical(
      names(nature_colors),
      names(marker_sets)
    )
  )
  
  # ==========================================================
  # 06. VALIDATE METADATA
  # ==========================================================
  
  meta <- data.frame(
    unit_id = rownames(md),
    treatment = trimws(as.character(md[[treatment_col]])),
    mouse_id = trimws(as.character(md[[mouse_col]])),
    celltype = trimws(as.character(md[[celltype_col]])),
    stringsAsFactors = FALSE
  )
  
  valid_string <- function(x) {
    !is.na(x) & nzchar(x) & !x %in% c("NA", "NaN")
  }
  
  valid_annotation <- (
    valid_string(meta$treatment) &
      valid_string(meta$celltype)
  )
  
  write_table(
    data.frame(
      Total_units = nrow(meta),
      Included_annotation_units = sum(valid_annotation),
      Excluded_missing_annotations = sum(!valid_annotation),
      Included_units_missing_mouse_id = sum(
        valid_annotation & !valid_string(meta$mouse_id)
      )
    ),
    "Metadata_QC.csv"
  )
  
  meta <- meta[valid_annotation, , drop = FALSE]
  
  if (!nrow(meta)) {
    stop("No units have complete treatment and cell-type annotations.")
  }
  
  if (any(!valid_string(meta$mouse_id))) {
    stop(
      "Some annotated units have missing mouse IDs. ",
      "Resolve these before generating per-mouse summaries."
    )
  }
  
  if (anyDuplicated(meta$unit_id)) {
    stop("Duplicate spatial-bin identifiers found.")
  }
  
  unknown_treatments <- setdiff(
    unique(meta$treatment),
    treatment_order
  )
  
  if (length(unknown_treatments)) {
    stop(
      "Unexpected treatment labels:\n",
      paste(unknown_treatments, collapse = "\n")
    )
  }
  
  unknown_celltypes <- setdiff(
    unique(meta$celltype),
    names(marker_sets)
  )
  
  if (length(unknown_celltypes)) {
    
    write_table(
      data.frame(Celltype = unknown_celltypes),
      "Unrecognized_celltype_labels.csv"
    )
    
    stop(
      "These metadata labels are absent from marker_sets:\n",
      paste(
        sprintf('  "%s"', unknown_celltypes),
        collapse = "\n"
      ),
      "\nDiagnostic file: ",
      file.path(
        tables_dir,
        "Unrecognized_celltype_labels.csv"
      ),
      call. = FALSE
    )
  }
  
  mouse_info <- meta %>%
    distinct(mouse_id, treatment)
  
  if (anyDuplicated(mouse_info$mouse_id)) {
    stop(
      "At least one mouse_id maps to multiple treatments. ",
      "Verify globally unique animal IDs."
    )
  }
  
  celltype_order <- names(marker_sets)[
    names(marker_sets) %in% unique(meta$celltype)
  ]
  
  neuron_order <- celltype_order[
    grepl(
      "neuron|interneuron",
      celltype_order,
      ignore.case = TRUE
    )
  ]
  
  present_conditions <- treatment_order[
    treatment_order %in% unique(meta$treatment)
  ]
  
  if (is.null(condition_to_plot)) {
    
    conditions_to_plot <- present_conditions
    
  } else {
    
    if (
      length(condition_to_plot) != 1L ||
      is.na(condition_to_plot) ||
      !condition_to_plot %in% present_conditions
    ) {
      stop(
        "condition_to_plot must be NULL or one observed condition."
      )
    }
    
    conditions_to_plot <- condition_to_plot
  }
  
  meta <- meta %>%
    mutate(
      treatment = factor(
        treatment,
        levels = present_conditions
      ),
      celltype = factor(
        celltype,
        levels = celltype_order
      )
    )
  
  mouse_info <- mouse_info %>%
    mutate(
      treatment = factor(
        treatment,
        levels = present_conditions
      )
    ) %>%
    arrange(treatment, mouse_id)
  
  write_table(
    mouse_info,
    "Animal_treatment_mapping.csv"
  )
  
  write_table(
    data.frame(
      celltype = celltype_order,
      short_label = unname(short_labels[celltype_order]),
      color = unname(nature_colors[celltype_order])
    ),
    "Celltype_display_order_and_colors.csv"
  )
  
  # ==========================================================
  # 07. COMPOSITION TABLES
  #
  # All tables include every available condition.
  # Zero-count mouse-by-subtype combinations are retained.
  # ==========================================================
  
  observed <- meta %>%
    count(treatment, celltype, name = "n_units") %>%
    mutate(
      treatment = as.character(treatment),
      celltype = as.character(celltype)
    )
  
  composition <- tidyr::expand_grid(
    treatment = present_conditions,
    celltype = celltype_order
  ) %>%
    left_join(
      observed,
      by = c("treatment", "celltype")
    ) %>%
    mutate(
      n_units = replace_na(n_units, 0L),
      treatment = factor(
        treatment,
        levels = present_conditions
      ),
      celltype = factor(
        celltype,
        levels = celltype_order
      )
    ) %>%
    group_by(treatment) %>%
    mutate(
      total_units = sum(n_units),
      proportion = n_units / total_units,
      percent = 100 * proportion
    ) %>%
    ungroup()
  
  neuronal_composition <- composition %>%
    filter(celltype %in% neuron_order) %>%
    group_by(treatment) %>%
    mutate(
      total_units = sum(n_units),
      proportion = ifelse(
        total_units > 0,
        n_units / total_units,
        NA_real_
      ),
      percent = 100 * proportion
    ) %>%
    ungroup()
  
  mouse_observed <- meta %>%
    count(mouse_id, celltype, name = "n_units") %>%
    mutate(
      celltype = as.character(celltype)
    )
  
  mouse_counts <- tidyr::expand_grid(
    mouse_id = mouse_info$mouse_id,
    celltype = celltype_order
  ) %>%
    left_join(
      mouse_observed,
      by = c("mouse_id", "celltype")
    ) %>%
    mutate(
      n_units = replace_na(n_units, 0L)
    ) %>%
    left_join(
      mouse_info,
      by = "mouse_id"
    ) %>%
    group_by(mouse_id) %>%
    mutate(
      total_units = sum(n_units),
      proportion = n_units / total_units,
      percent = 100 * proportion
    ) %>%
    ungroup() %>%
    mutate(
      mouse_id = factor(
        mouse_id,
        levels = mouse_info$mouse_id
      ),
      celltype = factor(
        celltype,
        levels = celltype_order
      )
    )
  
  mouse_neurons <- mouse_counts %>%
    filter(celltype %in% neuron_order) %>%
    group_by(mouse_id) %>%
    mutate(
      total_units = sum(n_units),
      proportion = ifelse(
        total_units > 0,
        n_units / total_units,
        NA_real_
      ),
      percent = 100 * proportion
    ) %>%
    ungroup()
  
  representation <- mouse_counts %>%
    group_by(treatment, celltype) %>%
    summarise(
      n_animals_in_condition = n_distinct(mouse_id),
      n_animals_with_subtype = sum(n_units > 0),
      total_units = sum(n_units),
      minimum_per_animal = min(n_units),
      median_per_animal = median(n_units),
      maximum_per_animal = max(n_units),
      .groups = "drop"
    )
  
  write_table(
    composition,
    "Celltype_composition_by_condition.csv"
  )
  
  write_table(
    neuronal_composition,
    "Neuronal_composition_by_condition.csv"
  )
  
  write_table(
    mouse_counts,
    "Celltype_counts_proportions_per_mouse.csv"
  )
  
  write_table(
    mouse_neurons,
    "Neuronal_counts_proportions_per_mouse.csv"
  )
  
  write_table(
    representation,
    "Subtype_representation_by_condition.csv"
  )
  
  # ==========================================================
  # 08. COMPOSITION PLOTS
  # ==========================================================
  
  base_theme <- theme_bw(base_size = 11) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      strip.background = element_rect(
        fill = "grey95"
      ),
      plot.title = element_text(
        face = "bold"
      ),
      legend.text = element_text(
        size = 8
      )
    )
  
  plot_composition <- function(
    df,
    x_column,
    title,
    filename,
    subtitle
  ) {
    
    dat <- df %>%
      filter(
        treatment %in% conditions_to_plot
      )
    
    if (!nrow(dat)) {
      return(invisible(NULL))
    }
    
    p <- ggplot(
      dat,
      aes(
        x = .data[[x_column]],
        y = proportion,
        fill = celltype
      )
    ) +
      geom_col(
        width = 0.78,
        color = "white",
        linewidth = 0.1,
        na.rm = TRUE
      ) +
      scale_fill_manual(
        values = nature_colors,
        name = "Cell type"
      ) +
      scale_y_continuous(
        labels = function(x) {
          paste0(round(100 * x), "%")
        },
        breaks = seq(0, 1, 0.25),
        expand = expansion(mult = c(0, 0))
      ) +
      coord_cartesian(
        ylim = c(0, 1)
      ) +
      labs(
        x = if (x_column == "mouse_id") "Mouse" else NULL,
        y = "Proportion of spatial bins",
        title = title,
        subtitle = subtitle
      ) +
      base_theme
    
    if (x_column == "mouse_id") {
      
      p <- p +
        facet_grid(
          . ~ treatment,
          scales = "free_x",
          space = "free_x"
        ) +
        theme(
          axis.text.x = element_text(
            angle = 45,
            hjust = 1
          )
        )
    }
    
    save_plot(
      p,
      filename,
      width = 13,
      height = 7.5
    )
  }
  
  plot_composition(
    composition,
    "treatment",
    "Cell-type composition by condition",
    "01_All_celltypes_pooled_composition",
    "Bins pooled across contributing mice within each condition"
  )
  
  if (length(neuron_order)) {
    
    plot_composition(
      neuronal_composition,
      "treatment",
      "Neuronal-subtype composition by condition",
      "02_Neuronal_pooled_composition",
      "Denominator: annotated neuronal bins within each condition"
    )
  }
  
  plot_composition(
    mouse_counts,
    "mouse_id",
    "Cell-type composition across individual mice",
    "03_All_celltypes_per_mouse_composition",
    "Each bar represents one mouse"
  )
  
  if (length(neuron_order)) {
    
    plot_composition(
      mouse_neurons,
      "mouse_id",
      "Neuronal-subtype composition across individual mice",
      "04_Neuronal_per_mouse_composition",
      "Denominator: annotated neuronal bins within each mouse"
    )
  }
  
  # ==========================================================
  # 09. SUBTYPE COUNTS PER MOUSE
  # ==========================================================
  
  count_data <- mouse_counts %>%
    filter(
      treatment %in% conditions_to_plot
    )
  
  p_counts <- ggplot(
    count_data,
    aes(
      x = mouse_id,
      y = celltype
    )
  ) +
    geom_point(
      data = filter(count_data, n_units == 0),
      shape = 1,
      size = 1.5,
      color = "grey70"
    ) +
    geom_point(
      data = filter(count_data, n_units > 0),
      aes(
        size = n_units,
        color = celltype
      )
    ) +
    facet_grid(
      . ~ treatment,
      scales = "free_x",
      space = "free_x"
    ) +
    scale_color_manual(
      values = nature_colors
    ) +
    scale_size_area(
      max_size = 11,
      name = "Spatial bins"
    ) +
    scale_y_discrete(
      limits = rev(celltype_order),
      labels = function(x) {
        unname(short_labels[x])
      }
    ) +
    guides(
      color = "none"
    ) +
    labs(
      x = "Mouse",
      y = NULL,
      title = "Subtype representation across individual mice",
      subtitle = "Empty outlines indicate zero recovered bins"
    ) +
    base_theme +
    theme(
      axis.text.x = element_text(
        angle = 45,
        hjust = 1
      )
    )
  
  save_plot(
    p_counts,
    "05_Subtype_counts_per_mouse",
    width = 12,
    height = 9
  )
  
  # ==========================================================
  # 10. MARKER AVAILABILITY AND DATA-LAYER SELECTION
  #
  # Important fix:
  #   Get all layer names first.
  #   Then filter names explicitly with grepl().
  #
  # Works with the RNA Assay class shown in your diagnostic.
  # ==========================================================
  
  marker_map <- bind_rows(
    lapply(celltype_order, function(ct) {
      
      data.frame(
        Signature_celltype = ct,
        Signature = unname(short_labels[ct]),
        Gene = marker_sets[[ct]],
        stringsAsFactors = FALSE
      )
    })
  )
  
  if (anyDuplicated(marker_map$Gene)) {
    stop(
      "Each gene must belong to only one display block."
    )
  }
  
  marker_map$Present_in_assay <- (
    marker_map$Gene %in% rownames(obj[[assay_name]])
  )
  
  write_table(
    marker_map,
    "Marker_blocks_and_availability.csv"
  )
  
  missing_markers <- marker_map$Gene[
    !marker_map$Present_in_assay
  ]
  
  if (length(missing_markers)) {
    
    message(
      "Markers absent from the assay and omitted: ",
      paste(missing_markers, collapse = ", ")
    )
  }
  
  marker_map <- marker_map %>%
    filter(
      Present_in_assay
    )
  
  markers <- marker_map$Gene
  
  if (!length(markers)) {
    stop(
      "No requested markers found. ",
      "Composition outputs are already saved."
    )
  }
  
  all_layers <- SeuratObject::Layers(
    obj[[assay_name]],
    search = NA
  )
  
  data_layers <- all_layers[
    grepl(
      pattern = "^data($|\\.)",
      x = all_layers
    )
  ]
  
  write_table(
    data.frame(
      Assay = assay_name,
      Layer = all_layers,
      Selected_for_expression = all_layers %in% data_layers
    ),
    "Assay_layer_selection.csv"
  )
  
  if (!length(data_layers)) {
    
    stop(
      "No data layer found in assay: ",
      assay_name,
      "\nAvailable layers: ",
      paste(all_layers, collapse = ", "),
      "\nComposition outputs are already saved."
    )
  }
  
  message(
    "\nExpression assay: ",
    assay_name,
    "\nSelected data layer(s): ",
    paste(data_layers, collapse = ", "),
    "\n"
  )
  
  # ==========================================================
  # 11. SUMMARIZE MARKER EXPRESSION
  #
  # Assumes existing data contain natural-log-normalized RNA.
  #
  # Dot size:
  #   Percentage of bins with expression > 0.
  #
  # Absolute color:
  #   log1p(mean(expm1(expression))).
  #
  # Bins are pooled within celltype x condition.
  # No full-assay dense conversion or JoinLayers.
  # ==========================================================
  
  group_info <- meta %>%
    distinct(
      celltype,
      treatment
    ) %>%
    arrange(
      celltype,
      treatment
    )
  
  group_levels <- paste(
    group_info$celltype,
    group_info$treatment,
    sep = "|||"
  )
  
  group_index <- match(
    paste(
      meta$celltype,
      meta$treatment,
      sep = "|||"
    ),
    group_levels
  )
  
  sum_expression <- matrix(
    0,
    nrow = length(markers),
    ncol = nrow(group_info),
    dimnames = list(
      markers,
      group_levels
    )
  )
  
  sum_detected <- sum_expression
  n_by_group <- numeric(nrow(group_info))
  seen_units <- logical(nrow(meta))
  
  for (layer_name in data_layers) {
    
    message(
      "Processing marker layer: ",
      layer_name
    )
    
    # Read only the requested marker rows.
    x <- SeuratObject::LayerData(
      obj,
      assay = assay_name,
      layer = layer_name,
      features = markers
    )
    
    absent_in_layer <- setdiff(
      markers,
      rownames(x)
    )
    
    if (length(absent_in_layer)) {
      
      stop(
        "Markers missing from selected layer ",
        layer_name,
        ":\n",
        paste(absent_in_layer, collapse = ", "),
        "\nComposition outputs are saved."
      )
    }
    
    idx <- match(
      colnames(x),
      meta$unit_id
    )
    
    use <- which(
      !is.na(idx)
    )
    
    if (!length(use)) {
      next
    }
    
    idx <- idx[use]
    
    if (
      anyDuplicated(idx) ||
      any(seen_units[idx])
    ) {
      stop(
        "Duplicate or overlapping bins in selected data layers."
      )
    }
    
    seen_units[idx] <- TRUE
    
    x <- x[
      markers,
      use,
      drop = FALSE
    ]
    
    if (!inherits(x, "dgCMatrix")) {
      x <- methods::as(
        x,
        "dgCMatrix"
      )
    }
    
    if (
      any(!is.finite(x@x)) ||
      any(x@x < 0)
    ) {
      stop(
        "Expected finite, nonnegative log-normalized expression."
      )
    }
    
    membership <- Matrix::sparseMatrix(
      i = seq_along(idx),
      j = group_index[idx],
      x = 1,
      dims = c(
        length(idx),
        nrow(group_info)
      )
    )
    
    detected <- x
    detected@x <- as.numeric(
      detected@x > 0
    )
    
    linear_expression <- x
    linear_expression@x <- expm1(
      linear_expression@x
    )
    
    if (
      any(!is.finite(linear_expression@x))
    ) {
      stop(
        "Nonfinite values after expm1. ",
        "Check the normalization of the data layer."
      )
    }
    
    sum_expression <- sum_expression +
      as.matrix(
        linear_expression %*% membership
      )
    
    sum_detected <- sum_detected +
      as.matrix(
        detected %*% membership
      )
    
    n_by_group <- n_by_group +
      tabulate(
        group_index[idx],
        nbins = nrow(group_info)
      )
    
    rm(
      x,
      detected,
      linear_expression,
      membership
    )
  }
  
  if (!all(seen_units)) {
    
    write_table(
      meta[
        !seen_units,
        ,
        drop = FALSE
      ],
      "Bins_missing_from_normalized_layers.csv"
    )
    
    stop(
      "Some annotated bins are absent from the selected data layers. ",
      "Diagnostic CSV and composition outputs are saved."
    )
  }
  
  if (any(n_by_group == 0)) {
    stop(
      "An observed expression group unexpectedly has zero bins."
    )
  }
  
  mean_expression <- sweep(
    sum_expression,
    2,
    n_by_group,
    "/"
  )
  
  percent_detected <- 100 * sweep(
    sum_detected,
    2,
    n_by_group,
    "/"
  )
  
  expression_table <- data.frame(
    Gene = rep(
      markers,
      times = nrow(group_info)
    ),
    celltype = rep(
      as.character(group_info$celltype),
      each = length(markers)
    ),
    treatment = rep(
      as.character(group_info$treatment),
      each = length(markers)
    ),
    Mean_linear_normalized_expression =
      as.vector(mean_expression),
    Percent_detected =
      as.vector(percent_detected),
    n_units = rep(
      n_by_group,
      each = length(markers)
    ),
    stringsAsFactors = FALSE
  ) %>%
    mutate(
      Log1p_mean_expression = log1p(
        Mean_linear_normalized_expression
      )
    ) %>%
    left_join(
      marker_map %>%
        select(
          Gene,
          Signature_celltype,
          Signature
        ),
      by = "Gene"
    )
  
  # Shared per-gene scaling across all observed
  # celltype-condition groups, not separately per condition.
  expression_table <- expression_table %>%
    group_by(Gene) %>%
    mutate(
      Gene_scaled_expression = {
        
        values <- Log1p_mean_expression
        spread <- sd(values)
        
        if (
          !is.finite(spread) ||
          spread == 0
        ) {
          rep(0, length(values))
        } else {
          (values - mean(values)) / spread
        }
      }
    ) %>%
    ungroup() %>%
    mutate(
      Gene_scaled_expression_clipped = pmax(
        -z_limit,
        pmin(
          z_limit,
          Gene_scaled_expression
        )
      )
    )
  
  write_table(
    expression_table,
    "Marker_expression_by_celltype_and_condition.csv"
  )
  
  # ==========================================================
  # 12. WATERFALL-ORDERED DOTPLOTS
  #
  # One continuous gene axis with marker-block separators.
  # Rows and marker blocks follow the same predefined order.
  #
  # Off-diagonal expression is retained.
  # Ordering does not force marker specificity.
  # ==========================================================
  
  plot_waterfall <- function(
    row_order,
    prefix,
    title
  ) {
    
    map <- marker_map %>%
      filter(
        Signature_celltype %in% row_order
      ) %>%
      mutate(
        block_order = match(
          Signature_celltype,
          row_order
        )
      ) %>%
      arrange(
        block_order
      )
    
    gene_order <- as.character(
      map$Gene
    )
    
    if (!length(gene_order)) {
      return(invisible(NULL))
    }
    
    block_sizes <- map %>%
      count(
        block_order,
        Signature,
        name = "n_genes"
      ) %>%
      arrange(
        block_order
      )
    
    boundaries <- head(
      cumsum(block_sizes$n_genes),
      -1
    ) + 0.5
    
    plot_data <- expression_table %>%
      filter(
        celltype %in% row_order,
        Gene %in% gene_order
      ) %>%
      mutate(
        Gene = factor(
          Gene,
          levels = gene_order
        ),
        celltype = factor(
          celltype,
          levels = rev(row_order)
        )
      )
    
    absolute_max <- max(
      plot_data$Log1p_mean_expression,
      na.rm = TRUE
    )
    
    if (
      !is.finite(absolute_max) ||
      absolute_max <= 0
    ) {
      absolute_max <- 1
    }
    
    make_plot <- function(
    selected_conditions,
    scaled = TRUE
    ) {
      
      dat <- plot_data %>%
        filter(
          treatment %in% selected_conditions
        ) %>%
        mutate(
          treatment = factor(
            treatment,
            levels = selected_conditions
          )
        )
      
      p <- ggplot(
        dat,
        aes(
          x = Gene,
          y = celltype
        )
      ) +
        facet_grid(
          treatment ~ .,
          drop = FALSE
        ) +
        scale_x_discrete(
          limits = gene_order,
          drop = FALSE
        ) +
        scale_y_discrete(
          limits = rev(row_order),
          labels = function(x) {
            unname(short_labels[x])
          },
          drop = FALSE
        ) +
        scale_size_area(
          max_size = 5,
          limits = c(0, 100),
          breaks = c(25, 50, 75, 100),
          name = "Detected (%)"
        ) +
        labs(
          x = NULL,
          y = NULL,
          title = title,
          subtitle = paste(
            "Bins pooled within condition;",
            "marker blocks follow cell-type row order"
          )
        ) +
        theme_bw(
          base_size = 10
        ) +
        theme(
          panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.major.y = element_line(
            color = "grey92",
            linewidth = 0.25
          ),
          panel.border = element_rect(
            color = "grey65",
            linewidth = 0.4
          ),
          panel.spacing.y = grid::unit(
            0.65,
            "lines"
          ),
          axis.ticks = element_blank(),
          axis.text.x = element_text(
            angle = 90,
            hjust = 1,
            vjust = 0.5,
            face = "italic",
            size = 9,
            color = "black"
          ),
          axis.text.y = element_text(
            size = 9,
            color = "black"
          ),
          strip.background = element_rect(
            fill = "grey96",
            color = "grey75"
          ),
          strip.text.y = element_text(
            size = 10,
            face = "bold"
          ),
          legend.position = "right",
          legend.box = "vertical",
          plot.title = element_text(
            face = "bold",
            size = 13
          ),
          plot.subtitle = element_text(
            size = 9
          )
        )
      
      if (length(boundaries)) {
        
        p <- p +
          geom_vline(
            xintercept = boundaries,
            color = "grey80",
            linewidth = 0.35
          )
      }
      
      if (scaled) {
        
        p <- p +
          geom_point(
            aes(
              size = Percent_detected,
              color = Gene_scaled_expression_clipped
            ),
            na.rm = TRUE
          ) +
          scale_color_gradient2(
            low = "#4575B4",
            mid = "#F2F2F2",
            high = "#B2182B",
            midpoint = 0,
            limits = c(
              -z_limit,
              z_limit
            ),
            name = "Gene-scaled\nexpression"
          )
        
      } else {
        
        p <- p +
          geom_point(
            aes(
              size = Percent_detected,
              color = Log1p_mean_expression
            ),
            na.rm = TRUE
          ) +
          scale_color_gradient(
            low = "#EEEEEE",
            high = "#B2182B",
            limits = c(
              0,
              absolute_max
            ),
            name = "log1p(mean\nexpression)"
          )
      }
      
      p
    }
    
    plot_width <- max(
      10,
      0.28 * length(gene_order) + 3
    )
    
    # Separate figure for each selected condition.
    for (condition in conditions_to_plot) {
      
      safe_condition <- gsub(
        "[^A-Za-z0-9_-]",
        "_",
        condition
      )
      
      for (scaled in c(TRUE, FALSE)) {
        
        suffix <- if (scaled) {
          "gene_scaled"
        } else {
          "absolute_expression"
        }
        
        save_plot(
          make_plot(
            selected_conditions = condition,
            scaled = scaled
          ),
          paste0(
            prefix,
            "_",
            safe_condition,
            "_",
            suffix
          ),
          width = plot_width,
          height = max(
            5,
            0.36 * length(row_order) + 2
          )
        )
      }
    }
    
    # Combined figure with conditions stacked vertically.
    if (length(conditions_to_plot) > 1L) {
      
      for (scaled in c(TRUE, FALSE)) {
        
        suffix <- if (scaled) {
          "gene_scaled"
        } else {
          "absolute_expression"
        }
        
        save_plot(
          make_plot(
            selected_conditions = conditions_to_plot,
            scaled = scaled
          ),
          paste0(
            prefix,
            "_combined_",
            suffix
          ),
          width = plot_width,
          height = max(
            8,
            0.30 *
              length(row_order) *
              length(conditions_to_plot) + 3
          )
        )
      }
    }
    
    invisible(NULL)
  }
  
  plot_waterfall(
    row_order = celltype_order,
    prefix = "06_All_celltypes_waterfall",
    title = "Ordered cell-type marker signatures"
  )
  
  if (length(neuron_order)) {
    
    plot_waterfall(
      row_order = neuron_order,
      prefix = "07_Neuronal_waterfall",
      title = "Ordered neuronal-subtype marker signatures"
    )
  }
  
  # ==========================================================
  # 13. SAVE SETTINGS AND SESSION INFORMATION
  # ==========================================================
  
  writeLines(
    capture.output(
      sessionInfo()
    ),
    file.path(
      run_dir,
      "SessionInfo.txt"
    )
  )
  
  writeLines(
    c(
      "A1 composition and waterfall marker visualization",
      "",
      paste("Input used:", input_used),
      paste("Output directory:", run_dir),
      paste("Cell-type column:", celltype_col),
      paste("Treatment column:", treatment_col),
      paste("Animal column:", mouse_col),
      paste("Assay:", assay_name),
      paste(
        "Selected expression layers:",
        paste(data_layers, collapse = ", ")
      ),
      paste(
        "Conditions plotted:",
        paste(conditions_to_plot, collapse = ", ")
      ),
      paste(
        "Markers absent from assay:",
        if (length(missing_markers)) {
          paste(missing_markers, collapse = ", ")
        } else {
          "None"
        }
      ),
      "",
      "Scope: full annotated object; no new ARC polygon filter.",
      "Observations are spatial bins, not segmented cells.",
      "Tables include all available conditions.",
      "Plots include selected conditions only.",
      "Zero-count mouse-by-subtype combinations are retained",
      "for mice represented in included annotated metadata.",
      "",
      "Composition:",
      "Pooled proportions weight mice by included bin counts.",
      "Per-mouse plots retain individual animal identity.",
      "All-celltype denominator: included annotated bins.",
      "Neuronal denominator: included annotated neuronal bins.",
      "",
      "Expression:",
      "Bins pooled within celltype x condition.",
      "Dot size: percentage with expression > 0.",
      "Absolute color: log1p(mean(expm1(RNA data))).",
      "Assumes existing data are natural-log-normalized.",
      "Gene scaling uses all observed celltype-condition groups,",
      "including conditions not selected for plotting.",
      paste("Gene-scaled colors clipped to +/-", z_limit),
      "Absent expression groups are not assigned zero expression.",
      "Missing genes are omitted, not displayed as zero expression.",
      "Marker blocks are display assignments, not exclusivity claims.",
      "Off-diagonal expression is retained.",
      "",
      "No normalization, clustering, or annotation changes.",
      "No DE or differential-abundance testing.",
      "Pooled marker plots are not animal-level expression tests.",
      "Original assay data and metadata were not modified.",
      "The loaded object may be cached in the global environment."
    ),
    file.path(
      run_dir,
      "Analysis_notes.txt"
    )
  )
  
  # ==========================================================
  # 14. COMPLETION SUMMARY
  # ==========================================================
  
  message("\n========================================")
  message("A1 COMPLETE")
  message("========================================")
  
  message(
    "\nOutput folder:\n",
    run_dir
  )
  
  message(
    "\nPlots:\n",
    plots_dir
  )
  
  message(
    "\nTables:\n",
    tables_dir
  )
  
  message(
    "\nIndependent animals represented by condition:"
  )
  
  print(
    mouse_info %>%
      count(
        treatment,
        name = "n_independent_animals"
      )
  )
  
})


# ============================================================
# STANDALONE CELL-TYPE COUNTS
#
# Run this entire block independently.
#
# Outputs:
#   1. Counts per mouse: long and wide formats
#   2. Counts pooled within treatment: long and wide formats
#   3. Between-mouse representation summary
#   4. Animal-to-treatment mapping
#
# Counts represent annotated spatial bins, not segmented cells.
# No expression calculations, normalization, or plotting.
# ============================================================

local({
  
  # ----------------------------------------------------------
  # 01. SETTINGS
  # ----------------------------------------------------------
  
  object_name <- "merged_filt_KNDy_reclassified"
  
  input_file <- paste0(
    "F:/ST_hypo_study/Bioinformatics Core/",
    "visium_analysis_output/objects/",
    "merged_filt_KNDy_reclassified.qs2"
  )
  
  output_parent <- paste0(
    "C:/Users/m.qadir/UF Dropbox/Fahd Qadir/",
    "QLab_unrestrcited/Qlab shared to FMJlab/",
    "Spatial DHT_E2 PCOS Jaime Project/NatCom_Sumbission"
  )
  
  celltype_col  <- "cell_type_KNDy_like"
  treatment_col <- "treatment"
  mouse_col     <- "mouse_id"
  
  treatment_order <- c("ctrl", "E2", "DHT", "DHT+E2")
  
  # ----------------------------------------------------------
  # 02. PACKAGES
  # ----------------------------------------------------------
  
  packages <- c("SeuratObject", "dplyr", "tidyr")
  
  missing_packages <- packages[
    !vapply(
      packages,
      requireNamespace,
      logical(1),
      quietly = TRUE
    )
  ]
  
  if (length(missing_packages)) {
    install.packages(
      missing_packages,
      repos = "https://cloud.r-project.org"
    )
  }
  
  suppressPackageStartupMessages({
    library(dplyr)
    library(tidyr)
  })
  
  # ----------------------------------------------------------
  # 03. LOAD OR REUSE OBJECT
  # ----------------------------------------------------------
  
  if (
    exists(object_name, envir = .GlobalEnv, inherits = FALSE)
  ) {
    
    message("Reusing cached object: ", object_name)
    
    obj <- get(
      object_name,
      envir = .GlobalEnv,
      inherits = FALSE
    )
    
  } else {
    
    if (!file.exists(input_file)) {
      stop("Object file not found: ", input_file)
    }
    
    if (!requireNamespace("qs2", quietly = TRUE)) {
      install.packages(
        "qs2",
        repos = "https://cloud.r-project.org"
      )
    }
    
    message("Loading object: ", input_file)
    
    obj <- qs2::qs_read(input_file)
    
    assign(
      object_name,
      obj,
      envir = .GlobalEnv
    )
  }
  
  if (!inherits(obj, "Seurat")) {
    stop("The selected object is not a Seurat object.")
  }
  
  # ----------------------------------------------------------
  # 04. OUTPUT DIRECTORY
  # ----------------------------------------------------------
  
  dir.create(
    output_parent,
    recursive = TRUE,
    showWarnings = FALSE
  )
  
  output_dir <- file.path(
    output_parent,
    paste0(
      "A1_Celltype_Counts_",
      format(Sys.time(), "%Y%m%d_%H%M%S")
    )
  )
  
  if (dir.exists(output_dir)) {
    stop("Output folder exists. Wait one second and rerun.")
  }
  
  if (!dir.create(output_dir, recursive = TRUE)) {
    stop("Cannot create output directory.")
  }
  
  write_table <- function(x, filename) {
    write.csv(
      as.data.frame(x),
      file.path(output_dir, filename),
      row.names = FALSE,
      na = ""
    )
  }
  
  message("\nSaving tables to:\n", output_dir, "\n")
  
  # ----------------------------------------------------------
  # 05. EXTRACT AND VALIDATE METADATA
  # ----------------------------------------------------------
  
  md <- obj[[]]
  
  required_columns <- c(
    celltype_col,
    treatment_col,
    mouse_col
  )
  
  absent_columns <- setdiff(
    required_columns,
    names(md)
  )
  
  if (length(absent_columns)) {
    stop(
      "Missing metadata columns: ",
      paste(absent_columns, collapse = ", ")
    )
  }
  
  meta <- data.frame(
    Mouse = trimws(as.character(md[[mouse_col]])),
    Treatment = trimws(as.character(md[[treatment_col]])),
    Celltype = trimws(as.character(md[[celltype_col]])),
    stringsAsFactors = FALSE
  )
  
  valid_string <- function(x) {
    !is.na(x) & nzchar(x) & !x %in% c("NA", "NaN")
  }
  
  included <- (
    valid_string(meta$Treatment) &
      valid_string(meta$Celltype)
  )
  
  write_table(
    data.frame(
      Total_bins = nrow(meta),
      Included_annotated_bins = sum(included),
      Excluded_missing_annotation = sum(!included),
      Included_bins_missing_mouse_ID = sum(
        included & !valid_string(meta$Mouse)
      )
    ),
    "00_Metadata_QC.csv"
  )
  
  meta <- meta[included, , drop = FALSE]
  
  if (!nrow(meta)) {
    stop("No bins have complete treatment and cell-type annotations.")
  }
  
  if (any(!valid_string(meta$Mouse))) {
    stop("Some annotated bins have missing mouse IDs.")
  }
  
  unexpected_treatments <- setdiff(
    unique(meta$Treatment),
    treatment_order
  )
  
  if (length(unexpected_treatments)) {
    stop(
      "Unexpected treatment labels: ",
      paste(unexpected_treatments, collapse = ", ")
    )
  }
  
  animal_map <- meta %>%
    distinct(Mouse, Treatment)
  
  if (anyDuplicated(animal_map$Mouse)) {
    stop(
      "A mouse ID maps to multiple treatment groups. ",
      "Verify globally unique animal IDs."
    )
  }
  
  present_conditions <- treatment_order[
    treatment_order %in% unique(meta$Treatment)
  ]
  
  celltype_order <- sort(unique(meta$Celltype))
  
  animal_map <- animal_map %>%
    mutate(
      Treatment = factor(
        Treatment,
        levels = present_conditions
      )
    ) %>%
    arrange(Treatment, Mouse)
  
  write_table(
    animal_map,
    "01_Animal_treatment_mapping.csv"
  )
  
  # ----------------------------------------------------------
  # 06. COUNTS PER MOUSE
  #
  # Explicitly include zero-count subtype combinations.
  #
  # Percent_of_mouse:
  # Percentage of included annotated bins in that mouse.
  # ----------------------------------------------------------
  
  observed_counts <- meta %>%
    count(
      Mouse,
      Celltype,
      name = "N_spatial_bins"
    )
  
  per_mouse <- tidyr::expand_grid(
    Mouse = animal_map$Mouse,
    Celltype = celltype_order
  ) %>%
    left_join(
      observed_counts,
      by = c("Mouse", "Celltype")
    ) %>%
    mutate(
      N_spatial_bins = replace_na(N_spatial_bins, 0L)
    ) %>%
    left_join(
      animal_map,
      by = "Mouse"
    ) %>%
    group_by(Mouse) %>%
    mutate(
      Total_annotated_bins_in_mouse = sum(N_spatial_bins),
      Percent_of_mouse = (
        100 * N_spatial_bins / Total_annotated_bins_in_mouse
      )
    ) %>%
    ungroup() %>%
    select(
      Treatment,
      Mouse,
      Celltype,
      N_spatial_bins,
      Total_annotated_bins_in_mouse,
      Percent_of_mouse
    ) %>%
    arrange(Treatment, Mouse, Celltype)
  
  write_table(
    per_mouse,
    "02_Counts_per_mouse_LONG.csv"
  )
  
  per_mouse_wide <- per_mouse %>%
    select(
      Celltype,
      Treatment,
      Mouse,
      N_spatial_bins
    ) %>%
    tidyr::pivot_wider(
      id_cols = Celltype,
      names_from = c(Treatment, Mouse),
      names_sep = "__",
      values_from = N_spatial_bins,
      values_fill = 0
    ) %>%
    arrange(Celltype)
  
  write_table(
    per_mouse_wide,
    "03_Counts_per_mouse_WIDE.csv"
  )
  
  # ----------------------------------------------------------
  # 07. COUNTS POOLED WITHIN TREATMENT GROUP
  #
  # Percent_of_group:
  # Percentage of all included annotated bins in that group.
  # ----------------------------------------------------------
  
  per_group <- per_mouse %>%
    group_by(Treatment, Celltype) %>%
    summarise(
      N_spatial_bins = sum(N_spatial_bins),
      .groups = "drop"
    ) %>%
    group_by(Treatment) %>%
    mutate(
      Total_annotated_bins_in_group = sum(N_spatial_bins),
      Percent_of_group = (
        100 * N_spatial_bins / Total_annotated_bins_in_group
      )
    ) %>%
    ungroup() %>%
    arrange(Treatment, Celltype)
  
  write_table(
    per_group,
    "04_Counts_pooled_per_group_LONG.csv"
  )
  
  per_group_wide <- per_group %>%
    select(
      Celltype,
      Treatment,
      N_spatial_bins
    ) %>%
    tidyr::pivot_wider(
      id_cols = Celltype,
      names_from = Treatment,
      values_from = N_spatial_bins,
      values_fill = 0
    ) %>%
    arrange(Celltype)
  
  write_table(
    per_group_wide,
    "05_Counts_pooled_per_group_WIDE.csv"
  )
  
  # ----------------------------------------------------------
  # 08. BETWEEN-MOUSE SUMMARY
  #
  # Zero-count mice are included in summary statistics.
  # SD is NA when a group contains only one represented mouse.
  # ----------------------------------------------------------
  
  animal_summary <- per_mouse %>%
    group_by(Treatment, Celltype) %>%
    summarise(
      N_mice_in_group = n_distinct(Mouse),
      N_mice_with_celltype = sum(N_spatial_bins > 0),
      Total_spatial_bins = sum(N_spatial_bins),
      Mean_bins_per_mouse = mean(N_spatial_bins),
      SD_bins_per_mouse = sd(N_spatial_bins),
      Median_bins_per_mouse = median(N_spatial_bins),
      Minimum_bins_per_mouse = min(N_spatial_bins),
      Maximum_bins_per_mouse = max(N_spatial_bins),
      Mean_percent_per_mouse = mean(Percent_of_mouse),
      SD_percent_per_mouse = sd(Percent_of_mouse),
      .groups = "drop"
    ) %>%
    arrange(Treatment, Celltype)
  
  write_table(
    animal_summary,
    "06_Celltype_representation_across_mice_per_group.csv"
  )
  
  # ----------------------------------------------------------
  # 09. BASIC COUNT VALIDATION
  # ----------------------------------------------------------
  
  stopifnot(
    sum(per_mouse$N_spatial_bins) == nrow(meta),
    sum(per_group$N_spatial_bins) == nrow(meta)
  )
  
  writeLines(
    c(
      "Counts represent annotated spatial bins, not segmented cells.",
      "All available treatment groups are included.",
      "Missing treatment or cell-type annotations are excluded.",
      "Missing animal IDs among included bins cause a stop.",
      "Zero-count subtype combinations are retained for animals",
      "represented in the included annotated metadata.",
      "Animals with no included annotated bins cannot be inferred.",
      "",
      "Percent_of_mouse: denominator is included bins in that mouse.",
      "Percent_of_group: denominator is included bins in that group.",
      "Mean_percent_per_mouse gives each represented mouse equal weight.",
      "Pooled Percent_of_group weights mice by included bin counts.",
      "",
      "No expression calculations or statistical tests were performed."
    ),
    file.path(output_dir, "Analysis_notes.txt")
  )
  
  # ----------------------------------------------------------
  # 10. PRINT RESULTS
  # ----------------------------------------------------------
  
  message("\nCOUNTS PER MOUSE:")
  print(
    as.data.frame(per_mouse_wide),
    row.names = FALSE
  )
  
  message("\nCOUNTS POOLED WITHIN TREATMENT GROUP:")
  print(
    as.data.frame(per_group_wide),
    row.names = FALSE
  )
  
  message("\nNUMBER OF MICE REPRESENTED PER GROUP:")
  print(
    animal_map %>%
      count(
        Treatment,
        name = "N_mice"
      )
  )
  
  message("\nCOMPLETE — files saved to:\n", output_dir)
  
})

# File inventory
# Use forward slashes for Windows paths in R
root <- "F:/ST_hypo_study/Genomics Core"

if (!dir.exists(root)) {
  stop("Folder not found: ", root)
}

# Save inventories outside the scanned folder
out_dir <- "F:/ST_hypo_study/GEO_file_inventory"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Recursively find files, including hidden files
files <- list.files(
  path = root,
  recursive = TRUE,
  full.names = TRUE,
  all.files = TRUE,
  include.dirs = FALSE
)

if (length(files) == 0L) {
  stop("No files found. Check the path and folder permissions.")
}

info <- file.info(files)

# Exclude directories and any entries whose information could not be read
keep <- !is.na(info$isdir) & !info$isdir
files <- files[keep]
info <- info[keep, , drop = FALSE]

root_normalized <- normalizePath(
  root, winslash = "/", mustWork = TRUE
)

files_normalized <- normalizePath(
  files, winslash = "/", mustWork = TRUE
)

relative_paths <- substring(
  files_normalized,
  nchar(root_normalized) + 2L
)

inventory <- data.frame(
  relative_path = relative_paths,
  file_name = basename(files_normalized),
  size_bytes = info$size,
  size_GB = round(info$size / 1024^3, 4),
  modified = as.character(info$mtime),
  stringsAsFactors = FALSE
)

# Flag FASTQ files, including common compressed formats
inventory$is_fastq <- grepl(
  "\\.(fastq|fq)(\\.(gz|bz2))?$",
  inventory$file_name,
  ignore.case = TRUE
)

inventory <- inventory[
  order(inventory$relative_path),
  ,
  drop = FALSE
]

fastq_inventory <- inventory[
  inventory$is_fastq,
  ,
  drop = FALSE
]

# Save complete inventory and FASTQ-only inventory
write.csv(
  inventory,
  file.path(out_dir, "all_files_inventory.csv"),
  row.names = FALSE
)

write.csv(
  fastq_inventory,
  file.path(out_dir, "fastq_files_inventory.csv"),
  row.names = FALSE
)

# Also save an easy-to-read text listing
writeLines(
  sprintf(
    "%s | %.4f GB",
    inventory$relative_path,
    inventory$size_GB
  ),
  file.path(out_dir, "all_files_listing.txt")
)

# Console summary
cat(
  "Total files:", nrow(inventory),
  "\nFASTQ files:", nrow(fastq_inventory),
  "\nTotal FASTQ size:",
  round(sum(fastq_inventory$size_bytes, na.rm = TRUE) / 1024^3, 2),
  "GB",
  "\n\nInventory files saved to:", out_dir, "\n"
)


# Volcano plots
# ============================================================
# STANDALONE VOLCANO PLOTS: -log10(adjusted P value)
# Reads Excel files directly. No other objects or files needed.
# ============================================================

run_volcano <- function() {
  
  # ---------- packages ----------
  pk <- c("readxl", "tidyxl", "dplyr", "ggplot2", "ggrepel", "patchwork")
  miss <- pk[!vapply(pk, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss)) install.packages(miss, repos = "https://cloud.r-project.org")
  suppressPackageStartupMessages({
    library(dplyr); library(ggplot2); library(ggrepel); library(patchwork)
  })
  
  # ---------- settings ----------
  folder <- paste0(
    "C:/Users/m.qadir/UF Dropbox/Fahd Qadir/",
    "QLab_unrestrcited/Qlab shared to FMJlab/",
    "Spatial DHT_E2 PCOS Jaime Project/",
    "NatCom_Sumbission/Astrocyte FMJ selected genes"
  )
  alpha_cutoff <- 0.05
  label_size   <- 3.6
  panel_aspect <- 0.85
  x_padding    <- 0.06
  
  colors <- c(
    "Background / nonsignificant" = "#C8C8C8",
    "Down: raw P only"            = "#A5BED0",
    "Down: adjusted P < 0.05"     = "#3E6B89",
    "Up: raw P only"              = "#DDAAA2",
    "Up: adjusted P < 0.05"       = "#AE5A50"
  )
  classes <- names(colors)
  
  # ---------- locate workbooks ----------
  list_x <- function(path, ext) {
    if (!dir.exists(path)) return(character())
    x <- list.files(path, pattern = paste0("\\.", ext, "$"),
                    full.names = TRUE, ignore.case = TRUE)
    x[!grepl("^~\\$", basename(x))]
  }
  
  files <- list_x(file.path(folder, "xlsx_for_analysis"), "xlsx")
  if (length(files) != 6L) files <- list_x(folder, "xlsx")
  if (length(files) != 6L) files <- list_x(folder, "xls")
  
  if (length(files) != 6L) {
    message("Select the six Excel workbooks.")
    files <- utils::choose.files(
      caption = "Select the six .xls or .xlsx workbooks",
      multi = TRUE,
      filters = matrix(c("Excel workbooks", "*.xls;*.xlsx"), ncol = 2)
    )
  }
  if (length(files) != 6L || any(!file.exists(files)))
    stop("Exactly six existing Excel workbooks are required.")
  
  ext <- tolower(tools::file_ext(files))
  if (any(!ext %in% c("xls", "xlsx")))
    stop("Only .xls and .xlsx files are supported.")
  
  # ---------- convert .xls only if needed (local temp, Windows paths) ----------
  if (any(ext == "xls")) {
    
    if (.Platform$OS.type != "windows")
      stop(".xls conversion needs Windows with desktop Excel. Provide .xlsx files.")
    
    work <- file.path(tempdir(), "xls_convert")
    dir.create(work, showWarnings = FALSE, recursive = TRUE)
    
    win <- function(x) normalizePath(x, winslash = "\\", mustWork = FALSE)
    
    idx <- which(ext == "xls")
    local_src <- file.path(work, paste0("src_", seq_along(idx), ".xls"))
    local_dst <- file.path(work, paste0(
      tools::file_path_sans_ext(basename(files[idx])), ".xlsx"))
    
    if (!all(file.copy(files[idx], local_src, overwrite = TRUE)))
      stop("Could not copy the .xls files to a local temp folder.")
    
    map_file <- file.path(work, "map.csv")
    write.csv(
      data.frame(src = win(local_src), dst = win(local_dst)),
      map_file, row.names = FALSE
    )
    
    ps <- c(
      "$ErrorActionPreference = 'Stop'",
      paste0("$rows = Import-Csv -LiteralPath '", win(map_file), "'"),
      "$excel = New-Object -ComObject Excel.Application",
      "$excel.Visible = $false",
      "$excel.DisplayAlerts = $false",
      "try {",
      "  foreach ($r in $rows) {",
      "    $wb = $excel.Workbooks.Open($r.src)",
      "    $wb.SaveAs($r.dst, 51)",
      "    $wb.Close($false)",
      "    Write-Output ('Converted: ' + $r.dst)",
      "  }",
      "} finally {",
      "  $excel.Quit()",
      "}"
    )
    ps_file <- file.path(work, "convert.ps1")
    writeLines(ps, ps_file)
    
    log <- suppressWarnings(system2(
      "powershell.exe",
      c("-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass",
        "-File", shQuote(win(ps_file))),
      stdout = TRUE, stderr = TRUE
    ))
    cat(paste(log, collapse = "\n"), "\n")
    
    if (!all(file.exists(local_dst)))
      stop("Excel conversion failed (log above). Open each .xls in Excel, ",
           "Save As .xlsx into the folder 'xlsx_for_analysis', then rerun.")
    
    files[idx] <- local_dst
  }
  
  # ---------- output folder ----------
  out_base <- if (dir.exists(folder)) folder else dirname(files[[1]])
  output_dir <- file.path(out_base, "volcano_output", "adjusted_P_compact")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  
  # ---------- read data + yellow gene cells ----------
  tables <- list()
  for (f in files) {
    fm <- tidyxl::xlsx_formats(f)
    fill_rgb <- fm$local$fill$patternFill$fgColor$rgb
    if (is.null(fill_rgb)) stop("No cell-fill formatting found in ", basename(f))
    
    for (sh in readxl::excel_sheets(f)) {
      cells <- tidyxl::xlsx_cells(f, sheets = sh)
      hdr <- cells %>%
        filter(!is.na(character), tolower(trimws(character)) == "gene") %>%
        arrange(row, col)
      if (!nrow(hdr)) next
      hr <- hdr$row[[1]]; gc <- hdr$col[[1]]
      
      d <- readxl::read_excel(
        f, sheet = sh,
        range = readxl::cell_limits(c(hr, 1), c(NA, NA)),
        .name_repair = "unique"
      )
      names(d) <- trimws(names(d))
      need <- c("gene", "avg_log2FC", "p_val", "p_val_adj")
      if (!all(need %in% names(d)))
        stop("Missing columns in ", basename(f), " / ", sh)
      
      gcell <- cells %>%
        filter(col == gc, row > hr, !is.na(character)) %>%
        transmute(excel_row = row, local_format_id)
      
      rgb <- sub("^#", "", toupper(as.character(fill_rgb[gcell$local_format_id])))
      gcell$highlighted <- !is.na(rgb) &
        substr(rgb, pmax(1L, nchar(rgb) - 5L), nchar(rgb)) == "FFFF00"
      
      key <- paste(basename(f), sh, sep = " | ")
      tables[[key]] <- d %>%
        mutate(excel_row = hr + row_number()) %>%
        left_join(gcell %>% select(excel_row, highlighted), by = "excel_row") %>%
        mutate(highlighted = coalesce(highlighted, FALSE),
               file = basename(f), sheet = sh, dataset = key)
    }
  }
  if (!length(tables)) stop("No worksheet with a 'gene' column was found.")
  
  dat <- bind_rows(tables) %>%
    mutate(
      across(all_of(c("avg_log2FC", "p_val", "p_val_adj")),
             ~ suppressWarnings(as.numeric(as.character(.x)))),
      gene = trimws(as.character(gene))
    )
  
  bad <- with(dat,
              !is.finite(avg_log2FC) | !is.finite(p_val) | !is.finite(p_val_adj) |
                p_val < 0 | p_val > 1 | p_val_adj < 0 | p_val_adj > 1 |
                is.na(gene) | gene == "")
  if (any(bad)) {
    write.csv(dat[bad, ], file.path(output_dir, "invalid_input_rows.csv"),
              row.names = FALSE)
    stop(sum(bad), " rows have missing/invalid values; see invalid_input_rows.csv.")
  }
  
  # ---------- adjusted-P y axis + colors ----------
  pos <- dat$p_val_adj[dat$p_val_adj > 0]
  zero_height <- if (length(pos)) max(-log10(pos)) + 1 else 1
  
  dat <- dat %>%
    mutate(
      adj_zero = p_val_adj == 0,
      y = if_else(adj_zero, zero_height, -log10(if_else(p_val_adj > 0, p_val_adj, 1))),
      adjusted_sig = p_val_adj < alpha_cutoff,
      category = case_when(
        !highlighted                                     ~ "Background / nonsignificant",
        avg_log2FC < 0 & adjusted_sig                    ~ "Down: adjusted P < 0.05",
        avg_log2FC > 0 & adjusted_sig                    ~ "Up: adjusted P < 0.05",
        avg_log2FC < 0 & p_val < alpha_cutoff            ~ "Down: raw P only",
        avg_log2FC > 0 & p_val < alpha_cutoff            ~ "Up: raw P only",
        TRUE                                             ~ "Background / nonsignificant"
      ),
      category = factor(category, levels = classes),
      label = if_else(highlighted, gene, ""),
      is_color = category != "Background / nonsignificant"
    )
  
  info <- dat %>%
    distinct(dataset, file, sheet) %>%
    mutate(
      ro = match(sub(" .*", "", file), c("ARC", "LHA", "PVN")),
      to = if_else(grepl("DHT", file, ignore.case = TRUE), 2L, 1L),
      title = trimws(sub("_?all_tested_genes.*$", "", file, ignore.case = TRUE))
    ) %>%
    arrange(ro, to, file, sheet)
  
  if (nrow(info) != 6L) stop("Expected 6 gene tables; found ", nrow(info), ".")
  
  summ <- dat %>% group_by(file, sheet) %>%
    summarise(genes = n(), yellow_genes = sum(highlighted), .groups = "drop")
  cat("\n========== INPUT SUMMARY ==========\n")
  print(summ, n = Inf, width = Inf)
  if (any(summ$yellow_genes == 0)) stop("A worksheet has no yellow gene cells.")
  
  # ---------- plot function ----------
  plot_one <- function(d, title) {
    xr <- range(c(0, d$avg_log2FC))
    pad <- max(diff(xr), 0.5) * x_padding
    xl <- xr + c(-pad, pad)
    yt <- max(5, max(d$y) * 1.10)
    
    d <- d %>%
      mutate(ord = case_when(!is_color ~ 1L, adjusted_sig ~ 3L, TRUE ~ 2L)) %>%
      arrange(ord)
    
    bg <- d %>% filter(!is_color)
    fg <- d %>% filter(is_color)
    
    ggplot(d, aes(avg_log2FC, y)) +
      geom_hline(yintercept = -log10(alpha_cutoff), linetype = "dashed",
                 linewidth = 0.3, color = "#A8A8A8") +
      geom_vline(xintercept = 0, linetype = "dashed",
                 linewidth = 0.3, color = "#B8B8B8") +
      geom_point(data = bg, aes(color = category), size = 1.5, alpha = 0.65,
                 stroke = 0) +
      geom_point(data = fg, aes(color = category), size = 2.7, alpha = 1,
                 stroke = 0) +
      geom_text_repel(
        aes(label = label), size = label_size, color = "#292929",
        fontface = "italic", seed = 42, box.padding = 0.4,
        point.padding = 0.25, min.segment.length = 0,
        segment.color = "#858585", segment.size = 0.3,
        max.overlaps = Inf, max.iter = 50000, max.time = 8,
        force = 3, xlim = xl, ylim = c(0, yt), show.legend = FALSE
      ) +
      scale_color_manual(values = colors, limits = classes, breaks = classes,
                         drop = FALSE, name = NULL) +
      guides(color = guide_legend(nrow = 2, byrow = TRUE,
                                  override.aes = list(size = 3, alpha = 1))) +
      scale_x_continuous(breaks = scales::breaks_pretty(n = 4),
                         expand = expansion(mult = 0)) +
      scale_y_continuous(breaks = scales::breaks_pretty(n = 4),
                         expand = expansion(mult = 0)) +
      coord_cartesian(xlim = xl, ylim = c(0, yt)) +
      labs(title = title,
           x = expression(log[2] ~ "fold change"),
           y = expression(-log[10] ~ "(adjusted P value)")) +
      theme_classic(base_size = 12) +
      theme(
        aspect.ratio = panel_aspect,
        plot.title = element_text(size = 14, face = "bold", margin = margin(b = 8)),
        axis.title = element_text(size = 12),
        axis.text = element_text(size = 10, color = "#333333"),
        axis.line = element_line(linewidth = 0.45),
        legend.position = "bottom",
        legend.text = element_text(size = 9),
        plot.margin = margin(10, 12, 10, 10)
      )
  }
  
  # ---------- individual figures ----------
  plots <- vector("list", nrow(info))
  outs <- character()
  
  for (i in seq_len(nrow(info))) {
    d <- dat %>% filter(dataset == info$dataset[[i]])
    plots[[i]] <- plot_one(d, info$title[[i]])
    
    stub <- paste0(sprintf("%02d_", i),
                   gsub("[^A-Za-z0-9_-]+", "_", info$title[[i]]), "_adjP")
    p_pdf <- file.path(output_dir, paste0(stub, ".pdf"))
    p_png <- file.path(output_dir, paste0(stub, ".png"))
    single <- plots[[i]] + theme(legend.position = "none")
    
    ggsave(p_pdf, single, width = 5.5, height = 5.5, units = "in",
           device = "pdf", useDingbats = FALSE, bg = "white")
    ggsave(p_png, single, width = 5.5, height = 5.5, units = "in",
           dpi = 600, bg = "white")
    outs <- c(outs, p_pdf, p_png)
    message("Saved: ", info$title[[i]])
  }
  
  # ---------- combined figure ----------
  cap <- paste0(
    "Panel-specific axes. Color is restricted to yellow-highlighted genes.\n",
    "Raw P only: raw P < 0.05 without adjusted significance. ",
    "Dashed horizontal line: adjusted P = 0.05."
  )
  if (any(dat$adj_zero))
    cap <- paste0(cap, "\nZero adjusted P values displayed at -log10(adjusted P) = ",
                  round(zero_height, 2), ".")
  
  combined <- (
    wrap_plots(plots, ncol = 2, guides = "collect") +
      plot_annotation(
        tag_levels = "a", caption = cap,
        theme = theme(plot.tag = element_text(size = 15, face = "bold"),
                      plot.caption = element_text(size = 9, hjust = 0))
      )
  ) & theme(legend.position = "bottom")
  
  c_pdf <- file.path(output_dir, "All_six_compact_adjP.pdf")
  c_png <- file.path(output_dir, "All_six_compact_adjP.png")
  ggsave(c_pdf, combined, width = 11.5, height = 15, units = "in",
         device = "pdf", useDingbats = FALSE, bg = "white")
  ggsave(c_png, combined, width = 11.5, height = 15, units = "in",
         dpi = 600, bg = "white")
  outs <- c(outs, c_pdf, c_png)
  
  write.csv(dat, file.path(output_dir, "adjusted_P_plotting_data.csv"),
            row.names = FALSE)
  
  sz <- file.info(outs)$size
  if (any(is.na(sz) | sz <= 0)) stop("Some figure files were not saved.")
  
  cat("\n========== SUCCESS ==========\n",
      "Verified ", length(outs), " figure files.\n",
      "Output folder:\n", output_dir, "\n", sep = "")
  
  print(combined)
  invisible(list(plots = plots, combined = combined, data = dat,
                 output_dir = output_dir))
}

volcano_results <- run_volcano()


# ============================================================
# Visium submission inventory (read-only)
# Lists files so they can be matched to GEO requirements.
# Nothing in F:/ is modified; outputs go to Desktop/visium_listing.
# ============================================================

# ---- 1. Paths ------------------------------------------------
# Use forward slashes; R on Windows accepts them and avoids escaping "\".
root <- "F:/ST_hypo_study/Bioinformatics Core"                 # Space Ranger outputs
objs <- file.path(root, "visium_analysis_output/objects")      # saved R objects
out  <- file.path(Sys.getenv("USERPROFILE"), "Desktop", "visium_listing")  # report folder
dir.create(out, showWarnings = FALSE, recursive = TRUE)        # create if missing

# ---- 2. Helper: make paths relative to a base folder ---------
# Shorter paths are easier to read and avoid exposing the drive layout.
# The gsub escapes regex special characters in the base path.
rel <- function(p, base) sub(paste0("^", gsub("([.|()\\^{}+$*?\\[\\]])", "\\\\\\1", base), "/?"), "", p)

# ---- 3. Helper: file inventory -------------------------------
# Returns relative path, size in MB and modified time for each file.
# 'pattern' (optional regex) keeps only matching files.
list_info <- function(base, pattern = NULL) {
  f <- list.files(base, recursive = TRUE, full.names = TRUE, all.files = TRUE)
  if (!is.null(pattern)) f <- f[grepl(pattern, f, ignore.case = TRUE)]
  if (!length(f)) return(data.frame())          # nothing found -> empty table
  i <- file.info(f)                             # size, mtime, etc.
  data.frame(RelPath  = rel(f, base),
             MB       = round(i$size / 1024^2, 2),
             Modified = format(i$mtime, "%Y-%m-%d %H:%M"),
             stringsAsFactors = FALSE)
}

# ---- 4. Inventory of the objects folder ----------------------
# Every file, so I can see which Seurat/other objects exist.
write.csv(list_info(objs), file.path(out, "objects_listing.csv"), row.names = FALSE)

# ---- 5. Inventory of Space Ranger files needed for GEO -------
# The regex matches the items in the submission checklist:
#   spatial/            -> tissue_positions, scalefactors, hires/lowres,
#                          aligned_fiducials, detected_tissue_image
#   *_feature_bc_matrix -> transcript counts (MEX) ; .h5 -> HDF5 counts
#   web_summary, .cloupe-> optional summary and Loupe files
#   tif/qptiff/btf/jpg  -> microscope and CytAssist images
#   probe_set, feature_reference -> CytAssist FFPE / co-detection
#   alignment json, geojson, npy -> manual alignment / custom segmentation
#   metrics_summary, _invocation -> run info (slide serial, area, reference)
pattern <- paste0("spatial|filtered_feature_bc_matrix|raw_feature_bc_matrix|web_summary|",
                  "\\.cloupe|molecule_info|\\.tiff?$|\\.qptiff|\\.btf|\\.jpg|\\.png|scalefactors|",
                  "tissue_positions|aligned_fiducials|detected_tissue|probe_set|feature_reference|",
                  "alignment.*\\.json|\\.h5$|\\.mtx|barcodes|features\\.tsv|genes\\.tsv|\\.geojson|\\.npy|",
                  "metrics_summary|_invocation")
write.csv(list_info(root, pattern), file.path(out, "cellranger_listing.csv"), row.names = FALSE)

# ---- 6. Folder tree (4 levels deep) --------------------------
# Shows how samples/runs are organized without listing every file.
d <- list.dirs(root, recursive = TRUE, full.names = TRUE)
d <- rel(d, root)
d <- d[nzchar(d) & lengths(strsplit(d, "/")) <= 4]   # drop root itself, cap depth
writeLines(d, file.path(out, "folder_tree.txt"))

# ---- 7. Copy _invocation files -------------------------------
# These small text files record the slide serial, capture area (slide area),
# reference path and image paths -> fills the "Slide parameters" column.
inv <- list.files(root, pattern = "^_invocation$", recursive = TRUE, full.names = TRUE)
for (k in seq_along(inv)) {
  file.copy(inv[k], file.path(out, sprintf("invocation_%02d.txt", k)), overwrite = TRUE)
}
# Maps invocation_01, _02... back to the sample folder they came from.
writeLines(rel(inv, root), file.path(out, "invocation_sources.txt"))

# ---- 8. List saved R objects ---------------------------------
# Names only; objects are not loaded here, so it is fast and safe.
rds <- list.files(objs, pattern = "\\.(rds|rda|RData|qs)$", recursive = TRUE,
                  full.names = TRUE, ignore.case = TRUE)
writeLines(rel(rds, objs), file.path(out, "r_objects.txt"))

message("Done. Files are in: ", out)



root <- "F:/ST_hypo_study/Genomics Core"
out  <- file.path(Sys.getenv("USERPROFILE"), "Desktop", "genomics_core_listing")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

rel <- function(p, base) substring(p, nchar(base) + 2)

# 1. Folder tree, 4 levels deep
d <- rel(list.dirs(root, recursive = TRUE, full.names = TRUE)[-1], root)
writeLines(d[lengths(strsplit(d, "/")) <= 4], file.path(out, "folder_tree.txt"))

# 2. Files that could hold the missing items
pattern <- paste0("\\.(tif|tiff|qptiff|btf|jpg|jpeg|png|svs|czi|nd2|ndpi|vsi|geojson|npy)$|",
                  "web_summary|_invocation|metrics_summary|slide|manifest|sample.?sheet|metadata|",
                  "alignment.*\\.json|loupe|\\.cloupe|probe_set|\\.xlsx$|\\.pdf$|\\.docx?$|readme")
f <- list.files(root, recursive = TRUE, full.names = TRUE, all.files = TRUE)
f <- f[grepl(pattern, f, ignore.case = TRUE)]
i <- file.info(f)
write.csv(data.frame(RelPath = rel(f, root), MB = round(i$size/1024^2, 2),
                     Modified = format(i$mtime, "%Y-%m-%d %H:%M")),
          file.path(out, "genomics_core_listing.csv"), row.names = FALSE)

# 3. Slide serial, capture area and reference from any web_summary.html
ws <- list.files(root, pattern = "web_summary\\.html$", recursive = TRUE, full.names = TRUE)
res <- lapply(ws, function(p) {
  txt <- paste(readLines(p, warn = FALSE), collapse = " ")
  g <- function(rx) { m <- regmatches(txt, regexpr(rx, txt, perl = TRUE)); if (length(m)) m[1] else NA }
  data.frame(file = rel(p, root),
             slide_serial = g("[A-Z]\\d-[A-Z0-9]{7,9}"),
             area = g("(?<=Slide Area\\W{1,12})[A-D]1"),
             reference = g("(?i)(mm10|mm39|GRCm3\\d|GRCh3\\d|refdata-[A-Za-z0-9._-]+)"))
})
if (length(res)) write.csv(do.call(rbind, res), file.path(out, "slide_info_from_web_summary.csv"), row.names = FALSE)

# 4. Slide and area flags from _invocation files
inv <- list.files(root, pattern = "^_invocation$", recursive = TRUE, full.names = TRUE)
if (length(inv)) writeLines(unlist(lapply(inv, function(p) c(paste("##", rel(p, root)),
                                                             grep("slide|area|reference|image|alignment|cytaimage|loupe", readLines(p, warn = FALSE),
                                                                  ignore.case = TRUE, value = TRUE)))), file.path(out, "invocation_slide_flags.txt"))

message("Done: ", out)





# ============================================================
# GEO Visium HD upload folder: ONE flat folder, GEO-safe names, copy-only.
# Excludes FASTQs and Seurat objects (already handled).
# ============================================================
src_root <- "F:/ST_hypo_study/Bioinformatics Core"
up       <- "F:/ST_hypo_study/GEO_upload_Visium_HD"    # upload this folder (data files only)
md5_csv  <- "F:/ST_hypo_study/GEO_upload_md5.csv"      # kept OUTSIDE the upload folder
sp_csv   <- "F:/ST_hypo_study/GEO_slide_parameters.csv"

dry_run        <- FALSE    # TRUE = preview only; set FALSE to copy
bins           <- c("square_002um", "square_008um", "square_016um")
include_raw    <- FALSE
include_cloupe <- FALSE
genome_ref     <- "GRCm39-2024-A"

samples <- data.frame(
  folder = c("sample_979_984", "sample_992_986", "sample_993_987", "sample_TL_982"),
  serial = c("H1-WFHDTYN",     "H1-WFHDTYN",     "H1-KWW3FNX",     "H1-KWW3FNX"),
  area   = c("A1",             "D1",             "D1",             "A1"),
  stringsAsFactors = FALSE)
samples$prefix <- paste0(samples$serial, "_", samples$area, "_", sub("^sample_", "", samples$folder))

safe <- function(x) gsub("[^A-Za-z0-9_.]", "_", x)   # GEO: letters, digits, _ and . only

plan <- list()
add <- function(prefix, src, newname, kind) {
  plan[[length(plan) + 1]] <<- data.frame(
    sample = prefix, kind = kind, source = src,
    upload_name = safe(paste0(prefix, "__", newname)), stringsAsFactors = FALSE)
}

for (k in seq_len(nrow(samples))) {
  s <- samples$folder[k]; p <- samples$prefix[k]; sp <- file.path(src_root, s)
  
  # Supplementary files
  add(p, file.path(sp, "spatial", "tissue_hires_image.png"), "microscope_image.png", "microscope image")
  add(p, file.path(sp, "spatial", "cytassist_image.tiff"),   "cytassist_image.tiff", "cytassist image")
  add(p, file.path(sp, "probe_set.csv"),                     "probe_set.csv",        "probe set")
  add(p, file.path(sp, "web_summary.html"),                  "web_summary.html",     "summary")
  if (include_cloupe) {
    add(p, file.path(sp, "cloupe_008um.cloupe"), "cloupe_008um.cloupe", "loupe")
    add(p, file.path(sp, "cloupe_cell.cloupe"),  "cloupe_cell.cloupe",  "loupe")
  }
  
  # Processed spatial images (slide level)
  for (f in c("aligned_fiducials.jpg", "aligned_tissue_image.jpg", "detected_tissue_image.jpg",
              "tissue_hires_image.png", "tissue_lowres_image.png"))
    add(p, file.path(sp, "spatial", f), f, "spatial image")
  
  # Processed per-bin files
  for (b in bins) {
    bd <- file.path(sp, "binned_outputs_fahd_q", b); tag <- sub("square_", "", b)
    add(p, file.path(bd, "filtered_feature_bc_matrix.h5"), paste0(tag, "_filtered_feature_bc_matrix.h5"), "counts h5")
    for (f in c("barcodes.tsv.gz", "features.tsv.gz", "matrix.mtx.gz"))
      add(p, file.path(bd, "filtered_feature_bc_matrix", f), paste0(tag, "_filtered_", f), "counts mex")
    if (include_raw) {
      add(p, file.path(bd, "raw_feature_bc_matrix.h5"), paste0(tag, "_raw_feature_bc_matrix.h5"), "counts raw h5")
      for (f in c("barcodes.tsv.gz", "features.tsv.gz", "matrix.mtx.gz"))
        add(p, file.path(bd, "raw_feature_bc_matrix", f), paste0(tag, "_raw_", f), "counts raw mex")
    }
    add(p, file.path(bd, "spatial", "scalefactors_json.json"), paste0(tag, "_scalefactors_json.json"), "scalefactors")
    pos <- file.path(bd, "spatial", "tissue_positions.parquet")
    if (!file.exists(pos)) pos <- file.path(bd, "spatial", "pqfile", "tissue_positions.parquet")
    add(p, pos, paste0(tag, "_tissue_positions.parquet"), "tissue positions")
  }
}
plan <- do.call(rbind, plan)
plan$exists <- file.exists(plan$source)
plan$bytes  <- ifelse(plan$exists, file.size(plan$source), NA)

stopifnot("Duplicate upload names!" = !anyDuplicated(plan$upload_name))
cat(sprintf("Planned: %d files | Missing sources: %d | Total: %.1f GB\n",
            nrow(plan), sum(!plan$exists), sum(plan$bytes, na.rm = TRUE) / 1024^3))
if (any(!plan$exists)) print(plan[!plan$exists, c("sample", "kind", "source")])

write.csv(data.frame(sample = samples$prefix,
                     slide_parameters = paste0(samples$serial, ", ", samples$area),
                     slide_serial = samples$serial, capture_area = samples$area,
                     genome_reference = genome_ref), sp_csv, row.names = FALSE)

if (!dry_run) {
  dir.create(up, showWarnings = FALSE, recursive = TRUE)
  ok <- plan[plan$exists, ]
  ok$dest <- file.path(up, ok$upload_name)
  ok$status <- NA_character_
  for (i in seq_len(nrow(ok))) {
    if (file.exists(ok$dest[i])) { ok$status[i] <- "skipped (already exists)"; next }
    copied <- file.copy(ok$source[i], ok$dest[i], overwrite = FALSE)
    ok$status[i] <- if (copied && file.size(ok$dest[i]) == ok$bytes[i]) "copied" else "FAILED size check"
    cat(sprintf("[%d/%d] %s -> %s\n", i, nrow(ok), ok$upload_name[i], ok$status[i]))
  }
  has <- file.exists(ok$dest)
  ok$md5 <- NA_character_
  ok$md5[has] <- unname(tools::md5sum(ok$dest[has]))
  write.csv(ok[, c("upload_name", "sample", "kind", "bytes", "md5", "status")],
            md5_csv, row.names = FALSE)
  cat("Upload folder: ", up, "\nMD5 file: ", md5_csv, "\n")
}
