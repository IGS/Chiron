## Example data sourced from Human Microbiome Project - December 2026
Author: Libby Reeves (ereeves7@jh.edu)

These data are intended to serve as a sample-sized dataset for testing tools in the repository. Files were downloaded
from the HMP AWS repository, then sub-sampled down to 200,000 paired-end reads, plus 200,000 singleton reads.

### Commands Used

```commandline
aws s3 cp --no-sign-request s3://human-microbiome-project/HHS/HMASM/WGS/stool/SRS011452.tar.bz2 .
tar -xf SRS011452.tar.bz2
seqtk sample -s100 SRS011452/SRS011452.denovo_duplicates_marked.trimmed.1.fastq 200000 > subsampled_200k_1.fq
seqtk sample -s100 SRS011452/SRS011452.denovo_duplicates_marked.trimmed.2.fastq 200000 > subsampled_200k_2.fq
```

### List Files
`mixed.list`, `multiline.list`, and `singleline.list` are formatted to be used with the pipeline scripts in /bin. Note 
that `mixed.list` and `singleline.list` are only compatible with some pipelines.