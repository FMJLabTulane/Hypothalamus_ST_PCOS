# FMJLab Visium HD Spatial Transcriptomics Compendium

**Author:** Fahd Qadir | FMJLab
**Paper:** "Enter name of paper here"
**Original code date:** 2022-03-23 | **Environment revision:** 2026-10-26
**Language / platform:** R (current release) on Windows, plus an isolated R 4.3.3 reader

Analysis code for a Visium HD (8 µm binned) study of the mouse hypothalamus. The study compares treatment groups (ctrl, E2, DHT, DHTE2), with emphasis on KNDy-like (Tac2/Pdyn/Kiss1) neurons. The compendium covers environment setup, legacy-object conversion, data loading, QC, annotation, composition, regional analysis, DGE, ORA and figure generation.

---

## Table of Contents
1. [Overview](#1-overview)
2. [Repository Layout](#2-repository-layout)
3. [Requirements](#3-requirements)
4. [Quick Start](#4-quick-start)
5. [Configuration Switches](#5-configuration-switches)
6. [Pipeline Modules](#6-pipeline-modules)
7. [Experimental Design](#7-experimental-design)
8. [Statistical Methods and Caveats](#8-statistical-methods-and-caveats)
9. [Outputs](#9-outputs)
10. [Reproducibility](#10-reproducibility)
11. [Troubleshooting](#11-troubleshooting)
12. [Citation, License, Contact](#12-citation-license-contact)

---

## 1. Overview

| Item | Detail |
|---|---|
| Platform | 10x Genomics Visium HD, Space Ranger 8 µm square-binned output |
| Species / tissue | Mouse brain (hypothalamus: ARC, PVN/SON, LHA) |
| Core object | Seurat object (`merged_filt_KNDy_reclassified`) |
| Serialization | `.qs2` (current); legacy `.qs` converted once |
| Groups | ctrl, E2, DHT, DHTE2 |
| Samples | 4 capture areas covering 5 or more animals (e.g., mice 979, 984, 986, 992, 993, 987, TL982) |

**Design principles**
- Original `.qs` files are never modified or overwritten.
- Existing `.qs2` outputs are never overwritten.
- Legacy `qs` is never installed into the analysis R library.
- Every step validates inputs and fails with an explicit message.
- Outputs are written as PDF (vector) and PNG (300–900 dpi).

---

## 2. Repository Layout
FMJLab_Compendium/
├── README.md
├── 00_environment/
│ └── fmjlab_compendium.R # install / verify / load / qs→qs2
├── 01_load/
│ ├── step1_setup_validate.R # paths, file checks, output dirs
│ ├── step2_inspect_data.R # coordinate-format diagnostics
│ ├── step3_load_single_sample.R # single-sample test load
│ └── load_all_samples.R # all binned HD samples → Seurat
├── 02_annotation_composition/
│ ├── celltype_composition.R # per-condition / per-mouse composition
│ ├── marker_dotplots.R # curated marker sets
│ └── kndy_distribution.R # KNDy-like cell distribution
├── 03_spatial_visualization/
│ ├── gene_overlay_rgb.R # two-gene RGB overlay + 2D legend
│ ├── expression_distribution.R # gene1 / gene2 / co-expression by group
│ ├── segmentation_plots.R # polygon bin plots
│ └── lha_multicolor_markers.R # Hcrt, Pmch, Nts, Gal, Cartpt
├── 04_dge_ora/
│ ├── pairwise_dge.R # FindMarkers per cell type × contrast
│ ├── region_dge_pvn.R # PVN polygon-defined DGE
│ └── ora_go_kegg.R # clusterProfiler / gProfiler ORA
└── outputs/ # plots, objects, tables, logs

text

---

## 3. Requirements

### Software
- Windows 10/11 (legacy-reader setup is Windows-only)
- Current R release, plus **R 4.3.3** as an isolated legacy reader
- **Rtools** for the current R (GitHub packages) and **Rtools43** (legacy `qs` build)
- Recommended: 64 GB+ RAM for merged Visium HD objects

### Package groups
| Group | Packages |
|---|---|
| Core single-cell and spatial | Seurat, SeuratObject, harmony, Signac, SoupX, leiden, SeuratWrappers, SingleCellExperiment, SpatialExperiment |
| QC / doublets | scDblFinder, DoubletFinder, DropletUtils |
| Serialization | qs2, arrow, hdf5r, BPCells |
| Trajectory / regulatory | monocle3, cicero, Pando, chromVAR, motifmatchr, TFBSTools, JASPAR2020 |
| DE / enrichment | DESeq2, limma, edgeR, MAST, glmGamPoi, clusterProfiler, DOSE, gprofiler2, org.Mm.eg.db / org.Hs.eg.db, GOSemSim, escape |
| Visualization | ggplot2, ggrepel, cowplot, patchwork, viridis, RColorBrewer, ComplexHeatmap, circlize, Nebulosa, dittoSeq, EnhancedVolcano, clustree, ggridges, plotly, ragg |
| Data / infrastructure | dplyr, tidyr, tidyverse, data.table, Matrix, future, BiocParallel, reticulate, devtools, remotes, pkgbuild |

**Install order:** BPCells before monocle3. GitHub sources are bnprks/BPCells, cole-trapnell-lab/monocle3, chris-mcginnis-ucsf/DoubletFinder, quadbio/Pando, cole-trapnell-lab/cicero-release and satijalab/seurat-wrappers.

The legacy reader uses `qs` 0.27.3 and `stringfish` 0.15.8, built from source in the isolated library only.

---

## 4. Quick Start

### Existing machine (packages already installed)
```r
source("fmjlab_compendium.R")   # RUN_INSTALL = FALSE (default)
```
This verifies packages, loads the analysis environment, then converts and loads the object.

### Fresh machine
1. Open a **fresh, interactive** R session.
2. Edit the top of the script:
   ```r
   RUN_INSTALL        <- TRUE
   ALLOW_LEGACY_SETUP <- TRUE
   ```
3. Run `source("fmjlab_compendium.R")`.
4. Complete each Windows installer (R 4.3.3, Rtools43) when prompted. Leave the registry and file-association options **unchecked**.
5. Reset both switches to `FALSE`.

### Data-loading workflow
```r
source("step1_setup_validate.R")      # validate paths and files
source("step2_inspect_data.R")        # check coordinate format
source("step3_load_single_sample.R")  # test one sample
source("load_all_samples.R")          # build all samples
```

---

## 5. Configuration Switches

| Variable | Default | Function |
|---|---|---|
| `RUN_INSTALL` | `FALSE` | Install missing CRAN, Bioconductor and GitHub packages |
| `RUN_VERIFY` | `TRUE` | Load every package in a clean subprocess and report versions |
| `RUN_LOAD` | `TRUE` | Attach analysis libraries |
| `RUN_CONVERSION` | `TRUE` | Convert `.qs` to `.qs2` and load the object |
| `ALLOW_LEGACY_SETUP` | `FALSE` | Permit installing R 4.3.3 and Rtools43 |
| `REUSE_EXISTING_QS2` | `TRUE` | Reuse an existing `.qs2` without checking whether the source changed |
| `LOAD_OBJECT_CLASSES` | `TRUE` | Preload object-class namespaces before reading |
| `TRANSFER_TEMP_DIR` | `tempdir()` | Location of the uncompressed RDS transfer; point to a drive with space |

Global options: `timeout = 1800`, `Ncpus = 4`, `set.seed(1234)`, and `future.globals.maxSize = Inf` (removes the size guard but adds no RAM).

**Edit these paths before running:**
```r
input_file <- "E:/ST_hypo_study/Bioinformatics Core/visium_analysis_output/objects/merged_filt_KNDy_reclassified.qs"
basedir    <- "F:/Mouse Brain-Fahd/Bioinformatics Core"
```

---

## 6. Pipeline Modules

### 6.1 Environment and `.qs` → `.qs2` conversion
1. Verify all packages (`OK` / `FAILED` table with versions).
2. Probe the legacy R 4.3.x reader with a save/read round-trip test.
3. Read the `.qs` in a background R 4.3.3 process and write an uncompressed RDS transfer.
4. Load the transfer in current R and save a staged `.qs2`.
5. Re-read the `.qs2` and check that its class matches the original.
6. Rename the staged file to the final path. Original files are untouched.

### 6.2 Data loading (Steps 1–3 and batch loader)
- Validates `filtered_feature_bc_matrix.h5`, `spatial/tissue_positions_list.csv`, `scalefactors_json.json` and the tissue image.
- Creates `plots/`, `objects/`, `tables/` and `logs/`.
- Detects the coordinate format (headerless binned-HD list vs. standard `tissue_positions.csv`).
- Reads the H5 matrix into a sparse matrix, makes duplicate gene names unique and keeps in-tissue barcodes.
- Standardizes `pxl_row/col_in_fullres` to `imagerow/imagecol`.
- Builds a Seurat object with a `Spatial` assay and attaches the image through a temporary folder.
- Saves `step1_environment.RData` and `step2_inspection.RData` to `logs/`.

### 6.3 Composition and annotation
- Reports counts, proportions and percent for every cell type per condition and per mouse.
- Uses a fixed cell-type order and palette (AGRP, POMC, KNDy-like, Magnocellular, Orexin/MCH, MCH, Glut, GABA, CCK, PVALB, Astro, Oligo, OPC, Micro, Endo, Ependymal, Choroid plexus).
- Produces marker-set dot plots (mean linear expression and % detected) and a per-mouse bubble plot where empty outlines mean zero bins.
- Checks that every mouse ID maps to a single treatment.

### 6.4 Spatial visualization
- **Two-gene RGB overlay:** per-bin colors from min–max-normalized expression, with a global 2D quantitative legend.
- **Expression distribution by group:** gene1 only, gene2 only, co-expressing and neither, pooled across replicates. Example: `Ar` vs `Esr1`.
- **Polygon bin plots:** square polygons sized from the median nearest-bin spacing, with transparent backgrounds.
- **LHA multicolor markers:** Hcrt, Pmch, Nts, Gal and Cartpt, with a cached expression table (`REBUILD_CACHE`), a 0.99 display quantile and an image-bundle validator. Run this one interactively.

### 6.5 Differential expression and enrichment
- **DGE:** `Seurat::FindMarkers`, Wilcoxon, LogNormalize (scale factor 10,000), `logfc.threshold = 0`, with minimum-bin, minimum-mouse and `min.pct` eligibility filters.
- **Per-cell-type DGE:** every pairwise treatment contrast, with optional downsampling (`max_cells_per_group`, seeded).
- **Regional DGE:** PVN bins assigned from the union of approved polygons per mouse. Bins shared by two polygons count once, and boundary bin centers are included.
- **Gene mapping:** mouse SYMBOL → ENTREZ. Ambiguous symbols are excluded and Entrez IDs are deduplicated. An audit CSV is written.
- **ORA:** UP and DOWN sets run separately for GO BP/CC/MF and optional KEGG, through `clusterProfiler` (or `gProfiler2` with `gost`). The background is the set of mapped, tested genes.

---

## 7. Experimental Design

| Mouse ID | Treatment | Capture area |
|---|---|---|
| 979 | DHT | sample_979_984 |
| 984 | DHT + E2 | sample_979_984 |
| 986 | ctrl | sample_992_986 |
| 992 | E2 | sample_992_986 |
| 993 / 987 / TL982 | see metadata | sample_993_987, sample_TL982 |

Edit `samples_info` and `treatment_order` (`ctrl, E2, DHT, DHTE2`) to match your metadata. Each capture area holds more than one animal, so a treatment can be confounded with its capture area.

---

## 8. Statistical Methods and Caveats

- DGE uses pooled spatial-bin Wilcoxon tests. A positive fold change means higher in group 1.
- Animal replication, capture-area effects and spatial dependence are **not** modeled. Treat the p-values as exploratory.
- Requiring two contributing mice is an eligibility rule, not an animal-level model.
- Treatment–capture-area confounding is not resolved by these tests.
- BH correction is applied separately within each cell type and comparison. ORA correction is separate by cell type, comparison, direction and database. There is no global correction.
- Cell-type labels are inherited annotations, not independently validated regional identities.
- UP/DOWN enrichment does not show pathway activation or inhibition.
- No significant ORA terms means no plot. That is not an error.
- KEGG needs network access. Errors are logged and other jobs continue.
- DHT-only mice appear in regional QC counts but not in the selected contrasts.
- This run does not include Reactome.

---

## 9. Outputs
visium_analysis_output/
├── plots/ # step3 test plot, overlays, composition, volcano (PDF + PNG)
├── objects/ # .qs / .qs2 Seurat objects
├── tables/ # composition, representation, DGE, ORA CSVs
├── logs/ # step environments, conversion logs
└── Dataout/
├── Segmentation/
├── ARC_annotation/ # image bundles
└── LHA_multicolor_annotation/ # manifest, QC, expression cache

text

Key tables:
- `Animal_treatment_mapping.csv`
- `Celltype_display_order_and_colors.csv`
- `Celltype_composition_by_condition.csv`
- `Neuronal_composition_by_condition.csv`
- `Cell_type_counts_proportions_per_mouse.csv`
- `Subtype_representation_by_condition.csv`
- `DGE_summary_all_cell_types.csv`
- `ORA_summary_all_cell_types.csv`
- `mapping_audit.csv`
- `analysis_settings.txt`
- `sessionInfo.txt`

---

## 10. Reproducibility

- Seed 1234 is used throughout, and downsampling takes a separate seed.
- `sessionInfo.txt` and `analysis_settings.txt` are written with each run.
- Input provenance is saved as `input_provenance.rds`.
- Pin the legacy reader at R 4.3.3, `qs` 0.27.3 and `stringfish` 0.15.8.
- Reusing an existing `.qs2` skips any check against source-file changes. Delete the `.qs2` to force reconversion.

---

## 11. Troubleshooting

| Symptom | Fix |
|---|---|
| `Legacy R 4.3.3 was not found` | Set `ALLOW_LEGACY_SETUP <- TRUE` in an interactive session |
| `Output already exists` | Expected safety behavior. Choose a new path or set `REUSE_EXISTING_QS2 <- TRUE` |
| Disk-space error during transfer | Set `TRANSFER_TEMP_DIR` to a folder with free space (e.g., `E:/FMJLab_Temp`) |
| GitHub package build fails | Confirm Rtools matches the current R version (`pkgbuild::has_build_tools(debug = TRUE)`) |
| Missing coordinate columns | Confirm `tissue_positions_list.csv` has `barcode, in_tissue, array_row, array_col, pxl_row_in_fullres, pxl_col_in_fullres` |
| Namespace masking | Use explicit prefixes, e.g., `dplyr::select`, `dplyr::filter` |
| Run out of memory | Close other sessions, use `nthreads = 1` for `qs2::qs_read` and run `gc()` |
| KEGG ORA fails | Check the network. Other jobs continue |

---

## 12. Citation, License, Contact

**Cite:** Qadir F, et al. *"Enter name of paper here."* (year).
**License:** (add, e.g., MIT or CC-BY 4.0)
**Contact:** Fahd Qadir, FMJLab (postdoctoral lab), [institution, city, state]
