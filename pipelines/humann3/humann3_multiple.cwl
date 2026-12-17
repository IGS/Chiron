#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: HUMAnN3 workflow for multiple runs of HUMAnN3
class: Workflow

requirements:
  - class: DockerRequirement
    dockerImageId: chiron-humann3:latest
  - class: ScatterFeatureRequirement
  - class: StepInputExpressionRequirement
  - class: InlineJavascriptRequirement

inputs:
  input_file_array:
    label: Array of files, each representing reads from a single sample
    type:
      type: array
      items: File
  prefix_array:
    label: Array of prefixes for output files, one per HUMAnN run
    type:
        type: array
        items: string
  metaphlan_db_dir:
    label: Local directory where the metaphlan database has been installed
    type: Directory
  metaphlan_db_index:
    label: Index/name of the metaphlan database to be used
    type: string
  nucleotide_db_dir:
    label: Local directory where the humann nucleotide database has been installed
    type: Directory
  protein_db_dir:
    label: Local directory where the humann protein database has been installed
    type: Directory
  utility_db_dir:
    label: Local directory where the humann utility_mapping database has been installed
    type: Directory
  num_cores:
    type: int
    default: 8
  humann_extra_options:
    label: Extra options to use for humann run
    type: string
    default: ""

outputs:
  genefamilies:
    type: File[]
    outputSource: humann3/genefamilies
  pathabundance:
    type: File[]
    outputSource: humann3/pathabundance
  pathcoverage:
    type: File[]
    outputSource: humann3/pathcoverage
  log:
    type:
      type: array
      items: [File, "null"]
    outputSource: humann3/log_file

steps:
  humann3:
    run: humann3.cwl
    in:
      input_file: input_file_array
      prefix: prefix_array
      num_cores: num_cores
      metaphlan_db_dir: metaphlan_db_dir
      metaphlan_db_index: metaphlan_db_index
      nucleotide_db_dir: nucleotide_db_dir
      protein_db_dir: protein_db_dir
      utility_db_dir: utility_db_dir
      humann_extra_options: humann_extra_options
    out:
      - genefamilies
      - pathabundance
      - pathcoverage
      - log_file
    scatter: [input_file, prefix]
    scatterMethod: dotproduct
