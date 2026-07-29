#!/usr/bin/env bash
set -euo pipefail
# Generate annotation/gene2go.tsv if the GFF3 has Ontology_term=GO:... attributes.
source "$(dirname "$0")/common.sh"

zcat "${GFF3_GZ}" | \
awk 'BEGIN{FS=OFS="\t"} $3=="gene" && $9 ~ /Ontology_term=/ {
  id=$9;
  if (id ~ /ID=gene:/) { sub(/^.*ID=gene:/,"",id); }
  else if (id ~ /ID=/) { sub(/^.*ID=/,"",id); }
  sub(/;.*/,"",id);
  attr=$9;
  sub(/^.*Ontology_term=/,"",attr);
  sub(/;.*/,"",attr);
  n=split(attr,go,",");
  for(i=1;i<=n;i++) print id,go[i];
}' > annotation/gene2go.tsv

wc -l annotation/gene2go.tsv
