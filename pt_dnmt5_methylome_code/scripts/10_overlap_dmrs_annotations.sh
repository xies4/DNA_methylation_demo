#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

mkdir -p results

DMR_BED="dmr/CG_common_hypoDMRs_M23_coords.bed"
if [[ ! -s "${DMR_BED}" ]]; then
  DMR_BED="dmr/CG_common_hypoDMRs_reduced.bed"
fi
if [[ ! -s "${DMR_BED}" ]]; then
  echo "Missing common hypoDMR BED. Run scripts/09_call_cg_dmrs_dmrcaller.R first." >&2
  exit 1
fi

awk 'BEGIN{OFS="\t"} $1 !~ /^#/ && NF >= 3 {print $1,$2,$3,"common_hypoDMR_"NR}' "${DMR_BED}" > dmr/CG_common_hypoDMRs.clean.bed

if [[ ! -s annotation/Phatr3_genes.bed ]]; then
  echo "Missing annotation/Phatr3_genes.bed. Run scripts/08_make_gene_bed.sh first." >&2
  exit 1
fi

bedtools intersect \
  -u \
  -a annotation/Phatr3_genes.bed \
  -b dmr/CG_common_hypoDMRs.clean.bed \
  > results/genes_overlapping_common_hypoDMRs.bed

bedtools closest \
  -d \
  -a annotation/Phatr3_genes.bed \
  -b dmr/CG_common_hypoDMRs.clean.bed \
  > results/genes_distance_to_common_hypoDMRs.tsv

python scripts/summarize_distance_categories.py \
  results/genes_distance_to_common_hypoDMRs.tsv \
  genes \
  > results/gene_common_hypoDMR_distance_summary.tsv

if [[ -s annotation/Phatr3_TEs.bed ]]; then
  bedtools intersect \
    -u \
    -a annotation/Phatr3_TEs.bed \
    -b dmr/CG_common_hypoDMRs.clean.bed \
    > results/TEs_overlapping_common_hypoDMRs.bed

  bedtools closest \
    -d \
    -a annotation/Phatr3_TEs.bed \
    -b dmr/CG_common_hypoDMRs.clean.bed \
    > results/TEs_distance_to_common_hypoDMRs.tsv

  python scripts/summarize_distance_categories.py \
    results/TEs_distance_to_common_hypoDMRs.tsv \
    TEs \
    > results/TE_common_hypoDMR_distance_summary.tsv
else
  echo "annotation/Phatr3_TEs.bed not found; skipping TE overlap summaries." | tee results/TE_overlap_skipped.txt
fi

printf 'Annotation overlap summaries complete.\n'
