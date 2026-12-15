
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
