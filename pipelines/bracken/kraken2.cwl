#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: Kraken2 script
class: CommandLineTool

requirements:
  - class: InlineJavascriptRequirement

hints:
  - class: DockerRequirement
    dockerImageId: chiron-bracken:latest

inputs:
  input_file:
    label: One or two FASTQ files; if two, they will be treated as paired-end reads
    type:
      type: array
      items: File
  database_path:
    label: Path to locally available database
    type: Directory
    inputBinding: --db

outputs:
  out_bowtie2:
    type: File
    outputBinding:
      glob: $('*' +inputs.bowtie2_out)
  out_sam:
    type: File
    outputBinding:
      glob: $('*' + inputs.sam_out)
  out_profile:
    type: File
    outputBinding:
      glob: $('*' + inputs.profile_out)
  out_prefix:
    type: string
    outputBinding:
      outputEval: $(inputs.seq_prefix)

baseCommand: ["metaphlan"]