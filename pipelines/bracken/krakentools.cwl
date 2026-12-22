#!/usr/bin/env cwl-runner
cwlVersion: v1.2
class: CommandLineTool
label: Combine Kraken reports

requirements:
  DockerRequirement:
    dockerImageId: chiron-bracken:latest

baseCommand: [python3, /opt/KrakenTools/combine_kreports.py]

inputs:
  reports:
    type:
      type: array
      items: File
    inputBinding:
      prefix: -r
      position: 1

  output_name:
    type: string?
    default: combined.k2report
    inputBinding:
      prefix: -o
      position: 2

outputs:
  combined_report:
    type: File
    outputBinding:
      glob: $(inputs.output_name)