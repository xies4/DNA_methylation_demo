#!/usr/bin/env python3
import sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit("Usage: summarize_distance_categories.py closest.tsv feature_set_name")

path = Path(sys.argv[1])
name = sys.argv[2]

n = 0
overlap = 0
within_500_only = 0
within_1000_only = 0
gt_1000 = 0
no_hit = 0

with path.open() as handle:
    for line in handle:
        if not line.strip():
            continue
        fields = line.rstrip("\n").split("\t")
        try:
            distance = int(fields[-1])
        except ValueError:
            no_hit += 1
            continue
        n += 1
        if distance < 0:
            no_hit += 1
        elif distance == 0:
            overlap += 1
        elif distance <= 500:
            within_500_only += 1
        elif distance <= 1000:
            within_1000_only += 1
        else:
            gt_1000 += 1

print("feature_set\ttotal_with_distance\toverlap\twithin_500_only\twithin_1000_only\tgt_1000\tno_hit")
print(f"{name}\t{n}\t{overlap}\t{within_500_only}\t{within_1000_only}\t{gt_1000}\t{no_hit}")
print("")
print("category\tcount\tpercent_of_total_with_distance")
for label, value in [
    ("overlap", overlap),
    ("within_500_only", within_500_only),
    ("within_1000_only", within_1000_only),
    ("gt_1000", gt_1000),
]:
    percent = 100.0 * value / n if n else 0.0
    print(f"{label}\t{value}\t{percent:.4f}")
