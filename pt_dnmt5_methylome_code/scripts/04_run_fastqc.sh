#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

mkdir -p qc
fastqc -t "${THREADS}" -o qc fastq_merged/*.fastq.gz
multiqc -o qc .
printf 'FASTQC and MultiQC complete.\n'
