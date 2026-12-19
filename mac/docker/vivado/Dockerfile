# Vivado 2025.2 (batch) の実行環境。Vivado は x86_64 Linux 専用なので
# linux/amd64 で作り、Apple Silicon では Docker Desktop の Rosetta で動かす。
# Vivado 本体はイメージに入れず、volume (/tools/Xilinx) に install.sh で入れる。
FROM --platform=linux/amd64 ubuntu:22.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      locales make patch gawk python3 git ca-certificates procps \
      libtinfo5 libncurses5 libx11-6 libxext6 libxrender1 libxtst6 libxi6 \
      libfreetype6 fontconfig libglib2.0-0 libc6-dev gcc g++ \
      libpixman-1-0 libunwind8 libelf1 \
    && sed -i 's/^# *en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && locale-gen \
    && rm -rf /var/lib/apt/lists/*
ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
# 何もしない libudev (udev-stub.c に理由)。route_design のあとの落ちを避ける
COPY udev-stub.c /opt/udev-stub/
RUN gcc -shared -fPIC -O2 -Wl,-soname,libudev.so.1 \
      -o /opt/udev-stub/libudev.so.1 /opt/udev-stub/udev-stub.c
ENV LD_PRELOAD=/opt/udev-stub/libudev.so.1
WORKDIR /work
