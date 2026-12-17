#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: Kraken2 > Bracken workflow
class: Workflow

requirements:
  - class: DockerRequirement
    dockerImageId: chiron-bracken:latest
  - class: ScatterFeatureRequirement
  - class: StepInputExpressionRequirement
  - class: InlineJavascriptRequirement

inputs:
  reads_array:
    label: Files grouped by sample
    type:
      type: array
      items:
        type: array
        items: File
  prefix:
    label: File prefix to name output. One prefix per group of 1 or 2 files.
    type: string[]
  threads:
    type: int
    default: 8
  db_dir:
    label: Local directory where the database has been installed
    type: Directory

outputs:
  kraken2_report:
    type: File[]
    outputSource: kraken2/kraken2_report
  bracken_report:
    type: File[]
    outputSource: bracken/bracken_report
  bracken_output:
    type: File[]
    outputSource: bracken/bracken_output
  combined_k2report:
    type: File
    outputSource: combine_k2reports/combined_report
  combined_breport:
    type: File
    outputSource: combine_breports/combined_report

steps:
  kraken2:
    run: kraken2.cwl
    in:
      reads: reads_array
      prefix: prefix
      threads: threads
      db_dir: db_dir
    out: [kraken2_report, kraken2_output]
    scatter: [reads, prefix]
    scatterMethod: dotproduct
  bracken:
    run: bracken.cwl
    in:
      input_report: kraken2/kraken2_report
      db_dir: db_dir
      prefix: prefix
    out: [bracken_output, bracken_report]
    scatter: [input_report, prefix]
    scatterMethod: dotproduct
  combine_k2reports:
    run: krakentools.cwl
    in:
      reports: kraken2/kraken2_report
      output_name:
        default: combined.k2report
    out: [combined_report]
  combine_breports:
    run: krakentools.cwl
    in:
      reports: bracken/bracken_report
      output_name:
        default: combined.breport
    out: [combined_report]
