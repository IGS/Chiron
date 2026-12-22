FROM ubuntu:24.04

# avoid prompting for user interaction while installing
ENV DEBIAN_FRONTEND=noninteractive

# set conda directory and add to path
ENV CONDA_DIR=/opt/conda
ENV PATH=/opt/conda/bin:$PATH

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      bzip2 \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL \
      "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-$(uname -m).sh" \
      -o /tmp/miniforge.sh \
 && bash /tmp/miniforge.sh -b -p "$CONDA_DIR" \
 && rm /tmp/miniforge.sh

RUN conda install -y \
      -c conda-forge \
      -c bioconda \
      python=3.12 \
      metaphlan=4.1.1 \
 && conda clean -afy

RUN python --version

RUN uname -m \
 && conda info | grep platform \
 && command -v bowtie2 \
 && bowtie2 --version

ENV MPA_DB_DIR=/db
WORKDIR /work