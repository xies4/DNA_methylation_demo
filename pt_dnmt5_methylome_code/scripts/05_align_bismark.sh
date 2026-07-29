#!/usr/bin/env bash
set -euo pipefail
# Paper-faithful primary branch: no adapter trimming and no deduplication.
# Bismark/Bowtie2 options: -N 1 and --no-discordant.
source "$(dirname "$0")/common.sh"

for SAMPLE in ${SAMPLES}; do
  mkdir -p "bam/${SAMPLE}"
  R1="fastq_merged/${SAMPLE}_R1.fastq.gz"
  R2="fastq_merged/${SAMPLE}_R2.fastq.gz"
  if [[ ! -s "${R1}" || ! -s "${R2}" ]]; then
    echo "Missing FASTQ pair for ${SAMPLE}: ${R1}, ${R2}" >&2
    exit 1
  fi
  bismark \
    --bowtie2 \
    -N 1 \
    --no-discordant \
    --parallel "${BISMARK_PARALLEL}" \
    --genome "${REF_DIR}" \
    -1 "${R1}" \
    -2 "${R2}" \
    -o "bam/${SAMPLE}" \
    2>&1 | tee "logs/bismark_align_${SAMPLE}.log"
done

multiqc -o qc .
printf 'Bismark alignment complete.\n'
