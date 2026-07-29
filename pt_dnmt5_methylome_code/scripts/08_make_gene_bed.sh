#!/usr/bin/env bash
set -euo pipefail
# Convert the Ensembl GFF3 gene features to BED6.
source "$(dirname "$0")/common.sh"

if [[ ! -s "${GFF3_GZ}" ]]; then
  echo "Missing ${GFF3_GZ}. Run scripts/01_download_reference.sh first." >&2
  exit 1
fi

zcat "${GFF3_GZ}" | \
awk 'BEGIN{FS=OFS="\t"} $3=="gene" {
  id=$9;
  if (id ~ /ID=gene:/) { sub(/^.*ID=gene:/,"",id); }
  else if (id ~ /ID=/) { sub(/^.*ID=/,"",id); }
  sub(/;.*/,"",id);
  print $1,$4-1,$5,id,".",$7
}' > annotation/Phatr3_genes.bed

wc -l annotation/Phatr3_genes.bed | tee logs/gene_bed_count.txt
printf 'Gene BED written to annotation/Phatr3_genes.bed.\n'
