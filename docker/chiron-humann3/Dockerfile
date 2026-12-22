FROM chiron-metaphlan4:latest

RUN bowtie2 --version

RUN conda install -y \
      -c conda-forge \
      -c bioconda \
      python=3.12 \
      humann=3.9 \
      && conda clean -afy

RUN bowtie2 --version

ENV MPA_DB_DIR=/db
WORKDIR /work