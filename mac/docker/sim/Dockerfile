# Verilator のベンチ (make -C arty simb など)。Mac のアーキテクチャのまま
# 動く (Apple Silicon なら arm64 で、Rosetta は使わない)。Ubuntu 24.04 の
# Verilator は 5.020 で、著者の Linux の PC と同じ。
FROM ubuntu:24.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      verilator build-essential make patch gawk python3 git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /work
