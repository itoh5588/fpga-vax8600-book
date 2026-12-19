#!/bin/bash
# Vivado 2025.2 を volume /tools/Xilinx に入れる (コンテナ内で 1 回だけ)。
#   docker compose run --rm vivado docker/vivado/install.sh docker/vivado/installer/<SRC>
# <SRC> は次のどれか:
#   - Web インストーラ (*_Lin64.bin): その場で約 45 GB をダウンロード。
#     AMD アカウントのメールとパスワードを聞かれる
#   - ダウンロードイメージ (別の機械で "Download Image (Install Separately)"
#     で作ったもの): xsetup のあるフォルダ、またはその .tar.gz。オフライン
# 製品 (Vivado) とエディション (Vivado ML Standard) の選択を聞かれる。
# デバイスは Spartan-7 だけにする。
set -e
SRC=$1
X=/tmp/xinst
if [ -f "$SRC/xsetup" ]; then
    X=$SRC
elif [ -f "$SRC" ] && [[ "$SRC" == *.bin ]]; then
    rm -rf $X
    sh "$SRC" --keep --noexec --target $X
elif [ -f "$SRC" ] && [[ "$SRC" == *.tar.gz || "$SRC" == *.tgz ]]; then
    rm -rf $X && mkdir -p $X
    tar xzf "$SRC" -C $X
    X=$(dirname "$(find $X -maxdepth 3 -name xsetup -type f | head -1)")
else
    echo "usage: $0 <*_Lin64.bin | image dir | image .tar.gz>"; exit 1
fi
cd "$X"
if [[ "$SRC" == *.bin ]]; then
    ./xsetup -b AuthTokenGen
fi
./xsetup -b ConfigGen
CFG=$HOME/.Xilinx/install_config.txt
# 入れ先を volume に、デバイスは Spartan-7 だけ、DocNav なども外す
python3 - "$CFG" <<'PY'
import sys
p = sys.argv[1]
lines = open(p).read().splitlines()
for i, l in enumerate(lines):
    if l.startswith('Destination='):
        lines[i] = 'Destination=/tools/Xilinx'
    elif l.startswith('Modules=') and l != 'Modules=':
        # "Spartan-7 FPGAs" だけ 1、ほか (他デバイス, Vitis, DocNav, PDM ...) は 0。
        # 空のときはそのまま: デバイスを絞って作ったダウンロードイメージ
        # (Standard + Spartan-7 だけなど) では、ConfigGen が空で出し、
        # イメージに入っているものがそのまま入る
        mods = []
        for m in l[len('Modules='):].split(','):
            name = m.rpartition(':')[0]
            mods.append(f"{name}:{1 if name.startswith('Spartan-7') else 0}")
        lines[i] = 'Modules=' + ','.join(mods)
open(p, 'w').write('\n'.join(lines) + '\n')
PY
echo "---- $CFG"
grep -E '^(Edition|Product|Destination|Modules)=' "$CFG" | tr ',' '\n'
read -p "この内容で入れますか? [y/N] " a
[ "$a" = y ] || exit 1
./xsetup -a XilinxEULA,3rdPartyEULA -b Install -c "$CFG"
echo "done: /tools/Xilinx/2025.2/Vivado/settings64.sh"
