SHELL := /bin/bash

.PHONY: setup reference index data qc align methylation manifest genes dmrs overlaps feature_methylation kegg topgo all

setup:
	bash scripts/00_setup_dirs.sh

reference:
	bash scripts/01_download_reference.sh

index:
	bash scripts/02_build_bismark_index.sh

data:
	bash scripts/03_download_wgbs_fastq.sh

qc:
	bash scripts/04_run_fastqc.sh

align:
	bash scripts/05_align_bismark.sh

methylation:
	bash scripts/06_extract_methylation.sh

manifest:
	bash scripts/07_make_cx_manifest.sh

genes:
	bash scripts/08_make_gene_bed.sh

dmrs:
	Rscript scripts/09_call_cg_dmrs_dmrcaller.R

overlaps:
	bash scripts/10_overlap_dmrs_annotations.sh

feature_methylation:
	Rscript scripts/11_feature_cg_methylation.R

kegg:
	Rscript scripts/12_kegg_enrichment_dmrgene.R

topgo:
	Rscript scripts/13_topgo_dmrgene.R

all: setup reference index data qc align methylation manifest genes dmrs overlaps feature_methylation
