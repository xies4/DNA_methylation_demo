#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

printf 'sample\tcx_report\n' > metadata/cx_reports.tsv
for SAMPLE in ${SAMPLES}; do
  CX=$(find "methylation/${SAMPLE}" -name "*CX_report.txt.gz" | sort | head -n 1 || true)
  if [[ -z "${CX}" ]]; then
    echo "No CX report found for ${SAMPLE} under methylation/${SAMPLE}" >&2
    exit 1
  fi
  printf '%s\t%s\n' "${SAMPLE}" "${CX}" >> metadata/cx_reports.tsv
done

cat metadata/cx_reports.tsv
printf 'CX report manifest written to metadata/cx_reports.tsv.\n'
