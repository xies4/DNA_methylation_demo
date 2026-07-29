#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(GenomicRanges)
  library(IRanges)
  library(data.table)
  library(ggplot2)
})

rds_path <- "dmr/dmrcaller_CG_results.rds"
if (!file.exists(rds_path)) stop("Missing ", rds_path, ". Run DMR calling first.")
obj <- readRDS(rds_path)
cg <- obj$cg_common

read_bed6 <- function(path) {
  dt <- fread(path, header = FALSE)
  if (ncol(dt) < 3) stop("BED file has fewer than 3 columns: ", path)
  setnames(dt, seq_len(min(ncol(dt), 6)), c("chrom", "start0", "end", "id", "score", "strand")[seq_len(min(ncol(dt), 6))])
  if (!"id" %in% names(dt)) dt[, id := paste0("feature_", .I)]
  if (!"strand" %in% names(dt)) dt[, strand := "*"]
  GRanges(
    seqnames = dt$chrom,
    ranges = IRanges(start = dt$start0 + 1, end = dt$end),
    strand = dt$strand,
    id = dt$id
  )
}

feature_meth <- function(features, gr) {
  hits <- findOverlaps(features, gr, ignore.strand = TRUE)
  ans <- data.table(
    feature_id = features$id,
    methylation = NA_real_,
    n_cpg = 0L,
    meth_reads = 0L,
    total_reads = 0L
  )
  if (length(hits) == 0L) return(ans)
  split_subject <- split(subjectHits(hits), queryHits(hits))
  for (i in names(split_subject)) {
    idx <- split_subject[[i]]
    q <- as.integer(i)
    meth_reads <- sum(gr$readsM[idx])
    total_reads <- sum(gr$readsN[idx])
    ans$methylation[q] <- ifelse(total_reads > 0, meth_reads / total_reads, NA_real_)
    ans$n_cpg[q] <- length(idx)
    ans$meth_reads[q] <- meth_reads
    ans$total_reads[q] <- total_reads
  }
  ans
}

make_matrix <- function(features, label) {
  mats <- lapply(names(cg), function(sample) {
    dt <- feature_meth(features, cg[[sample]])[, .(feature_id, methylation)]
    setnames(dt, "methylation", sample)
    dt
  })
  out <- Reduce(function(x, y) merge(x, y, by = "feature_id", all = TRUE), mats)
  out[, feature_type := label]
  out
}

dir.create("results", showWarnings = FALSE, recursive = TRUE)

genes <- read_bed6("annotation/Phatr3_genes.bed")
gene_mat <- make_matrix(genes, "gene")
fwrite(gene_mat, "results/CG_methylation_by_gene.tsv", sep = "\t")

combined <- gene_mat
if (file.exists("annotation/Phatr3_TEs.bed")) {
  tes <- read_bed6("annotation/Phatr3_TEs.bed")
  te_mat <- make_matrix(tes, "TE")
  fwrite(te_mat, "results/CG_methylation_by_TE.tsv", sep = "\t")
  combined <- rbindlist(list(gene_mat, te_mat), fill = TRUE)
} else {
  warning("annotation/Phatr3_TEs.bed not found; plotting genes only.")
}

long <- melt(
  combined,
  id.vars = c("feature_id", "feature_type"),
  measure.vars = intersect(c("WT", "M23", "M25"), names(combined)),
  variable.name = "sample",
  value.name = "cg_methylation"
)

fwrite(long, "results/CG_methylation_by_feature.long.tsv", sep = "\t")

p <- ggplot(long[!is.na(cg_methylation)], aes(x = sample, y = cg_methylation)) +
  geom_violin() +
  geom_boxplot(width = 0.12, outlier.size = 0.2) +
  facet_wrap(~ feature_type, scales = "free_y") +
  theme_bw() +
  ylab("CG methylation") +
  xlab("Sample")

ggsave("results/Fig3_like_CG_methylation_violin.pdf", p, width = 7, height = 4)
