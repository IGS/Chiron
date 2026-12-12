FROM ubuntu:24.04

ARG KRAKEN2_VERSION=v2.17.1
ARG BRACKEN_VERSION=v3.1

# avoid prompting for user interaction while installing
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update
RUN apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    git \
    perl \
    python3 \
    python-is-python3 \
    wget \
    rsync \
    zlib1g-dev
RUN rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/DerrickWood/kraken2.git /tmp/kraken2 \
    && git -C /tmp/kraken2 checkout "${KRAKEN2_VERSION}" \
    && /tmp/kraken2/install_kraken2.sh /opt/kraken2 \
    && ln -s /opt/kraken2/kraken2 /usr/local/bin/kraken2 \
    && ln -s /opt/kraken2/kraken2-build /usr/local/bin/kraken2-build \
    && ln -s /opt/kraken2/kraken2-inspect /usr/local/bin/kraken2-inspect

RUN git clone https://github.com/jenniferlu717/Bracken.git /opt/Bracken \
    && git -C /opt/Bracken checkout "${BRACKEN_VERSION}" \
    && cd /opt/Bracken/src \
    && make \
    && ln -s /opt/Bracken/bracken /usr/local/bin/bracken \
    && ln -s /opt/Bracken/bracken-build /usr/local/bin/bracken-build

WORKDIR /work
CMD ["bash"]