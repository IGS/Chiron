#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: Metaphlan4 running and merging workflow
class: Workflow

requirements:
  - class: DockerRequirement
    dockerImageId: chiron-metaphlan4:latest
  - class: ScatterFeatureRequirement
  - class: StepInputExpressionRequirement
  - class: InlineJavascriptRequirement

inputs:
  input_file_arrays:
    label: Files grouped by sample
    type:
      type: array
      items:
        type: array
        items: File
  input_type:
    label: Type of input provided among fastq,fasta,bowtie2out,or sam
    type: string
  seq_prefix:
    label: File prefix to name output. One prefix per group of files.
    type: string[]
  num_cores:
    type: int
    default: 4
  db_dir:
    label: Local directory where the database has been installed
    type: Directory
  db_index:
    label: Index/name of the database to be used
    type: string

outputs:
  out_profile:
    type: File[]
    outputSource: metaphlan4/out_profile
  merged_out_profile:
    type: File
    outputSource: merge_tables/out_table

steps:
  metaphlan4:
    run: metaphlan4.cwl
    in:
      input_file: input_file_arrays
      seq_prefix: seq_prefix
      input_type: input_type
      num_cores: num_cores
      db_dir: db_dir
      db_index: db_index
    out: [out_bowtie2, out_sam, out_profile, out_prefix]
    scatter: [input_file, seq_prefix]
    scatterMethod: dotproduct

  merge_tables:
    run: metaphlan4_merge_tables.cwl
    in:
      input_tables: metaphlan4/out_profile
    out: [out_table]
