#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: Kraken2 script
class: CommandLineTool

requirements:
  - class: InlineJavascriptRequirement

hints:
  - class: DockerRequirement
    dockerImageId: chiron-bracken:latest

baseCommand: [bracken]

inputs:
  input_report:
    label: Kraken report file input for Bracken
    type: File
    inputBinding:
      prefix: -i
  database_path:
    label: Bracken database directory
    type: Directory
    inputBinding:
      prefix: -d
  prefix:
    type: string
    default: 'sample'

arguments:
  - prefix: -o
    valueFrom: $(inputs.prefix + ".bracken.tsv")
  - prefix: -w
    valueFrom: $(inputs.prefix + ".breport")

outputs:
  bracken_output:
    type: File
    outputBinding:
      glob: "$(inputs.prefix + '.bracken.tsv')"
  kraken_report:
    type: File
    outputBinding:
      glob: "$(inputs.prefix + '.breport')"