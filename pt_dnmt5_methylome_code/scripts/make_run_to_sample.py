#!/usr/bin/env python3
import csv
import sys
from pathlib import Path

if len(sys.argv) != 4:
    raise SystemExit("Usage: make_run_to_sample.py srx_to_sample.tsv runinfo.csv run_to_sample.tsv")

srx_tsv, runinfo_csv, out_tsv = map(Path, sys.argv[1:])

srx_to_sample = {}
with srx_tsv.open() as handle:
    reader = csv.DictReader(handle, delimiter="\t")
    for row in reader:
        srx = row.get("srx", "").strip()
        sample = row.get("sample", "").strip()
        if srx and sample:
            srx_to_sample[srx] = sample

with runinfo_csv.open(newline="") as handle, out_tsv.open("w") as out:
    reader = csv.DictReader(handle)
    out.write("run\tsample\texperiment\n")
    for row in reader:
        exp = row.get("Experiment", "").strip()
        run = row.get("Run", "").strip()
        if exp in srx_to_sample and run:
            out.write(f"{run}\t{srx_to_sample[exp]}\t{exp}\n")
