#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: BioBakery HUMAnN3 script
class: CommandLineTool

requirements:
  - class: InlineJavascriptRequirement

hints:
  - class: DockerRequirement
    dockerImageId: chiron-humann3:latest

arguments:
  - valueFrom: |
        set -euo pipefail
        export PYTHONWARNINGS="ignore::SyntaxWarning"
        humann \
            --input "$(inputs.input_file.path)" \
            --threads "$(inputs.num_cores)" \
            --output . \
            --output-basename "$(inputs.prefix)" \
            --metaphlan-options "--bowtie2db $(inputs.metaphlan_db_dir.path) --index $(inputs.metaphlan_db_index)" \
            --nucleotide-database $(inputs.nucleotide_db_dir.path) \
            --protein-database $(inputs.protein_db_dir.path) \
            $(inputs.humann_extra_options)
inputs:
  input_file:
    label: One FASTQ file representing the reads from a sample
    type: File
  prefix:
    label: Prefix to be used for output files
    type: string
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
    type: File
    outputBinding:
      glob: "*_genefamilies.tsv"
  pathabundance:
    type: File
    outputBinding:
      glob: "*_pathabundance.tsv"
  pathcoverage:
    type: File
    outputBinding:
      glob: "*_pathcoverage.tsv"
  metaphlan_profile:
    type: File?
    outputBinding:
      glob: "*_humann_temp/*_metaphlan_bugs_list.tsv"
  log_file:
    type: File?
    outputBinding:
      glob: "*_humann_temp/*.log"

baseCommand: ["/bin/bash", "-c"]