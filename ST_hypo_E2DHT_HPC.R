# CODING COMPENDIUM ####
# The following set of code is a description of the analysis performed in the 
# paper entitled "enter name of paper here"
# Author Fahd Qadir FMJ Lab Tulane University, Schoool of Medicine
# Date code was written: 03/23/2022
# R version 4.2.1 (2019-12-12) 'Funny-Looking Kid'

#!/usr/bin/env Rscript
# 01_install_packages.R - Install ALL required packages
# Run ONCE after fresh R installation with Rtools45

cat("Installing packages...\n\n")

# CRAN packages
cran_pkgs <- c(
  "Seurat", "SeuratObject", "harmony", "Signac", "qs", "arrow",
  "ggplot2", "ggrepel", "cowplot", "patchwork", "viridis", "viridisLite",
  "RColorBrewer", "circlize", "dplyr", "tidyr", "readr", "tidyverse",
  "data.table", "stringr", "Matrix", "ggridges", "plotly", "clustree",
  "future", "hdf5r", "R.utils", "devtools", "ragg", "reticulate",
  "SoupX", "leiden", "gprofiler2", "Rcpp"
)

install.packages(cran_pkgs, repos = "https://cran.rstudio.com", Ncpus = 4)

# Bioconductor
if (!require("BiocManager", quietly = TRUE)) install.packages("BiocManager")
BiocManager::install(version = "3.21", ask = FALSE, update = FALSE)

bioc_pkgs <- c(
  "scDblFinder", "EnsDb.Hsapiens.v86", "GenomeInfoDb", "glmGamPoi",
  "GOSemSim", "org.Hs.eg.db", "AnnotationHub", "MeSHDbi",
  "clusterProfiler", "DOSE", "dittoSeq", "escape", "EnrichmentBrowser",
  "ComplexHeatmap", "Nebulosa", "DropletUtils", "EnhancedVolcano",
  "JASPAR2020", "TFBSTools", "BSgenome.Hsapiens.UCSC.hg38",
  "motifmatchr", "chromVAR", "BiocParallel", "DESeq2", "limma",
  "edgeR", "SingleCellExperiment", "SpatialExperiment"
)

BiocManager::install(bioc_pkgs, ask = FALSE, update = FALSE)

# GitHub packages
if (!require("remotes")) install.packages("remotes")

remotes::install_github('cole-trapnell-lab/monocle3', upgrade = "never")
remotes::install_github('chris-mcginnis-ucsf/DoubletFinder', upgrade = "never")
remotes::install_github('yanlinlin82/ggvenn', upgrade = "never")
remotes::install_github('gaospecial/ggVennDiagram', upgrade = "never")
remotes::install_github('quadbiolab/Pando', upgrade = "never")
remotes::install_github('cole-trapnell-lab/cicero-release', ref = "monocle3", upgrade = "never")
remotes::install_github('satijalab/seurat-wrappers', upgrade = "never")

cat("\n✓ Installation complete\n")

# 02_load_libraries.R
# Source this at the start of every analysis: source("02_load_libraries.R")

suppressPackageStartupMessages({
  library(ggplot2)
  library(ggrepel)
  library(leiden)
  library(stringr)
  library(hdf5r)
  library(SoupX)
  library(Rcpp)
  library(cowplot)
  library(Matrix)
  library(ggridges)
  library(dplyr)
  library(tidyverse)
  library(data.table)
  library(reticulate)
  library(Seurat)
  library(monocle3)
  library(harmony)
  library(Signac)
  library(scDblFinder)
  library(EnsDb.Hsapiens.v86)
  library(GenomeInfoDb)
  library(plotly)
  library(clustree)
  library(patchwork)
  library(future)
  library(DoubletFinder)
  library(EnhancedVolcano)
  library(glmGamPoi)
  library(GOSemSim)
  library(org.Hs.eg.db)
  library(AnnotationHub)
  library(MeSHDbi)
  library(clusterProfiler)
  library(DOSE)
  library(dittoSeq)
  library(escape)
  library(EnrichmentBrowser)
  library(viridisLite)
  library(viridis)
  library(ComplexHeatmap)
  library(circlize)
  library(Nebulosa)
  library(DropletUtils)
  library(ggvenn)
  library(ggVennDiagram)
  library(devtools)
  library(R.utils)
  library(qs)
  library(JASPAR2020)
  library(TFBSTools)
  library(BSgenome.Hsapiens.UCSC.hg38)
  library(motifmatchr)
  library(chromVAR)
  library(cicero)
  library(BiocParallel)
  library(DESeq2)
  library(Pando)
  library(ragg)
  library(gprofiler2)
  library(arrow)
  library(MAST)
})

options(future.globals.maxSize = Inf)
set.seed(1234)

cat("✓ All libraries loaded\n")

# 03_verify_packages.R - Check installation status

all_pkgs <- c(
  "Seurat", "harmony", "Signac", "monocle3", "DoubletFinder", "Pando", "cicero",
  "ggplot2", "ggrepel", "cowplot", "patchwork", "dplyr", "tidyverse", "Matrix",
  "arrow", "qs", "hdf5r", "SoupX", "leiden", "reticulate", "ragg", "gprofiler2",
  "scDblFinder", "clusterProfiler", "DESeq2", "ComplexHeatmap", "EnhancedVolcano",
  "BSgenome.Hsapiens.UCSC.hg38", "JASPAR2020", "chromVAR", "escape"
)

cat("Package Status:\n\n")

missing <- character()
for (pkg in all_pkgs) {
  if (requireNamespace(pkg, quietly = TRUE)) {
    v <- packageVersion(pkg)
    cat(sprintf("✓ %-30s %s\n", pkg, v))
  } else {
    cat(sprintf("✗ %-30s MISSING\n", pkg))
    missing <- c(missing, pkg)
  }
}

if (length(missing) > 0) {
  cat("\n⚠ Missing packages:", paste(missing, collapse = ", "), "\n")
  cat("Rerun 01_install_packages.R to fix\n")
} else {
  cat("\n✓ All packages installed successfully\n")
}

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
  "future"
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












