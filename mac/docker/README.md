# VAX 8600 on Arty S7 を Mac (Apple Silicon) でビルドするキット

『れがしーなOS達: FPGAで動かす VAX 8600 と 4.3BSD・VMS』の回路 (`itoh5588/dec_vax`) を、Apple Silicon の Mac でビルドするための docker compose のキットです。詳しい説明は、サポートページの Web 付録「Mac (Apple Silicon) で使う」にあります。

**配布 `.bit` を使うだけなら、このキットは要りません。** 構成は `openFPGALoader`、端末は `picocom` で、Mac から直接できます (下の 5 節)。

| 作業 | どこで | 使うもの |
|---|---|---|
| `make -C arty mig` / `bit` | コンテナ `vivado` (x86_64、Rosetta) | Vivado 2025.2 |
| `make -C arty simb` | コンテナ `sim` (arm64 のまま) | Verilator 5.020 |
| 構成とフラッシュへの書込み | Mac | openFPGALoader |
| 端末 | Mac | picocom |

Docker Desktop for Mac はコンテナに USB を渡せないので、構成と端末は Mac で行います。

著者の確認 (2026-12-19、Apple M3、メモリー 16 GB、macOS 27.2.1、Docker Engine 27.3.1): arty-speed `da59b9b` で `make -C arty bit NIC=none VMB=...` が 7 分 34 秒、WNS +1.162 ns / WHS +0.021 ns (本書の第3章と同じ)。基板で 4.3BSD の `login:` まで。

## 1. 置き場所

`dec_vax` の直下に `docker/` を置きます。コンテナは `dec_vax` を `/work` として見ます。

```sh
cd ~
git clone --branch book-v1 https://github.com/itoh5588/dec_vax.git
tar xzf vax8600-mac-kit-*.tgz -C ~/dec_vax
ls ~/dec_vax/docker/compose.yaml ~/dec_vax/arty/Makefile
```

(著者が確かめたのは `da59b9b` です。`book-v1` は、これに `book-scripts/` を足しただけで、回路は同じです。)

## 2. Docker Desktop の設定

Settings で設定し、Apply & Restart を押します。

- General: 「Use Rosetta for x86_64/amd64 emulation on Apple Silicon」を ON
- Resources: メモリー **12 GB 以上**、スワップ 4 GB (8 GB だと合成の途中で `Killed` になります。Vivado の最大メモリーは約 4.5 GB)

## 3. イメージを作り、Vivado を入れる (1 回だけ)

Vivado 本体はキットに入っていません (約 51 GB、AMD の許諾で再配布できません)。入れ先は Mac 側のフォルダにします。

```sh
cd ~/dec_vax/docker
cp .env.example .env          # XILINX_DIR を自分のフォルダに書き換える
docker compose build
```

### インストーラを用意する

AMD のサイト (AMD アカウントが要る) から、**Linux 用**のものを入手します。`install.sh` には、次の 3 つのどれかを渡せます。

| 渡すもの | 中身 | 著者の確認 |
|---|---|---|
| ダウンロードイメージのフォルダ | `xsetup` のあるフォルダ (例: `Xilinx/2025.2/`) | 確かめた |
| ダウンロードイメージの `.tar.gz` | 上のフォルダをまとめたもの。`install.sh` がコンテナの中で展開する | 試していない |
| Web インストーラ (`FPGAs_AdaptiveSoCs_Unified_SDI_2025.2_*_Lin64.bin`) | 約 360 MB。コンテナの中で AMD のアカウントでログインし、約 45 GB を取得する | 試していない |

**ダウンロードイメージの作り方** (著者の方法): Linux の PC (WSL2 の Ubuntu でもよい。WSLg で画面が出る) で Web インストーラを起動し、ログインして「Download Image (Install Separately)」を選びます。プラットフォームは Linux、製品は Vivado、エディションは Vivado ML Standard、デバイスは **Spartan-7 だけ**にします。約 18 GB のフォルダ `Xilinx/2025.2/` ができます。Mac には zip などにまとめて運びます。

### インストーラの置き場所

コンテナから見えるのは `dec_vax` (`/work`) の中だけです。置き場所は次のどちらかにします。

- **A. Mac の好きな場所に置き、`-v` でコンテナに見せる** (著者の方法)。`dec_vax` を大きくしないですみます。
- **B. キットの `docker/vivado/installer/` に置く**。コンテナからは `/work/docker/vivado/installer/` に見えるので、`-v` は要りません。この場所は `.gitignore` に入れてあり、git には入りません (著者は A で入れたので、B は試していません)。

空き容量は、インストーラ (zip のまま運ぶならその分も) と、入れた後の Vivado (約 51 GB、3 節の `XILINX_DIR`) の両方が要ります。著者の場合、zip 18.6 GB、展開後 18 GB、Vivado 51 GB でした。

zip で運んだときは、Mac で展開してから実行権限を付け直します。zip の中の `xsetup` は実行権限が落ちていることがあり、そのままでは `Permission denied` になります。`install.sh` は zip を直接読めません。

```sh
unzip ~/Downloads/Xilinx.zip -d ~/Downloads             # ~/Downloads/Xilinx/2025.2/xsetup ができる
chmod -R u+rwx ~/Downloads/Xilinx
ls -l ~/Downloads/Xilinx/2025.2/xsetup                  # -rwx で始まること
```

### インストールする

```sh
cd ~/dec_vax/docker

# A: ダウンロードイメージを Mac の好きな場所に置いた場合 (例: ~/Downloads/Xilinx/2025.2)
docker compose run --rm -v ~/Downloads/Xilinx:/inst vivado docker/vivado/install.sh /inst/2025.2

# B: キットの中に置いた場合 (docker/vivado/installer/Xilinx/2025.2)
docker compose run --rm vivado docker/vivado/install.sh docker/vivado/installer/Xilinx/2025.2

# Web インストーラ (.bin) を docker/vivado/installer/ に置いた場合 (著者は試していない)
docker compose run --rm vivado docker/vivado/install.sh docker/vivado/installer/FPGAs_AdaptiveSoCs_Unified_SDI_2025.2_*_Lin64.bin
```

途中で 3 回答えます。製品は **Vivado** の番号 (`2`)、エディションは **Vivado ML Standard** の番号 (`1`)、最後の確認は、`Destination=/tools/Xilinx` を確かめて `y`。`Modules=` は、Spartan-7 だけのイメージでは空になり、イメージの中身がそのまま入ります。著者の Mac では 42 分かかりました。最後の `installLibs.sh` の案内は、実行しなくてかまいません (要るライブラリはイメージに入れてあります)。

```sh
docker compose run --rm vivado bash -c '. /tools/Xilinx/2025.2/Vivado/settings64.sh && vivado -version'
```

`vivado v2025.2 (64-bit)` と出れば準備ができています。インストーラ (ダウンロードイメージ、zip、`.bin`) は、もう消してかまいません。ただし、入れ直すときにまた要るので、ほかのディスクに残しておくと安心です。

## 4. ビルド

本書の第3章と違い、コンテナには SIMH を入れていないので、`make disk` は動きません。ブート ROM に入れる 4.3BSD の `/boot` は、配布イメージで動いている基板から取り出して、`arty/43bsd/work/boot.aout` に置きます (手順は Web 付録)。この場所に `/boot` があれば、`make` はディスクイメージを作りません。

```sh
cd ~/dec_vax/arty
mkdir -p 43bsd/work
# (ここで 43bsd/work/boot.aout を用意する)
curl -fL -o 43bsd/work/vmb.exe https://github.com/open-simh/simh/raw/master/VAX/vmb.exe

cd ~/dec_vax/docker
docker compose run --rm vivado make -C arty mig
docker compose run --rm vivado make -C arty bit NIC=none VMB=43bsd/work/vmb.exe
grep "^TIMING" ../arty/build/vivadonone/vivado.log
```

著者の Mac では `mig` が約 3 分、`bit` が約 7 分半でした。できるのは `arty/build/vivadonone/arty_top_b.bit` です。

Verilator のベンチ:

```sh
docker compose run --rm sim make -C arty simb NIC=none
```

(著者の Mac ではビルドに約 9 秒。ベンチで 4.3BSD を起動するところまでは試していません。)

## 5. 構成と端末 (Mac)

```sh
brew install openfpgaloader picocom
openFPGALoader -b arty_s7_50 --detect
openFPGALoader -b arty_s7_50 ../arty/build/vivadonone/arty_top_b.bit       # JTAG (電源を切ると消える)
```

フラッシュへの保存は `-f` を付けます (著者は Mac からは試していません)。書き換える前に 4.3BSD を `/etc/halt` で止め、`halting (in tight loop)` が出るまで待ちます。

基板をつなぐと `/dev/cu.usbserial-<番号>0` (JTAG) と `...1` (コンソール) が出ます。

```sh
picocom -b 115200 -d 7 -p e /dev/cu.usbserial-XXXXXXXXXXXX1                # コンソール
picocom -b 9600   -d 7 -p e /dev/cu.usbserial-XXXXXXXX                     # 2 台目の端末 (JC、4.3BSD の tty00)
```

picocom の終わり方は Ctrl-A を押してから Ctrl-X です。

- **コンソールも 7 ビット・偶数パリティで開きます。** 線は 115200 8N1 ですが、4.3BSD はコンソールにもパリティを付けて送ってくるので、8N1 では `login:` の後の表示が化けます。7E1 と 8N1 は同じ 10 ビットの枠なので、そのまま読めます。
- コンソールモニタ (`>`) は 8 ビット目を落とさないので、モニタに打つときだけ 8N1 にします (picocom で Ctrl-A Ctrl-I と Ctrl-A Ctrl-Y)。本書の手順では、モニタに打つことはありません。
- コマンドは手で打ちます。コンソールは 1 文字ずつしか受け取れず、貼り付けると文字が落ちます。
- `screen` は 7 ビットを指定できないので勧めません。

## 6. うまくいかないとき

| 症状 | 原因と対応 |
|---|---|
| インストールが 99% で `the disk is full` | Docker の仮想ディスクに入りきらない。`.env` の `XILINX_DIR` で Mac 側のフォルダに入れる。失敗の残りは `docker volume rm docker_xilinx` で消す |
| `xsetup: Permission denied` | zip の展開で実行権限が落ちた。`chmod -R u+rwx` |
| `usage: ... install.sh` | 渡したパスに `xsetup` があるか |
| `make` が `Failed to load feature 'core'` (`lib*.so: cannot open`) | イメージが古い。`docker compose build vivado` |
| 合成の途中で `Killed` (`Error 137`) | Docker Desktop のメモリー。12 GB 以上 |
| 配線の後に `realloc(): invalid pointer` (`Error 134`) | イメージが古い。`docker compose build vivado` (`vivado/udev-stub.c` が入る) |
| `make` が `/boot` を作ろうとして SIMH で失敗する | `arty/43bsd/work/boot.aout` がない |
| `openFPGALoader` が `unable to open ftdi device` | 基板の電源と USB ケーブル (データ通信のできるもの) |
| 端末に何も出ない | 構成の前に端末を開いておく。2 台目の端末は変換器の配線と USB ケーブル |
| `login:` の後の表示が化ける | 端末を 7 ビット・偶数パリティにする |

## 7. キットの中身

| ファイル | 中身 |
|---|---|
| `compose.yaml` | 2 つのサービス。`..` を `/work` に、Vivado の入れ先を `/tools/Xilinx` に。`MAKEFLAGS` で `VIVADO_SETTINGS` をコンテナの中の場所にする |
| `.env.example` | `XILINX_DIR` (Vivado の入れ先) の見本 |
| `vivado/Dockerfile` | Ubuntu 22.04 (x86_64) と Vivado が要るライブラリ。`libpixman-1-0 libunwind8 libelf1` は `ldd` で見つけて足したもの |
| `vivado/install.sh` | Vivado をコンテナの中で入れる。入れ先を `/tools/Xilinx` に、デバイスを Spartan-7 だけにする |
| `vivado/udev-stub.c` | 何もしない `libudev`。配線の後、Vivado が WebTalk のために計算機の情報を集めるとき、Rosetta の上のコンテナでは `libudev` の中で落ちる。これを `LD_PRELOAD` で先に読ませて避ける |
| `sim/Dockerfile` | Ubuntu 24.04 と Verilator 5.020 |
