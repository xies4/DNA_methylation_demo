#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(topGO)
  library(data.table)
})

gene2go_path <- "annotation/gene2go.tsv"
if (!file.exists(gene2go_path)) {
  stop("Missing annotation/gene2go.tsv. Create it from GFF3 Ontology_term attributes or another annotation source.")
}

gene2go <- fread(gene2go_path, header = FALSE)
setnames(gene2go, c("gene", "go"))

target_path <- "results/common_hypoDMR_gene_ids.txt"
if (!file.exists(target_path)) {
  if (file.exists("results/genes_overlapping_common_hypoDMRs.bed")) {
    genes <- fread("results/genes_overlapping_common_hypoDMRs.bed", header = FALSE)$V4
    fwrite(data.table(gene_id = unique(genes)), target_path, col.names = FALSE)
  } else {
    stop("Missing ", target_path, " and results/genes_overlapping_common_hypoDMRs.bed")
  }
}

all_genes <- unique(gene2go$gene)
target_genes <- scan(target_path, what = character(), quiet = TRUE)
target_genes <- unique(sub("^gene:", "", target_genes))

geneList <- factor(as.integer(all_genes %in% target_genes))
names(geneList) <- all_genes

geneID2GO <- split(gene2go$go, gene2go$gene)

GOdata <- new(
  "topGOdata",
  ontology = "BP",
  allGenes = geneList,
  annot = annFUN.gene2GO,
  gene2GO = geneID2GO
)

resultFisher <- runTest(GOdata, algorithm = "weight01", statistic = "fisher")

tab <- GenTable(
  GOdata,
  weightFisher = resultFisher,
  topNodes = 50
)

fwrite(as.data.table(tab), "results/GO_BP_common_hypoDMR_genes_topGO.tsv", sep = "\t")
