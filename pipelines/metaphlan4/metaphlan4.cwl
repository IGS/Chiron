#!/usr/bin/env cwl-runner
cwlVersion: v1.2
label: BioBakery MetaPhlAn4 script
class: CommandLineTool

requirements:
  - class: InlineJavascriptRequirement

hints:
  - class: DockerRequirement
    dockerImageId: chiron-metaphlan4:latest

arguments:
  - position: 1
    valueFrom: |-
      ${
        if (inputs.input_file.length < 1) {
          throw new Error("input_file array must contain at least one file");
        }
        return inputs.input_file.map(function(f) {
          return f.path;
        }).join(",");
      }

inputs:
  input_file:
    label: One or more FASTQ files; they will be treated as part of a single sample
    type:
      type: array
      items: File
  db_dir:
    label: Local directory where the database has been installed
    type: Directory
    inputBinding:
      prefix: --bowtie2db
  db_index:
    label: Index/name of the database to be used
    type: string
    inputBinding:
      prefix: --index
  seq_prefix:
    label: Prefix to give to output files
    type: string
  bowtie2_out:
    inputBinding:
      prefix: --bowtie2out
      valueFrom: $(inputs.seq_prefix + '_bowtie2_out.bz2')
    type: string?
    default: 'bowtie2_out.bz2'
  sam_out:
    inputBinding:
      prefix: --samout
      valueFrom: $(inputs.seq_prefix + '.sam.bz2')
    type: string?
    default: 'sam.bz2'
  profile_out:
    inputBinding:
      position: 2
      valueFrom: $(inputs.seq_prefix + '_profile.txt')
    type: string?
    default: 'profile.txt'
  input_type:
    label: Type of input provided among fastq,fasta,bowtie2out,or sam
    inputBinding:
      prefix: --input_type
    type: string
  num_cores:
    inputBinding:
      prefix: --nproc
    type: int
    default: 2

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