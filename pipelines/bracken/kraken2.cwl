#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: Kraken2 script
class: CommandLineTool

requirements:
  - class: InlineJavascriptRequirement

hints:
  - class: DockerRequirement
    dockerImageId: chiron-bracken:latest

baseCommand: [kraken2]

inputs:
  reads:
    label: One FASTQ for single-end, or two FASTQs in R1/R2 order for paired-end
    type:
      type: array
      items: File
    inputBinding:
      position: 10
  database_path:
    label: Kraken2 locally available database directory
    type: Directory
    inputBinding:
      prefix: --db
      position: 1
  threads:
    type: int
    default: 8
    inputBinding:
      prefix: --threads
      position: 2
  prefix:
    label: prefix to use for output files
    type: string
    default: 'sample'

arguments:
  - position: 3
    valueFrom: '$(inputs.reads.length === 2 ? "--paired" : null)'
  - position: 4
    prefix: --output
    valueFrom: $(inputs.prefix).kraken2
  - position: 5
    prefix: --report
    valueFrom: $(inputs.prefix).k2report

outputs:
  kraken2_report:
    type: File
    outputBinding:
      glob: $('*' + inputs.prefix + '.k2report')
  kraken2_output:
    type: File
    outputBinding:
      glob: $('*' + inputs.prefix + '.kraken2')