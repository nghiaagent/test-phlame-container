#!/usr/bin/env zsh

# In this file, we
# Pull a Docker image of PHLAME from biocontainers
# Then run PHLAME classify on example data to test container functionality
# As this script is a one-off, it's meant to only work on macOS with Docker + Colima

# Start colima, pull image
colima start
docker pull quay.io/biocontainers/phlame:1.1.0--pyhdfd78af_0

# KNOWN ISSUE: this image does not bundle `samtools`, which `phlame classify`
# shells out to internally (`samtools mpileup ...`). PHLAME's own docs list
# samtools (>=v1.15) and bcftools (>=v1.2) as required external dependencies,
# but the biocontainers recipe only appears to package phlame's Python deps.
# Confirm samtools is missing from the image (expected to print nothing / fail):
echo "--- Checking for samtools inside the container ---"
docker run --rm quay.io/biocontainers/phlame:1.1.0--pyhdfd78af_0 sh -c 'which samtools' 

# Run PHLAME classify on example data
## Example data is under: phlame/example
## Command is:
docker run --rm -v "$(pwd)/phlame:/data" \
  quay.io/biocontainers/phlame:1.1.0--pyhdfd78af_0 \
  phlame classify \
    -i /data/example/Cacnes_isolate_aligned.sorted.bam \
    -c /data/example/output/output_Cacnes.classifier \
    -r /data/example/reference_genome/Pacnes_C1.fasta \
    -m bayesian \
    -o /data/example/output/test_frequencies.csv \
    -p /data/example/output/test_fitinfo.data

# EXPECTED FAILURE at this point:
#   /bin/sh: line 1: samtools: command not found
#   ...
#   Exception: Error: Pileup file produced is empty!