# CODING COMPENDIUM ####
# The following set of code is a description of the analysis performed in the 
# paper entitled "enter name of paper here"
# Author Fahd Qadir FMJ Lab Tulane University, Schoool of Medicine
# Date code was written: 11/16/2022
# R version 4.2.1 (2019-12-12) 'Funny-Looking Kid'

# LOAD LIBRARIES ####
# Restart Rstudio or R
# make sure a Rtools version is installed that supports your current versin of R
install.packages('ggplot2')
install.packages('cowplot')
install.packages('Matrix')
install.packages('ggridges')
install.packages('ggrepel')
install.packages('dplyr')
#install.packages('Seurat')
install.packages('plotly')
install.packages('clustree')
install.packages('patchwork')
install.packages('future')
install.packages("devtools")
install.packages("rlang")
install.packages("pROC")
install.packages("Seurat")

if (!requireNamespace("BiocManager", quietly = TRUE))
  install.packages("BiocManager")
BiocManager::install(version = "3.18")

BiocManager::install(c('BiocGenerics', 'DelayedArray', 'DelayedMatrixStats',
                       'limma', 'lme4', 'S4Vectors', 'SingleCellExperiment',
                       'SummarizedExperiment', 'batchelor', 'HDF5Array',
                       'terra', 'ggrastr'), force = TRUE)

BiocManager::install(c("EnhancedVolcano", "DoubletFinder", "glmGamPoi",
                       "GOSemSim", "org.Hs.eg.db", "AnnotationHub",
                       "GenomeInfoDb", "MeSHDbi", "clusterProfiler",
                       "dittoSeq", "escape", "ComplexHeatmap", "DropletUtils", 
                       "Nebulosa", "hdf5r", "scDblFinder", "JASPAR2020",
                       "TFBSTools", "motifmatchr", "GreenleafLab/chromVAR",
                       "EnrichmentBrowser"),
                     dependencies = T, force = TRUE)

BiocManager::install("clusterProfiler")

# Pando compatible
remotes::install_version(package = 'Seurat', version = package_version('4.3.0.1'))
devtools::install_version("SeuratObject", version = "4.1.4", repos = "http://cran.us.r-project.org")
devtools::install_version("Signac", version = "1.11.0", repos = "http://cran.us.r-project.org")

BiocManager::install("scDblFinder", dependencies = T, force = TRUE)
BiocManager::install("HDO.db")

# install Seurat from Github (automatically updates sctransform)
setRepositories(ind=1:3) # needed to automatically install Bioconductor dependencies
install.packages("Signac")
BiocManager::install(c('BSgenome.Hsapiens.UCSC.hg38', 'EnsDb.Hsapiens.v86'))
install.packages("devtools")
devtools::install_github("satijalab/seurat", ref = "develop")
devtools::install_github("satijalab/sctransform", ref = "develop", force = TRUE)
devtools::install_github('cole-trapnell-lab/monocle3')
devtools::install_github("yanlinlin82/ggvenn")
devtools::install_github("gaospecial/ggVennDiagram")
remotes::install_github('chris-mcginnis-ucsf/DoubletFinder')
install.packages("harmony")
install.packages('SoupX')
install.packages('tidyverse')
install.packages("viridis")
install.packages("circlize")
install.packages("scCustomize")
install.packages("archive")
install.packages("R.utils")
install.packages("qs")
install.packages("ggseqlogo", force = TRUE)
install.packages('fastmap', force = TRUE)
devtools::install_github('satijalab/seurat-data')
devtools::install_github('quadbiolab/Pando')
usethis::create_github_token()

#devtools::install_github("stuart-lab/signac", ref = "develop", force = TRUE)
BiocManager::install(c("GenomicRanges", force = TRUE))
BiocManager::install(c("Gviz", "GenomicRanges", "rtracklayer"))
devtools::install_github("cole-trapnell-lab/cicero-release", ref = "monocle3")
remotes::install_github('satijalab/seurat-wrappers')
remove.packages("ggplot2")
install.packages("ggplot2", repos = "https://cran.rstudio.com", type = "binary")


# Run the following code once you have Seurat installed
suppressPackageStartupMessages({
  library(ggplot2)
  library(ggrepel)
  library(leiden)
  library(stringr)
  library(hdf5r)
  #library(SoupX)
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
  #library(scCustomize)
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
  #library(SeuratWrappers)
  library(cicero)
  library(BiocParallel)
  #library(ggseqlogo)
  library(DESeq2)
  #library(Pando)
  # Set global environment parameter par-proc
  # options(future.globals.maxSize = 8000 * 1024^2)
  library(ragg)
  library(gprofiler2)
  library(SeuratData)
  set.seed(1234)
})
set.seed(1234)

# Python env
if(.Platform$OS.type == "windows") Sys.setenv(PATH= paste("C:/Users/mqadir/AppData/Local/r-miniconda/envs/r-reticulate",Sys.getenv()["PATH"],sep=";"))
py_config()

# WD
setwd(r"(C:\Users\mqadir\Box\Lab 2301\1. R_Coding Scripts\Sex Biology Study\WD)")
(WD <- getwd())


# Check package versions
packageVersion("clusterProfiler")
packageVersion("dittoSeq")
packageVersion("escape")
packageVersion("seurat")
packageVersion("signac")
packageVersion("EnrichmentBrowser")
packageVersion("monocle3")
packageVersion("cicero")
packageVersion("scDblFinder")

# 0) Make sure nothing is loaded
# Restart R first, then run everything below:

# # 1) Check if build tools are available (Rtools43 for R 4.3.x)
# if (!requireNamespace("pkgbuild", quietly = TRUE)) install.packages("pkgbuild", repos="https://cran.rstudio.com")
# if (!pkgbuild::has_build_tools(debug = TRUE)) {
#   stop("Rtools is missing. Install Rtools43 from https://cran.r-project.org/bin/windows/Rtools/ , then restart R and rerun.")
# }
# 
# # 2) Remove any installed ggplot2 and reinstall from SOURCE (will build 4.0.0)
# if ("ggplot2" %in% rownames(installed.packages())) remove.packages("ggplot2")
# install.packages("ggplot2", repos = "https://cran.rstudio.com", type = "source")
# 
# # 3) Verify version (must be >= 3.5.2; you'll likely get 4.0.0)
# packageVersion("ggplot2")

# 4) Load Seurat
library(Seurat)

# --- Packages ---
suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
  library(patchwork)   # for arranging plots in one row
})

# Look inside files
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_979_984")
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_992_986")
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_993_987")
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_TL_982")

library(rhdf5)  # if needed: install.packages("BiocManager"); BiocManager::install("rhdf5")

h5file <- "C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_979_984/feature_slice.h5"

lst <- rhdf5::h5ls(h5file, all = TRUE, recursive = TRUE)
print(head(lst, 50))                              # first 50 rows
print(tail(lst, 50))                              # last 50 rows

# helpful condensed view
as.data.frame(lst[, c("group","name","otype","dclass","dim")])


# --- Libraries ---
# (untar is base R, no extra library needed)

# --- 1) Define base path ---
base <- "C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core"

# --- 2) Find sample folders ---
samples <- list.dirs(base, full.names = TRUE, recursive = FALSE)
samples <- samples[grepl("^sample_", basename(samples))]

# --- 3) Loop over samples and extract ---
for (s in samples) {
  tarfile <- file.path(s, "binned_outputs.tar.gz")
  outdir  <- file.path(s, "binned_outputs_fahd_q")
  
  if (file.exists(tarfile)) {
    if (!dir.exists(outdir)) {
      message("Extracting: ", tarfile)
      untar(tarfile, exdir = outdir)
      message("  → Saved to: ", outdir)
    } else {
      message("Skipping ", basename(s), " (already extracted).")
    }
  } else {
    warning("No binned_outputs.tar.gz in ", s)
  }
}

# Example: look inside one sample
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_993_987/binned_outputs_fahd_q")
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_993_987/binned_outputs_fahd_q/square_008um")
list.files("C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_993_987/binned_outputs_fahd_q/square_008um/filtered_feature_bc_matrix")

# Point to the folder you gave
root_sp <- "C:/Users/QadirMirzaMuhammadFa/Box/Mouse Brain-Fahd/Bioinformatics Core/sample_979_984/binned_outputs_fahd_q/square_008um/spatial"

# 1) See what's inside
list.files(root_sp)

# 2) Check the expected files
file.exists(file.path(root_sp, "tissue_hires_image.png"))
file.exists(file.path(root_sp, "tissue_lowres_image.png"))
file.exists(file.path(root_sp, "scalefactors_json.json"))
file.exists(file.path(root_sp, "tissue_positions.csv"))
file.exists(file.path(root_sp, "tissue_positions.parquet"))
 

################################           
#


################################
## Preflight: verify files exist for each sample
################################

suppressPackageStartupMessages({
  library(arrow)
})

# --- User settings (reuse your BASE/RES_ORDER) ---
BASE             <- "D:/Mouse Brain-Fahd/Bioinformatics Core"
OUTDIR           <- file.path(BASE, "processed_seurat")
RES_ORDER        <- c("square_008um", "square_016um", "square_002um")
USE_FILTERED     <- TRUE         # filtered_feature_bc_matrix vs raw_feature_bc_matrix
REQUIRE_IMAGES   <- FALSE        # set TRUE if scalefactors + images must exist
STOP_ON_MISSING  <- TRUE         # stop() when any sample is missing required items
MAX_TREE_LINES   <- 80           # limit mini tree listing per sample

if (!dir.exists(OUTDIR)) dir.create(OUTDIR, recursive = TRUE)

# Helpers ---------------------------------------------------------------

pick_resolution_dir <- function(sample_dir, res_order = RES_ORDER) {
  for (r in res_order) {
    d <- file.path(sample_dir, "binned_outputs_fahd_q", r)
    if (dir.exists(d)) return(d)
  }
  NA_character_
}

dir_tree <- function(path, max_lines = 80) {
  if (!dir.exists(path)) return(paste0("[missing dir] ", path))
  files <- list.files(path, recursive = TRUE, full.names = TRUE)
  if (!length(files)) return(paste0("[empty dir] ", path))
  rel <- substr(files, nchar(path) + 2, nchar(files))
  rel <- head(rel, max_lines)
  paste0(path, ":\n  - ", paste(rel, collapse = "\n  - "))
}

# Preflight check logic -------------------------------------------------

check_sample <- function(sample_path, sample_name, use_filtered = TRUE, require_images = FALSE) {
  res_dir <- pick_resolution_dir(sample_path)
  if (is.na(res_dir)) {
    return(list(
      sample = sample_name,
      res_dir = NA_character_,
      exists = FALSE,
      missing_items = "No binned_outputs_fahd_q/<square_*> folder found",
      details = list()
    ))
  }
  
  sp_dir  <- file.path(res_dir, "spatial")
  mat_dir <- file.path(res_dir, if (use_filtered) "filtered_feature_bc_matrix" else "raw_feature_bc_matrix")
  
  # Accept features.tsv(.gz/.bz2) OR legacy genes.tsv(.gz/.bz2)
  feature_candidates <- file.path(mat_dir, c("features.tsv.gz","features.tsv","features.tsv.bz2",
                                             "genes.tsv.gz","genes.tsv","genes.tsv.bz2"))
  barcode_candidates <- file.path(mat_dir, c("barcodes.tsv.gz","barcodes.tsv","barcodes.tsv.bz2"))
  mtx_candidates     <- file.path(mat_dir, c("matrix.mtx.gz","matrix.mtx"))
  
  # Positions may be CSV, list CSV, or parquet (we’ll convert later if needed)
  positions_candidates <- file.path(sp_dir, c("tissue_positions.csv",
                                              "tissue_positions_list.csv",
                                              "tissue_positions.parquet"))
  
  # Optional image/scalefactor assets (only required if require_images=TRUE)
  image_candidates <- file.path(sp_dir, c("scalefactors_json.json",
                                          "tissue_hires_image.png",
                                          "tissue_lowres_image.png"))
  
  exists_list <- list(
    res_dir_exists   = dir.exists(res_dir),
    matrix_dir       = dir.exists(mat_dir),
    spatial_dir      = dir.exists(sp_dir),
    features_any     = any(file.exists(feature_candidates)),
    barcodes_any     = any(file.exists(barcode_candidates)),
    matrix_any       = any(file.exists(mtx_candidates)),
    positions_any    = any(file.exists(positions_candidates)),
    scalefactors     = file.exists(file.path(sp_dir, "scalefactors_json.json")),
    image_hires      = file.exists(file.path(sp_dir, "tissue_hires_image.png")),
    image_lowres     = file.exists(file.path(sp_dir, "tissue_lowres_image.png"))
  )
  
  # Determine missing critical files
  missing <- character()
  if (!exists_list$res_dir_exists) missing <- c(missing, "resolution_dir")
  if (!exists_list$matrix_dir)     missing <- c(missing, "matrix_dir")
  if (!exists_list$spatial_dir)    missing <- c(missing, "spatial_dir")
  if (!exists_list$features_any)   missing <- c(missing, "features.tsv|genes.tsv")
  if (!exists_list$barcodes_any)   missing <- c(missing, "barcodes.tsv")
  if (!exists_list$matrix_any)     missing <- c(missing, "matrix.mtx(.gz)")
  if (!exists_list$positions_any)  missing <- c(missing, "tissue_positions.(csv|list.csv|parquet)")
  
  # Optional images/scalefactors
  if (require_images) {
    if (!exists_list$scalefactors) missing <- c(missing, "scalefactors_json.json")
    if (!exists_list$image_hires)  missing <- c(missing, "tissue_hires_image.png")
    if (!exists_list$image_lowres) missing <- c(missing, "tissue_lowres_image.png")
  }
  
  # Build a human-readable missing string
  missing_str <- if (length(missing)) paste(missing, collapse = "; ") else ""
  
  # Mini tree (helpful when something’s missing)
  tree <- dir_tree(res_dir, max_lines = MAX_TREE_LINES)
  
  list(
    sample        = sample_name,
    res_dir       = res_dir,
    exists        = length(missing) == 0,
    missing_items = missing_str,
    details       = exists_list,
    tree          = tree
  )
}

# Discover samples ------------------------------------------------------

samples <- list.dirs(BASE, full.names = TRUE, recursive = FALSE)
samples <- samples[grepl("^sample_", basename(samples))]
sample_names <- basename(samples)
cat("Preflight scanning ", length(sample_names), " sample folders…\n", sep = "")

# Run checks ------------------------------------------------------------

results <- lapply(seq_along(samples), function(i) {
  smp_path <- samples[i]
  smp_name <- sample_names[i]
  check_sample(smp_path, smp_name, use_filtered = USE_FILTERED, require_images = REQUIRE_IMAGES)
})

# Assemble a flat summary table
preflight_df <- do.call(rbind, lapply(results, function(r) {
  data.frame(
    sample           = r$sample,
    res_dir          = ifelse(is.na(r$res_dir), NA_character_, r$res_dir),
    ok               = r$exists,
    missing_items    = r$missing_items,
    res_dir_exists   = r$details$res_dir_exists,
    matrix_dir       = r$details$matrix_dir,
    spatial_dir      = r$details$spatial_dir,
    features_any     = r$details$features_any,
    barcodes_any     = r$details$barcodes_any,
    matrix_any       = r$details$matrix_any,
    positions_any    = r$details$positions_any,
    scalefactors     = r$details$scalefactors,
    image_hires      = r$details$image_hires,
    image_lowres     = r$details$image_lowres,
    stringsAsFactors = FALSE
  )
}))

# Print and save --------------------------------------------------------

cat("\n=== Preflight summary (critical files) ===\n")
print(preflight_df, row.names = FALSE)

# Write CSV report
preflight_csv <- file.path(OUTDIR, paste0("visium_preflight_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv"))
utils::write.csv(preflight_df, preflight_csv, row.names = FALSE)
cat("\n✔ Wrote preflight CSV:\n  ", preflight_csv, "\n", sep = "")

# Also write per-sample mini trees for quick inspection
trees_txt <- file.path(OUTDIR, paste0("visium_preflight_trees_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".txt"))
cat(paste0(
  paste0("## ", vapply(results, `[[`, "", "sample"), "\n",
         vapply(results, `[[`, "", "tree"),
         "\n\n"), collapse = ""),
  file = trees_txt
)
cat("✔ Wrote directory trees:\n  ", trees_txt, "\n", sep = "")

# Stop if anything missing (unless overridden) -------------------------

if (STOP_ON_MISSING && any(!preflight_df$ok)) {
  cat("\n✖ Some samples are missing required files. Fix the items listed in 'missing_items' above.\n",
      "  - If you only have 'tissue_positions.parquet', that’s OK — the loader will auto-convert to CSV.\n",
      "  - If you don’t use images, set REQUIRE_IMAGES <- FALSE (default) so they’re not required.\n",
      "  - Check 'visium_preflight_trees_*.txt' for exact filenames present.\n", sep = "")
  stop("Preflight failed: missing critical files detected.")
} else {
  cat("\n✔ Preflight passed: all required files present (given REQUIRE_IMAGES = ", REQUIRE_IMAGES, ").\n", sep = "")
}


#########
#########


################################
## Robust Visium loader with fallback
################################

suppressPackageStartupMessages({
  library(Seurat)
  library(Matrix)
  library(qs)
  library(arrow)
  library(utils)
})

# --- assume these are already set (edit if needed) ---
BASE          <- "D:/Mouse Brain-Fahd/Bioinformatics Core"
OUTDIR        <- file.path(BASE, "processed_seurat")
RES_ORDER     <- c("square_008um","square_016um","square_002um")
USE_FILTERED   <- TRUE
MERGE_OBJECTS  <- TRUE
SKIP_IMAGES    <- TRUE  # keep TRUE to avoid image/scalefactor pitfalls
if (!dir.exists(OUTDIR)) dir.create(OUTDIR, recursive = TRUE)

# ---------- helpers ----------
pick_resolution_dir <- function(sample_dir, res_order = RES_ORDER) {
  for (r in res_order) {
    d <- file.path(sample_dir, "binned_outputs_fahd_q", r)
    if (dir.exists(d)) return(d)
  }
  NA_character_
}

ensure_positions_csv <- function(sp_dir) {
  pq  <- file.path(sp_dir, "tissue_positions.parquet")
  csv <- file.path(sp_dir, "tissue_positions.csv")
  if (file.exists(pq) && !file.exists(csv)) {
    tp <- arrow::read_parquet(pq)
    names(tp) <- tolower(names(tp))
    if ("barcode_id" %in% names(tp)) names(tp)[names(tp)=="barcode_id"] <- "barcode"
    if ("pxl_row_in_full_res" %in% names(tp)) names(tp)[names(tp)=="pxl_row_in_full_res"] <- "pxl_row_in_fullres"
    if ("pxl_col_in_full_res" %in% names(tp)) names(tp)[names(tp)=="pxl_col_in_full_res"] <- "pxl_col_in_fullres"
    write.csv(tp, csv, row.names = FALSE, quote = TRUE)
    message("✔ Wrote CSV from parquet: ", csv)
  }
  invisible(NULL)
}

# pick an existing file from candidates
pick_existing <- function(paths) {
  hit <- paths[file.exists(paths)]
  if (length(hit) < 1) return(NA_character_)
  hit[[1]]
}

# Manual loader: read matrix + features/barcodes, read positions, build Seurat
manual_load_visium <- function(res_dir, slice_name, use_filtered = TRUE) {
  mat_dir <- file.path(res_dir, if (use_filtered) "filtered_feature_bc_matrix" else "raw_feature_bc_matrix")
  sp_dir  <- file.path(res_dir, "spatial")
  ensure_positions_csv(sp_dir)
  
  mtx   <- pick_existing(file.path(mat_dir, c("matrix.mtx.gz","matrix.mtx")))
  feats <- pick_existing(file.path(mat_dir, c("features.tsv.gz","features.tsv","features.tsv.bz2",
                                              "genes.tsv.gz","genes.tsv","genes.tsv.bz2")))
  bc    <- pick_existing(file.path(mat_dir, c("barcodes.tsv.gz","barcodes.tsv","barcodes.tsv.bz2")))
  stopifnot(!is.na(mtx), !is.na(feats), !is.na(bc))
  
  counts <- ReadMtx(mtx = mtx, features = feats, cells = bc, cell.column = 1, feature.column = 2)
  # Seurat expects gene symbols in rownames; if features file has ENSG + name, feature.column=2 handles it.
  
  # positions: prefer tissue_positions.csv; otherwise list CSV
  pos_csv  <- file.path(sp_dir, "tissue_positions.csv")
  pos_list <- file.path(sp_dir, "tissue_positions_list.csv")
  if (file.exists(pos_csv)) {
    pos <- read.csv(pos_csv, header = TRUE, stringsAsFactors = FALSE)
    # common headers: barcode, in_tissue, array_row, array_col, pxl_row_in_fullres, pxl_col_in_fullres
    if (!"barcode" %in% names(pos)) {
      # some pipelines write 'barcode_id'
      if ("barcode_id" %in% names(pos)) names(pos)[names(pos)=="barcode_id"] <- "barcode"
    }
  } else if (file.exists(pos_list)) {
    pos <- read.csv(pos_list, header = FALSE, stringsAsFactors = FALSE)
    names(pos) <- c("barcode","in_tissue","array_row","array_col","pxl_row_in_fullres","pxl_col_in_fullres")
  } else {
    stop("No tissue_positions.csv or tissue_positions_list.csv in: ", sp_dir)
  }
  
  # Align barcodes
  bc_in_counts <- colnames(counts)
  pos <- pos[pos$barcode %in% bc_in_counts, , drop = FALSE]
  # Ensure order of meta matches counts
  pos <- pos[match(bc_in_counts, pos$barcode), , drop = FALSE]
  
  # If any barcodes missing positions, mark and drop them from counts for safety
  missing_pos <- is.na(pos$barcode)
  if (any(missing_pos)) {
    keep <- !missing_pos
    counts <- counts[, keep, drop = FALSE]
    pos <- pos[keep, , drop = FALSE]
  }
  
  obj <- CreateSeuratObject(counts = counts, assay = "Spatial", project = slice_name)
  # add meta
  md <- obj@meta.data
  md$barcode <- rownames(md)
  # merge position columns (safe join by barcode)
  pos2 <- pos[, setdiff(colnames(pos), character(0)), drop = FALSE]
  rownames(pos2) <- pos2$barcode
  shared <- intersect(rownames(md), rownames(pos2))
  md[shared, setdiff(colnames(pos2), "barcode")] <- pos2[shared, setdiff(colnames(pos2), "barcode")]
  obj@meta.data <- md
  
  # store coordinates in the expected meta names if present
  coord_cols <- c("pxl_row_in_fullres","pxl_col_in_fullres")
  if (all(coord_cols %in% colnames(obj@meta.data))) {
    colnames(obj@meta.data)[match(coord_cols, colnames(obj@meta.data))] <- c("imagerow","imagecol")
  }
  obj
}

# Primary loader: try Seurat's Load10X_Spatial, else fallback to manual
load_visium_with_fallback <- function(res_dir, slice_name, use_filtered = TRUE, skip_images = TRUE) {
  # Try Seurat path first
  seurat_try <- try({
    sp_dir <- file.path(res_dir, "spatial")
    ensure_positions_csv(sp_dir)
    filename <- if (file.exists(file.path(sp_dir, "tissue_positions.csv"))) {
      "tissue_positions.csv"
    } else if (file.exists(file.path(sp_dir, "tissue_positions_list.csv"))) {
      "tissue_positions_list.csv"
    } else {
      "tissue_positions.csv"
    }
    # image = FALSE avoids requiring PNG/JSON
    Load10X_Spatial(
      data.dir      = res_dir,
      filename      = filename,
      assay         = "Spatial",
      slice         = slice_name,
      filter.matrix = use_filtered,
      image         = !skip_images
    )
  }, silent = TRUE)
  
  if (!inherits(seurat_try, "try-error")) return(seurat_try)
  
  message("⚠ Load10X_Spatial failed for ", slice_name, " — falling back to manual loader.\n  Reason: ",
          as.character(seurat_try))
  
  # Fallback path
  manual_load_visium(res_dir, slice_name, use_filtered = use_filtered)
}

# ---------- main ----------
samples <- list.dirs(BASE, full.names = TRUE, recursive = FALSE)
samples <- samples[grepl("^sample_", basename(samples))]
sample_names <- basename(samples)
cat("Found ", length(sample_names), " sample folders.\n", sep = "")

status <- data.frame(
  sample      = character(),
  res_dir     = character(),
  used_matrix = character(),
  n_features  = integer(),
  n_spots     = integer(),
  saved       = character(),
  loader      = character(),
  error       = character(),
  stringsAsFactors = FALSE
)

objs <- list()
pb <- utils::txtProgressBar(min = 0, max = length(sample_names), style = 3)

for (i in seq_along(sample_names)) {
  smp     <- sample_names[i]
  smp_dir <- file.path(BASE, smp)
  res_dir <- pick_resolution_dir(smp_dir)
  
  if (is.na(res_dir)) {
    status <- rbind(status, data.frame(
      sample=smp, res_dir=NA, used_matrix=NA,
      n_features=NA, n_spots=NA, saved=NA,
      loader=NA, error="No binned_outputs_fahd_q/<square_*> found",
      stringsAsFactors = FALSE
    ))
    utils::setTxtProgressBar(pb, i); next
  }
  
  # Try robust loader
  obj <- NULL; used_loader <- NA; err_txt <- NA
  obj <- try({
    message("→ Loading ", smp, " from: ", res_dir, " [", if (USE_FILTERED) "filtered" else "raw", "]")
    load_visium_with_fallback(res_dir, slice_name = smp, use_filtered = USE_FILTERED, skip_images = SKIP_IMAGES)
  }, silent = TRUE)
  
  if (inherits(obj, "try-error")) {
    err_txt <- substr(as.character(obj), 1, 2000)
  }
  
  if (inherits(obj, "Seurat")) {
    used_loader <- if (grepl("falling back", paste0(capture.output(obj), collapse=" "))) "fallback" else "auto"
  } else if (!inherits(obj, "try-error")) {
    # If obj constructed by fallback, it’s also class Seurat
    used_loader <- "fallback"
  }
  
  if (!inherits(obj, "Seurat")) {
    status <- rbind(status, data.frame(
      sample=smp, res_dir=res_dir, used_matrix=if (USE_FILTERED) "filtered" else "raw",
      n_features=NA, n_spots=NA, saved=NA,
      loader=used_loader, error=err_txt,
      stringsAsFactors = FALSE
    ))
    utils::setTxtProgressBar(pb, i); next
  }
  
  # annotate minimal useful meta
  obj$sample_folder <- smp
  obj$platform      <- "10x Visium-FFPE"
  obj$data_dir      <- res_dir
  
  out_qs <- file.path(
    OUTDIR,
    paste0(smp, "_", basename(res_dir),
           if (USE_FILTERED) "_filtered" else "_raw", ".qs")
  )
  qsave(obj, out_qs)
  
  status <- rbind(status, data.frame(
    sample=smp, res_dir=res_dir, used_matrix=if (USE_FILTERED) "filtered" else "raw",
    n_features=nrow(obj), n_spots=ncol(obj), saved=out_qs,
    loader=ifelse(is.na(used_loader), "auto", used_loader), error=NA,
    stringsAsFactors = FALSE
  ))
  
  objs[[smp]] <- obj
  utils::setTxtProgressBar(pb, i)
}
close(pb)

cat("\n\n=== Load summary ===\n")
print(status, row.names = FALSE)

log_csv <- file.path(OUTDIR, paste0("visium_load_log_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv"))
write.csv(status, log_csv, row.names = FALSE)
message("✔ Wrote load log: ", log_csv)

# Merge if 2+ succeeded
ok_idx <- which(!is.na(status$saved) & is.na(status$error))
if (MERGE_OBJECTS && length(ok_idx) >= 2) {
  cat("\nMerging ", length(ok_idx), " objects…\n", sep = "")
  visium_combined <- Reduce(function(a, b) merge(a, b), objs[ok_idx])
  out_combined <- file.path(
    OUTDIR, paste0("visium_combined_", if (USE_FILTERED) "filtered" else "raw", ".qs")
  )
  qsave(visium_combined, out_combined)
  cat("✔ Saved combined object:\n  ", out_combined, "\n", sep = "")
} else if (MERGE_OBJECTS && length(ok_idx) == 1) {
  cat("\nOnly one object loaded successfully; skipping merge.\n")
} else if (!MERGE_OBJECTS) {
  cat("\nMerging disabled by MERGE_OBJECTS=FALSE.\n")
}

# Lets go
visium_combined
DefaultAssay(visium_combined) <- "Spatial"
dim(visium_combined)                    # features × spots
table(visium_combined$sample_folder)    # per-sample spot counts
head(Layers(visium_combined), 10)       # see count layers present

##############################################
## Attach Visium images to `visium_combined`
## - One image per sample (key: "img_<sample>_")
## - Uses current cell names + imagerow/imagecol
##############################################
visium_combined <- qread(r"(D:\Mouse Brain-Fahd\Bioinformatics Core\processed_seurat\visium_combined_filtered.qs)")

##############################################
## Attach Visium images to a merged Seurat object
## - Seurat 5.2.x compatible
## - One image per sample (names like "imgsample993987")
## - Uses CURRENT meta (imagerow/imagecol) from `visium_combined`
## - Strict by default; optional coords-only fallback
##############################################

suppressPackageStartupMessages({
  library(Seurat)     # 5.2.1
  library(jsonlite)   # read scalefactors JSON
  library(png)        # read tissue PNG
})

# ─────────────────────────────────────────────
# SETTINGS — edit BASE / RES_ORDER if needed
# ─────────────────────────────────────────────
BASE      <- if (exists("BASE")) BASE else "D:/Mouse Brain-Fahd/Bioinformatics Core"
RES_ORDER <- if (exists("RES_ORDER")) RES_ORDER else c("square_008um","square_016um","square_002um")

# Behavior toggles
REQUIRE_REAL_IMAGES <- TRUE   # TRUE: stop if PNG/scalefactors missing
ALLOW_PNG_FREE_FOV  <- FALSE  # TRUE: if assets missing, attach coords-only (no background)

# ─────────────────────────────────────────────
# Small utilities
# ─────────────────────────────────────────────

# Seurat keys must be [A-Za-z0-9]+_
sanitize_key  <- function(x) paste0(gsub("[^A-Za-z0-9]", "", x), "_")
# Image list names (no trailing underscore), alphanumeric only
sanitize_name <- function(x) gsub("[^A-Za-z0-9]", "", x)

# Some Seurat builds want CreateFOV(coords=...), some coordinates=...
.has_formal <- function(fn, nm) nm %in% names(formals(fn))
.fov_arg_name <- local({
  nm <- "coords"
  if (!.has_formal(CreateFOV, "coords") && .has_formal(CreateFOV, "coordinates")) nm <- "coordinates"
  nm
})

# Which adder exists?
.HAS_ADD_IMAGES <- "AddImages" %in% getNamespaceExports("Seurat")
.HAS_ADD_IMAGE  <- "AddImage"  %in% getNamespaceExports("Seurat")

# ─────────────────────────────────────────────
# Path helpers
# ─────────────────────────────────────────────

# Pick the first available resolution dir for a sample (RES_ORDER priority)
pick_resolution_dir <- function(sample_dir, res_order = RES_ORDER) {
  for (r in res_order) {
    d <- file.path(sample_dir, "binned_outputs_fahd_q", r)
    if (dir.exists(d)) return(d)
  }
  NA_character_
}

# Read 10x scalefactors → list expected by Seurat FOVs
read_scalefactors <- function(sp_dir) {
  sf_path <- file.path(sp_dir, "scalefactors_json.json")
  if (!file.exists(sf_path)) return(NULL)
  sf <- jsonlite::fromJSON(sf_path)
  list(
    hires    = sf$tissue_hires_scalef,
    lowres   = sf$tissue_lowres_scalef,
    spot     = sf$spot_diameter_fullres,  # used as centroid radius
    fiducial = NA
  )
}

# ─────────────────────────────────────────────
# Build one sample’s FOV (centroids; optional PNG background)
# ─────────────────────────────────────────────
.build_centroid_fov <- function(seu, sample_name, sp_dir, use_png = TRUE) {
  # 1) ensure sample rows exist in the merged object
  if (is.null(seu$sample_folder)) stop("`sample_folder` missing in meta.data.")
  idx <- which(seu$sample_folder == sample_name)
  if (!length(idx)) stop("No cells found in visium_combined for sample: ", sample_name)
  
  md <- seu@meta.data[idx, , drop = FALSE]
  if (!all(c("imagerow","imagecol") %in% colnames(md))) {
    stop("Missing imagerow/imagecol in meta for sample: ", sample_name)
  }
  
  # 2) CURRENT numeric coordinates (required column names)
  coords_df <- data.frame(
    imagerow = as.numeric(md$imagerow),
    imagecol = as.numeric(md$imagecol),
    row.names = rownames(md),
    check.names = FALSE
  )
  if (any(!is.finite(coords_df$imagerow)) || any(!is.finite(coords_df$imagecol))) {
    stop("Non-finite coordinates detected for sample: ", sample_name)
  }
  
  # 3) scalefactors (spot diameter = centroid radius)
  scalers <- read_scalefactors(sp_dir)
  if (is.null(scalers)) stop("Missing scalefactors_json.json in: ", sp_dir)
  
  # 4) optional PNG background (hi-res)
  raster_bg <- NULL
  if (use_png) {
    hires_png <- file.path(sp_dir, "tissue_hires_image.png")
    if (!file.exists(hires_png)) stop("Missing tissue_hires_image.png in: ", sp_dir)
    raster_bg <- as.raster(png::readPNG(hires_png))
  }
  
  # 5) CreateFOV with the correct argument name (coords vs coordinates)
  key_raw <- paste0("img_", sample_name, "_")
  key_ok  <- sanitize_key(key_raw)
  
  arglist <- list(
    type          = "centroids",
    radius        = scalers$spot,
    assay         = "Spatial",
    key           = key_ok,
    image         = raster_bg,
    scale.factors = scalers
  )
  arglist[[.fov_arg_name]] <- coords_df  # either coords= or coordinates=
  do.call(CreateFOV, arglist)
}

# Coords-only fallback (no PNG), still spatially correct
.build_png_free_fov <- function(seu, sample_name, sp_dir) {
  .build_centroid_fov(seu, sample_name, sp_dir, use_png = FALSE)
}

# ─────────────────────────────────────────────
# Attach an image/FOV to the Seurat object
# ─────────────────────────────────────────────
.attach_image_obj <- function(seu, fov, name = NULL) {
  if (is.null(name)) {
    # derive a clean image name from the key (drop trailing underscore)
    name <- sanitize_name(sub("_$", "", Key(fov)))
  } else {
    # ensure key and name are valid and consistent
    Key(fov) <- sanitize_key(name)
    name     <- sanitize_name(name)
  }
  
  if (.HAS_ADD_IMAGES) {
    seu <- AddImages(seu, images = setNames(list(fov), name))
  } else if (.HAS_ADD_IMAGE) {
    seu <- AddImage(seu, image = fov, name = name)
  } else {
    # S4 fallback
    seu@images[[name]] <- fov
  }
  seu
}

# ─────────────────────────────────────────────
# MAIN: attach images for all samples in `visium_combined`
# ─────────────────────────────────────────────
attach_images_to_combined <- function(seu,
                                      base_dir     = BASE,
                                      res_order    = RES_ORDER,
                                      require_real = REQUIRE_REAL_IMAGES,
                                      allow_fov    = ALLOW_PNG_FREE_FOV) {
  stopifnot(inherits(seu, "Seurat"))
  if (is.null(seu$sample_folder)) stop("`sample_folder` not found in meta.data.")
  samples <- unique(seu$sample_folder)
  
  for (smp in samples) {
    message("\nAttaching image for sample: ", smp)
    
    # locate this sample’s spatial folder
    sample_dir <- file.path(base_dir, smp)
    res_dir <- pick_resolution_dir(sample_dir, res_order = res_order)
    if (is.na(res_dir)) stop("No resolution dir for sample: ", smp)
    sp_dir <- file.path(res_dir, "spatial")
    if (!dir.exists(sp_dir)) stop("Missing spatial/ dir for sample: ", smp, " at ", sp_dir)
    
    # build an FOV (strict or fallback)
    fov <- NULL
    if (require_real) {
      fov <- .build_centroid_fov(seu, smp, sp_dir, use_png = TRUE)
    } else {
      fov <- try(.build_centroid_fov(seu, smp, sp_dir, use_png = TRUE), silent = TRUE)
      if (inherits(fov, "try-error")) {
        if (allow_fov) {
          message("  ℹ Real PNG/scalefactors missing — attaching coords-only FOV for ", smp)
          fov <- .build_png_free_fov(seu, smp, sp_dir)
        } else {
          stop("Real images missing and ALLOW_PNG_FREE_FOV=FALSE. Error: ", as.character(fov))
        }
      }
    }
    
    # add to the Seurat object (keeps multiple images, one per sample)
    img_name <- paste0("img_", smp)
    seu <- .attach_image_obj(seu, fov, name = img_name)
    message("  ✔ Attached image as name: ", sanitize_name(img_name),
            " (key: ", Key(fov), ")")
  }
  
  # NOTE: some Seurat builds don’t export DefaultImage<-
  # Just pass `images="..."` when plotting (see examples below).
  seu
}

# ─────────────────────────────────────────────
# RUN on your object
# ─────────────────────────────────────────────
stopifnot(exists("visium_combined"), inherits(visium_combined, "Seurat"))

visium_combined <- attach_images_to_combined(
  visium_combined,
  base_dir     = BASE,
  res_order    = RES_ORDER,
  require_real = REQUIRE_REAL_IMAGES,
  allow_fov    = ALLOW_PNG_FREE_FOV
)

# ─────────────────────────────────────────────
# Sanity + example plotting
# ─────────────────────────────────────────────
Images(visium_combined)          # list image names (e.g., "imgsample993987")
# Pick one explicitly when plotting:
# SpatialDimPlot(visium_combined, images = "imgsample993987", pt.size.factor = 1.2)
# SpatialFeaturePlot(visium_combined, features = rownames(visium_combined)[1],
#                    images = "imgsample993987", pt.size.factor = 1.0)

qs::qsave(
  visium_combined,
  file = file.path(BASE, "processed_seurat", "visium_combined_filtered_with_images.qs")
)

suppressPackageStartupMessages({
  library(Seurat)
  library(Matrix)
  library(qs)
  library(harmony)
})

# ── settings ───────────────────────────────────────────────────────────────────
ASSAY      <- "Spatial"
BATCH_VAR  <- "sample_folder"
MODE       <- "FAST"   # "FAST" (LogNormalize) or "SCT"
N_HVGS     <- 3000
NPCA       <- 50
HARMONY_DIMS <- 1:50
UMAP_DIMS    <- 1:50
RESOLUTION   <- 0.5

# FFPE-friendly, simple thresholds (per-sample)
FLOOR_MIN_FEATURES <- 100   # absolute floor for nFeature
FLOOR_MIN_COUNTS   <- 200   # absolute floor for nCount
LOWER_Q            <- 0.02  # 2nd percentile per-sample

BASE <- if (exists("BASE")) BASE else "D:/Mouse Brain-Fahd/Bioinformatics Core"
OUT  <- file.path(BASE, "processed_seurat", "visium_combined_qc_harmony.qs")

# ── prechecks ──────────────────────────────────────────────────────────────────
stopifnot(exists("visium_combined"), inherits(visium_combined, "Seurat"))
if (!(ASSAY %in% Assays(visium_combined))) stop("Assay '", ASSAY, "' not in object.")
DefaultAssay(visium_combined) <- ASSAY
if (is.null(visium_combined[[BATCH_VAR]])) stop("Batch variable '", BATCH_VAR, "' missing in meta.data.")

# ── ensure numeric meta (prevents your comparison error) ───────────────────────
to_num <- function(x) suppressWarnings(as.numeric(as.character(x)))
for (nm in c("nFeature_Spatial","nCount_Spatial","percent.mt","percent.ribo","in_tissue")) {
  if (nm %in% colnames(visium_combined@meta.data)) {
    visium_combined[[nm]] <- to_num(visium_combined[[nm]])
  }
}

# If percent.mt/percent.ribo missing, that’s fine — we won’t filter on them for FFPE.

# ── simple, robust FFPE QC ─────────────────────────────────────────────────────
# Per-sample: keep spots above max(floor, 2nd percentile) for nCount & nFeature.
samples <- unique(visium_combined[[BATCH_VAR]])
qc_flag <- rep(TRUE, ncol(visium_combined)); names(qc_flag) <- colnames(visium_combined)

for (smp in samples) {
  idx  <- which(visium_combined[[BATCH_VAR]] == smp)
  mdat <- visium_combined@meta.data[idx, , drop = FALSE]
  
  # guard: if meta columns missing, stop with clear msg
  if (!all(c("nFeature_Spatial","nCount_Spatial") %in% colnames(mdat))) {
    stop("Missing nFeature_Spatial/nCount_Spatial in metadata.")
  }
  
  nfeat <- mdat$nFeature_Spatial
  ncnt  <- mdat$nCount_Spatial
  
  # numeric safety
  nfeat[!is.finite(nfeat)] <- NA
  ncnt[ !is.finite(ncnt) ] <- NA
  
  # per-sample 2nd percentile with absolute floors
  min_feat <- max(FLOOR_MIN_FEATURES, as.numeric(quantile(nfeat, probs = LOWER_Q, na.rm = TRUE)))
  min_cnt  <- max(FLOOR_MIN_COUNTS,   as.numeric(quantile(ncnt,  probs = LOWER_Q, na.rm = TRUE)))
  
  keep <- (nfeat >= min_feat) & (ncnt >= min_cnt)
  
  # respect in_tissue if present (0/1 in many FFPE pipelines)
  if ("in_tissue" %in% colnames(mdat)) {
    keep <- keep & (mdat$in_tissue > 0 | is.na(mdat$in_tissue))  # NA treated as keep to be lenient
  }
  
  qc_flag[idx] <- keep
  message(sprintf("[QC] %s: keep %s / %s (min nFeature=%d, min nCount=%d)",
                  smp, sum(keep, na.rm=TRUE), length(idx), as.integer(min_feat), as.integer(min_cnt)))
}

visium_combined$QC_pass <- qc_flag
message(sprintf("[QC] Overall kept %s / %s spots (%.1f%%).",
                sum(qc_flag, na.rm=TRUE), length(qc_flag),
                100 * mean(qc_flag, na.rm=TRUE)))

# subset to passing spots
visium_combined <- subset(visium_combined, subset = QC_pass)

# ── normalization + HVGs ───────────────────────────────────────────────────────
if (MODE == "SCT") {
  message("[NORM] SCTransform(v2)...")
  visium_combined <- SCTransform(
    visium_combined,
    assay = ASSAY,
    new.assay.name = "SCT",
    variable.features.n = N_HVGS,
    verbose = TRUE
    # method = "glmGamPoi"  # optional if installed for speed
  )
  DefaultAssay(visium_combined) <- "SCT"
} else {
  message("[NORM] FAST: LogNormalize + HVGs + ScaleData on HVGs...")
  visium_combined <- NormalizeData(visium_combined, normalization.method = "LogNormalize", scale.factor = 1e4, verbose = TRUE)
  visium_combined <- FindVariableFeatures(visium_combined, selection.method = "vst", nfeatures = N_HVGS, verbose = TRUE)
  visium_combined <- ScaleData(visium_combined, features = VariableFeatures(visium_combined), verbose = TRUE, block.size = 3000)
}

# ── PCA ────────────────────────────────────────────────────────────────────────
visium_combined <- RunPCA(
  visium_combined,
  features = VariableFeatures(visium_combined),
  npcs = NPCA,
  verbose = TRUE
)

# ── Harmony (batch = sample_folder) ────────────────────────────────────────────
visium_combined <- RunHarmony(
  object = visium_combined,
  group.by.vars = BATCH_VAR,
  reduction = "pca",
  dims.use = HARMONY_DIMS,
  assay.use = DefaultAssay(visium_combined),
  verbose = TRUE
)

# ── UMAP + neighbors + clusters on Harmony ────────────────────────────────────
visium_combined <- RunUMAP(visium_combined, reduction = "harmony", dims = UMAP_DIMS, verbose = TRUE)
suppressPackageStartupMessages({ library(Seurat); library(future); library(qs) })

## ---- run ONLY after your RunUMAP(...) call ----
## keep everything sequential to avoid future.globals limits
old_plan <- future::plan(sequential)
on.exit(future::plan(old_plan), add = TRUE)
options(future.globals.maxSize = Inf)

## 1) Build SNN on Harmony (if not already present)
if (!any(grepl("_snn$", SeuratObject::Graphs(visium_combined)))) {
  visium_combined <- FindNeighbors(
    visium_combined,
    reduction = "harmony",
    dims      = UMAP_DIMS,
    nn.method = "annoy",   # scalable; Seurat v5 ignores extra Annoy args
    verbose   = TRUE
  )
}

## 2) Cluster using the SNN we just made (Louvain = algorithm 1)
snn_name <- grep("_snn$", SeuratObject::Graphs(visium_combined), value = TRUE)[1]
stopifnot(!is.na(snn_name))
visium_combined <- FindClusters(
  visium_combined,
  graph.name  = snn_name,
  algorithm   = 1,           # or 3 = SLM
  resolution  = RESOLUTION,
  random.seed = 1337,
  verbose     = TRUE
)

## 3) quick sanity check (does NOT rerun UMAP)
clust_ids <- Idents(visium_combined)
message(sprintf("clusters found: %d", length(unique(clust_ids))))
print(sort(table(clust_ids), decreasing = TRUE)[1:10])

## 4) save (uses your OUT path)
qs::qsave(visium_combined, OUT)
message("\n✔ Saved integrated object:\n  ", OUT)
