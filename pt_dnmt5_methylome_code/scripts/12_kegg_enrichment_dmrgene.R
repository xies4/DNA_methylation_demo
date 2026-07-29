#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(clusterProfiler)
  library(data.table)
  library(ggplot2)
})

gene_file <- "results/common_hypoDMR_gene_ids.txt"
if (!file.exists(gene_file)) {
  if (file.exists("results/genes_overlapping_common_hypoDMRs.bed")) {
    genes <- fread("results/genes_overlapping_common_hypoDMRs.bed", header = FALSE)$V4
    fwrite(data.table(gene_id = unique(genes)), gene_file, col.names = FALSE)
  } else {
    stop("Missing ", gene_file, " and results/genes_overlapping_common_hypoDMRs.bed")
  }
}

genes <- scan(gene_file, what = character(), quiet = TRUE)
genes <- unique(sub("^gene:", "", genes))
genes <- unique(sub("^pti:", "", genes))

if (length(genes) < 5) {
  stop("Too few genes for KEGG enrichment: ", length(genes))
}

# KEGG organism code for P. tricornutum is usually pti. If enrichment is empty,
# provide a mapping table from Phatr3 IDs to KEGG IDs and rerun with mapped IDs.
ekegg <- enrichKEGG(
  gene = genes,
  organism = "pti",
  keyType = "kegg",
  pvalueCutoff = 0.10,
  pAdjustMethod = "BH"
)

out <- as.data.frame(ekegg)
fwrite(out, "results/KEGG_common_hypoDMR_genes.tsv", sep = "\t")

pdf("results/KEGG_common_hypoDMR_genes_dotplot.pdf", width = 8, height = 5)
if (nrow(out) > 0) {
  print(dotplot(ekegg, showCategory = min(20, nrow(out))))
} else {
  plot.new()
  text(0.5, 0.5, "No KEGG terms passed thresholds")
}
dev.off()
