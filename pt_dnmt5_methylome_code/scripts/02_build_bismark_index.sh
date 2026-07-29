#!/usr/bin/env bash
set -euo pipefail
# Build Bismark/Bowtie2 index for the Phatr3 reference.
source "$(dirname "$0")/common.sh"

if [[ ! -s "${GENOME_FASTA}" ]]; then
  echo "Missing ${GENOME_FASTA}. Run scripts/01_download_reference.sh first." >&2
  exit 1
fi

bismark_genome_preparation --bowtie2 "${REF_DIR}" 2>&1 | tee logs/bismark_genome_preparation.log
printf 'Bismark genome preparation complete.\n'
