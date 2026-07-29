#!/usr/bin/env bash
set -euo pipefail
# Download Phatr3/ASM15095v2 genome and annotation from a fixed Ensembl Genomes release.
source "$(dirname "$0")/common.sh"

mkdir -p "${REF_DIR}"

GENOME_URL="https://ftp.ensemblgenomes.ebi.ac.uk/pub/protists/release-${EG_RELEASE}/fasta/phaeodactylum_tricornutum/dna/Phaeodactylum_tricornutum.ASM15095v2.dna.toplevel.fa.gz"
GFF_URL="https://ftp.ensemblgenomes.ebi.ac.uk/pub/protists/release-${EG_RELEASE}/gff3/phaeodactylum_tricornutum/Phaeodactylum_tricornutum.ASM15095v2.${EG_RELEASE}.gff3.gz"

wget -c -O "${REF_DIR}/genome.fa.gz" "${GENOME_URL}"
wget -c -O "${REF_DIR}/annotation.gff3.gz" "${GFF_URL}"

gunzip -c "${REF_DIR}/genome.fa.gz" > "${GENOME_FASTA}"
samtools faidx "${GENOME_FASTA}"
cut -f1,2 "${GENOME_FASTA}.fai" > "${GENOME_SIZES}"

seqkit stats "${GENOME_FASTA}" | tee logs/reference_seqkit_stats.txt
printf 'Reference download complete.\n'
