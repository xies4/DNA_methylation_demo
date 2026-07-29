#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(DMRcaller)
  library(GenomicRanges)
  library(IRanges)
  library(rtracklayer)
  library(data.table)
})

manifest_path <- "metadata/cx_reports.tsv"
if (!file.exists(manifest_path)) {
  stop("Missing ", manifest_path, ". Run scripts/07_make_cx_manifest.sh first.")
}
manifest <- fread(manifest_path)
stopifnot(all(c("sample", "cx_report") %in% colnames(manifest)))
stopifnot(all(c("WT", "M23", "M25") %in% manifest$sample))

files <- setNames(manifest$cx_report, manifest$sample)
for (f in files) {
  if (!file.exists(f)) stop("Missing CX report: ", f)
}

message("Reading Bismark CX reports with DMRcaller::readBismark...")
meth <- lapply(files, readBismark)

filter_cg_cov <- function(gr, mincov = 5) {
  gr <- gr[gr$context == "CG" & gr$readsN >= mincov]
  sort(gr)
}

cg <- lapply(meth, filter_cg_cov, mincov = 5)

key <- function(gr) paste(as.character(seqnames(gr)), start(gr), as.character(strand(gr)), sep = ":")
common_keys <- Reduce(intersect, lapply(cg[c("WT", "M23", "M25")], key))
message("Common CG positions with >=5X in WT, M23, and M25: ", length(common_keys))

cg_common <- lapply(cg, function(gr) gr[key(gr) %in% common_keys])

region_methylation <- function(regions, gr) {
  hits <- findOverlaps(regions, gr, ignore.strand = TRUE)
  ans <- rep(NA_real_, length(regions))
  if (length(hits) == 0L) return(ans)
  split_subject <- split(subjectHits(hits), queryHits(hits))
  for (i in names(split_subject)) {
    idx <- split_subject[[i]]
    q <- as.integer(i)
    total <- sum(gr$readsN[idx])
    ans[q] <- if (total > 0) sum(gr$readsM[idx]) / total else NA_real_
  }
  ans
}

wt_methylated_cpg_count <- function(regions, wt_gr) {
  wt_meth <- wt_gr[wt_gr$readsM > 0]
  countOverlaps(regions, wt_meth, ignore.strand = TRUE)
}

call_pair <- function(mutant) {
  message("Calling CG DMRs with DMRcaller bins: WT vs ", mutant)

  dmrs <- computeDMRs(
    methylationData1 = cg_common[["WT"]],
    methylationData2 = cg_common[[mutant]],
    context = "CG",
    method = "bins",
    binSize = 100,
    test = "score",
    pValueThreshold = 0.01,
    minCytosinesCount = 2,
    minProportionDifference = 0.20,
    minGap = 200,
    minSize = 50,
    minReadsPerCytosine = 5,
    cores = 1
  )

  dmrs$meth_WT <- region_methylation(dmrs, cg_common[["WT"]])
  dmrs[[paste0("meth_", mutant)]] <- region_methylation(dmrs, cg_common[[mutant]])
  dmrs$delta_mutant_minus_WT <- dmrs[[paste0("meth_", mutant)]] - dmrs$meth_WT

  hypo <- dmrs[!is.na(dmrs$delta_mutant_minus_WT) & dmrs$delta_mutant_minus_WT <= -0.20]
  hypo$wt_methylated_cpg_count <- wt_methylated_cpg_count(hypo, cg_common[["WT"]])
  hypo <- hypo[hypo$wt_methylated_cpg_count >= 2]
  hypo <- sort(hypo)

  out_prefix <- file.path("dmr", paste0("CG_hypoDMR_", mutant, "_vs_WT"))
  export(hypo, paste0(out_prefix, ".bed"), format = "BED")
  fwrite(as.data.frame(hypo), paste0(out_prefix, ".tsv"), sep = "\t")

  message(mutant, " hypoDMRs: ", length(hypo))
  hypo
}

dir.create("dmr", showWarnings = FALSE, recursive = TRUE)

dmr_m23 <- call_pair("M23")
dmr_m25 <- call_pair("M25")

common_m23_coords <- dmr_m23[overlapsAny(dmr_m23, dmr_m25, ignore.strand = TRUE)]
common_m25_coords <- dmr_m25[overlapsAny(dmr_m25, dmr_m23, ignore.strand = TRUE)]
common_reduced <- sort(reduce(c(common_m23_coords, common_m25_coords), ignore.strand = TRUE))

export(common_m23_coords, "dmr/CG_common_hypoDMRs_M23_coords.bed", format = "BED")
export(common_m25_coords, "dmr/CG_common_hypoDMRs_M25_coords.bed", format = "BED")
export(common_reduced, "dmr/CG_common_hypoDMRs_reduced.bed", format = "BED")

fwrite(as.data.frame(common_m23_coords), "dmr/CG_common_hypoDMRs_M23_coords.tsv", sep = "\t")
fwrite(as.data.frame(common_m25_coords), "dmr/CG_common_hypoDMRs_M25_coords.tsv", sep = "\t")
fwrite(as.data.frame(common_reduced), "dmr/CG_common_hypoDMRs_reduced.tsv", sep = "\t")

summary <- data.table(
  comparison = c("M23_vs_WT_hypo", "M25_vs_WT_hypo", "common_M23_coordinate", "common_M25_coordinate", "common_reduced"),
  n_regions = c(length(dmr_m23), length(dmr_m25), length(common_m23_coords), length(common_m25_coords), length(common_reduced)),
  bp_covered = c(sum(width(dmr_m23)), sum(width(dmr_m25)), sum(width(common_m23_coords)), sum(width(common_m25_coords)), sum(width(common_reduced)))
)

fwrite(summary, "dmr/CG_DMR_summary.tsv", sep = "\t")
print(summary)

saveRDS(
  list(
    cg_common = cg_common,
    dmr_m23 = dmr_m23,
    dmr_m25 = dmr_m25,
    common_m23_coords = common_m23_coords,
    common_m25_coords = common_m25_coords,
    common_reduced = common_reduced,
    summary = summary
  ),
  "dmr/dmrcaller_CG_results.rds"
)
