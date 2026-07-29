#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
PROJECT_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)
cd "${PROJECT_ROOT}"

mkdir -p envs config metadata scripts ref/Phatr3 annotation dmr results logs qc bam methylation fastq fastq_merged sra trimmed
for d in ref annotation dmr results logs qc bam methylation fastq fastq_merged sra trimmed; do
  touch "${d}/.gitkeep"
done

cat > logs/software_versions.txt <<'VERSION_EOF'
Software versions will be appended by the workflow scripts when tools are available.
VERSION_EOF

{
  echo "Date: $(date)"
  echo "Working directory: ${PROJECT_ROOT}"
  command -v bismark >/dev/null 2>&1 && bismark --version || true
  command -v bowtie2 >/dev/null 2>&1 && bowtie2 --version | head -n 2 || true
  command -v samtools >/dev/null 2>&1 && samtools --version | head -n 2 || true
  command -v Rscript >/dev/null 2>&1 && Rscript -e 'sessionInfo()' || true
} >> logs/software_versions.txt 2>&1

printf 'Directory setup complete.\n'
