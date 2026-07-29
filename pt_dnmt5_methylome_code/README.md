# Phaeodactylum tricornutum DNMT5 WGBS methylome workflow

This repository contains a runnable Linux workflow to reproduce the core DNA methylome analysis from the DNMT5 knockout paper in Phaeodactylum tricornutum.

The workflow downloads WGBS data for WT, M23, and M25; aligns with Bismark/Bowtie2 to Phatr3/ASM15095v2; extracts all cytosine contexts; calls CG hypoDMRs with DMRcaller using 100 bp bins; and summarizes overlaps with gene and optional TE annotations.

## Quick start

```bash
mamba env create -f envs/pt_dnmt5_methylome.yml
mamba activate pt_dnmt5_methylome
bash scripts/00_setup_dirs.sh
bash scripts/01_download_reference.sh
bash scripts/02_build_bismark_index.sh
bash scripts/03_download_wgbs_fastq.sh
bash scripts/04_run_fastqc.sh
bash scripts/05_align_bismark.sh
bash scripts/06_extract_methylation.sh
bash scripts/07_make_cx_manifest.sh
bash scripts/08_make_gene_bed.sh
Rscript scripts/09_call_cg_dmrs_dmrcaller.R
bash scripts/10_overlap_dmrs_annotations.sh
Rscript scripts/11_feature_cg_methylation.R
```

## Expected reproduction targets

The paper reports, for CG DMRs:

- M23 vs WT: approximately 1715 CG DMRs
- M25 vs WT: approximately 1720 CG DMRs
- Common M23 and M25 hypoDMRs: approximately 1658

Small differences can happen if the Bismark, Bowtie2, DMRcaller, reference release, trimming, or duplicate handling differs.

## Important directories

```text
envs/        Conda or mamba environment file
config/      Workflow settings
metadata/    Accessions and generated manifests
scripts/     Bash, R, and Python code
ref/         Downloaded Phatr3 genome and Bismark index, ignored by git
fastq/       Raw FASTQ files, ignored by git
bam/         Bismark BAMs, ignored by git
methylation/ Bismark CX reports, ignored by git
dmr/         DMRcaller outputs, ignored by git
results/     Downstream summaries and plots, ignored by git
logs/        Logs, ignored by git
```

## Notes on TE annotations

The exact Figure 3 TE overlap percentages require the same Phatr3 TE annotation used by the paper. Put that file here:

```text
annotation/Phatr3_TEs.bed
```

Required BED6 format:

```text
chrom  start0  end  TE_id  family_or_score  strand
```

If `annotation/Phatr3_TEs.bed` is absent, the workflow still runs gene overlap and feature methylation for genes, but skips TE summaries.

## Common workflow commands

The same steps are also available through `make`:

```bash
make setup
make reference
make index
make data
make qc
make align
make methylation
make manifest
make genes
make dmrs
make overlaps
make feature_methylation
```

## Primary method settings encoded here

- Reference: Phatr3 / ASM15095v2 from Ensembl Genomes release 56
- WGBS samples: WT, M23, M25
- Alignment: Bismark/Bowtie2
- Bismark mismatch setting: `-N 1`
- Paired-end discordance: disabled with `--no-discordant`
- Methylation extraction: all cytosine contexts via CX report
- Primary DMR context: CG
- Coverage filter: cytosines with at least 5X in WT, M23, and M25
- DMR method: DMRcaller bins
- Bin size: 100 bp
- Methylation difference: at least 20 percent
- Statistical test: score test
- P-value threshold: 0.01
- Extra hypoDMR filter: at least two methylated CpGs in WT

## Disk usage

Reserve roughly 80 to 100 GB while running the full workflow because SRA files, FASTQ files, BAM files, methylation reports, and indexes can coexist during analysis.
