#!/usr/bin/env bash
set -euo pipefail
# Download WGBS reads for SRX12841635, SRX12841636, and SRX12841637.
source "$(dirname "$0")/common.sh"

mkdir -p metadata sra fastq fastq_merged logs

rm -f metadata/runinfo.raw.csv metadata/runinfo.csv metadata/run_to_sample.tsv

while IFS=$'\t' read -r SRX SAMPLE; do
  [[ "${SRX}" == "srx" ]] && continue
  [[ -z "${SRX}" ]] && continue
  echo "Fetching run info for ${SRX} (${SAMPLE})"
  esearch -db sra -query "${SRX}" | efetch -format runinfo >> metadata/runinfo.raw.csv
done < metadata/srx_to_sample.tsv

awk 'NR==1 || $1 !~ /^Run,/' metadata/runinfo.raw.csv > metadata/runinfo.csv

python scripts/make_run_to_sample.py metadata/srx_to_sample.tsv metadata/runinfo.csv metadata/run_to_sample.tsv
cat metadata/run_to_sample.tsv

tail -n +2 metadata/run_to_sample.tsv | while IFS=$'\t' read -r RUN SAMPLE EXP; do
  [[ -z "${RUN}" ]] && continue
  echo "Downloading ${RUN} for ${SAMPLE}"
  mkdir -p "fastq/${SAMPLE}"
  prefetch --max-size 200G -O sra "${RUN}"
  fasterq-dump --split-files --threads "${THREADS}" --outdir "fastq/${SAMPLE}" "${RUN}"
  pigz -p "${THREADS}" -f fastq/${SAMPLE}/${RUN}_*.fastq
done

for SAMPLE in ${SAMPLES}; do
  echo "Merging FASTQs for ${SAMPLE}"
  mapfile -t R1S < <(find "fastq/${SAMPLE}" -name "*_1.fastq.gz" | sort)
  mapfile -t R2S < <(find "fastq/${SAMPLE}" -name "*_2.fastq.gz" | sort)
  if [[ ${#R1S[@]} -eq 0 || ${#R2S[@]} -eq 0 ]]; then
    echo "No paired FASTQ files found for ${SAMPLE}" >&2
    exit 1
  fi
  zcat "${R1S[@]}" | pigz -p "${THREADS}" > "fastq_merged/${SAMPLE}_R1.fastq.gz"
  zcat "${R2S[@]}" | pigz -p "${THREADS}" > "fastq_merged/${SAMPLE}_R2.fastq.gz"
done

printf 'WGBS download and merge complete.\n'
