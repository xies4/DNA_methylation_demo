#!/usr/bin/env bash
set -euo pipefail
# Extract methylation calls in CG, CHG, and CHH contexts using Bismark CX reports.
source "$(dirname "$0")/common.sh"

for SAMPLE in ${SAMPLES}; do
  mkdir -p "methylation/${SAMPLE}"
  BAM=$(find "bam/${SAMPLE}" -name "*_bismark_bt2_pe.bam" | sort | head -n 1 || true)
  if [[ -z "${BAM}" || ! -s "${BAM}" ]]; then
    echo "Missing Bismark paired-end BAM for ${SAMPLE}" >&2
    exit 1
  fi
  bismark_methylation_extractor \
    --paired-end \
    --gzip \
    --bedGraph \
    --cytosine_report \
    --CX_context \
    --genome_folder "${REF_DIR}" \
    --multicore "${BISMARK_PARALLEL}" \
    --output "methylation/${SAMPLE}" \
    "${BAM}" \
    2>&1 | tee "logs/methylation_extractor_${SAMPLE}.log"
done

multiqc -o qc .
printf 'Methylation extraction complete.\n'
