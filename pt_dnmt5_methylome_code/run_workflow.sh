#!/usr/bin/env bash
set -euo pipefail

bash scripts/00_setup_dirs.sh
bash scripts/01_download_reference.sh
bash scripts/02_build_bismark_index.sh
bash scripts/03_download_wgbs_fastq.sh
bash scripts/04_run_fastqc.sh
bash scripts/05_align_bismark.sh
bash scripts/06_extract_methylation.sh
bash scripts/07_make_cx_manifest.sh
bash scripts/08_make_gene_bed.sh
Rscript scripts/09_call_cg_dmrs_dmrcaller.R
bash scripts/10_overlap_dmrs_annotations.sh
Rscript scripts/11_feature_cg_methylation.R
