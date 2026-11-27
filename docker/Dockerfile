# Lingkungan build LineageOS 14.1 (Android 7.1) untuk SM-T285 (gtexslte).
# Basis Ubuntu 20.04: masih punya OpenJDK 8 + python2 yang dibutuhkan Nougat.
# Diadaptasi dari mdries14887/Lineage-gtexslte-build_guide (Nov 2023).
FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive TZ=Etc/UTC LC_ALL=C USER=android SHELL=/bin/bash

RUN apt-get update && apt-get install -y --no-install-recommends \
      bc bison build-essential ccache curl ca-certificates flex g++-multilib gcc-multilib \
      git git-lfs gnupg gperf imagemagick lib32readline-dev lib32z1-dev libelf-dev \
      liblz4-tool libsdl1.2-dev libssl-dev libxml2 libxml2-utils lzop pngcrush rsync \
      schedtool squashfs-tools xsltproc zip unzip zlib1g-dev libwxgtk3.0-gtk3-dev \
      libncurses5 libncurses5-dev lib32ncurses5-dev openjdk-8-jdk \
      python2 python3 python3-setuptools device-tree-compiler lib32stdc++6 cpio \
    && rm -rf /var/lib/apt/lists/*

# Build Nougat butuh `python` = python2. Tool `repo` dipanggil eksplisit lewat python3.
RUN ln -sf /usr/bin/python2 /usr/bin/python

# Jack server (Nougat) masih pakai TLSv1/1.1, yang dimatikan di JDK 8 modern.
RUN sed -i -E '/^jdk\.tls\.disabledAlgorithms=/ s/ TLSv1(\.1)?,//g' \
      /etc/java-8-openjdk/security/java.security \
    && grep '^jdk.tls.disabledAlgorithms=' /etc/java-8-openjdk/security/java.security

RUN curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o /usr/local/bin/repo \
    && chmod a+x /usr/local/bin/repo \
    && git config --global user.email "builder@smt285.local" \
    && git config --global user.name "SMT285 Builder" \
    && git config --global color.ui false

COPY local_manifests /opt/smt285/local_manifests
COPY patches /opt/smt285/patches
COPY scripts /opt/smt285/scripts
COPY tools /opt/smt285/tools
RUN chmod +x /opt/smt285/scripts/*.sh

ENV PATH=/opt/smt285/scripts:$PATH \
    USE_CCACHE=1 CCACHE_DIR=/src/.ccache \
    ANDROID_JACK_VM_ARGS="-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx4G"

WORKDIR /src
CMD ["/bin/bash"]
