#!/bin/bash
set -euo pipefail

# Script to generate example data from HMP WGS data archive

# by default, don't remove the SRS011452 directory and .gz file
REMOVE=0

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--remove)
      REMOVE=1
      shift 1
      ;;
    -h|--help)
      echo "Usage: $0 [--remove]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

echo "Downloading SRS011452 from Human Microbiome Project (AWS)"
aws s3 cp --no-sign-request s3://human-microbiome-project/HHS/HMASM/WGS/stool/SRS011452.tar.bz2 .
tar -xf SRS011452.tar.bz2
seqtk sample -s100 SRS011452/SRS011452.denovo_duplicates_marked.trimmed.1.fastq 200000 > subsampled_200k_1.fq
seqtk sample -s100 SRS011452/SRS011452.denovo_duplicates_marked.trimmed.2.fastq 200000 > subsampled_200k_2.fq
seqtk sample -s100 SRS011452/SRS011452.denovo_duplicates_marked.trimmed.singleton.fastq 200000 > subsampled_200k_singleton.fq

if [[ "$REMOVE" == 1 ]]; then
  echo "Removing SRS011452 directory and archive file"
  rm -rf SRS011452*
fi