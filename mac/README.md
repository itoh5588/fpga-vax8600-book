[サポートページに戻る](../README.md)

<a id="support-mac"></a>

# Web 付録　Mac（Apple Silicon）で使う

本書は、Windows 11 と WSL2 の Ubuntu を前提に書いた。この付録では、同じことを Apple Silicon の Mac で行う方法を記す。出版に間に合わなかったため、サポートページで公開する。

結論を先に書く。**配布 `.bit` を使うだけなら、Vivado は要らない。** 構成、フラッシュへの保存、二つの端末は、Mac に直接入る道具で済む。**自分でビルドする場合だけ**、Vivado を Docker のコンテナに閉じ込めて動かす。Vivado は x86_64 の Linux と Windows でしか動かないが、Docker Desktop は Apple Silicon の上で x86_64 の Linux を Rosetta で動かせる。著者の Mac では、本書の回路が Linux の PC と同じタイミングの結果で作れ、基板で 4.3BSD が `login:` まで起動した。

![著者の Mac と Arty S7。USB-C のハブを通して、基板の USB（構成とコンソール）と、2 台目の端末の USB–UART 変換ケーブルをつないでいる。基板に挿した赤い基板は Ethernet のシールドで、この付録の手順には要らない](mac-arty-s7.jpg)

| 本書の手順 | Windows + WSL2 | Mac |
| --- | --- | --- |
| 構成とフラッシュへの保存（第5章、第6章） | Vivado Lab Edition | openFPGALoader |
| 端末（第5章、第7章） | Tera Term | picocom |
| カードへの書込み（第4章 方法A） | balenaEtcher | balenaEtcher（Mac 版） |
| 回路のビルド（第3章 方法B） | WSL2 の Ubuntu と Vivado 2025.2 | Docker Desktop のコンテナと Vivado 2025.2 |

著者が試した環境は次のとおりである。

| 項目 | 版 |
| --- | --- |
| Mac | Apple M3（8 コア）、メモリー 16 GB、macOS 27.2.1 |
| Docker Desktop | Docker Engine 27.3.1 |
| Vivado | 2025.2（Vivado ML Standard、Spartan-7 だけ） |
| openFPGALoader | 1.2.0（Homebrew） |
| picocom | 2024-07（Homebrew） |

## Mac に入れる道具

Homebrew で入れる。

```sh
brew install openfpgaloader picocom
```

openFPGALoader は、FPGA への構成とフラッシュへの書込みを行う。Digilent の基板に載っている FTDI のチップを、そのまま使う。ドライバを別に入れる必要はない。picocom は端末ソフトで、Tera Term の代わりに使う。

基板を USB でつなぐと、`/dev/cu.usbserial-` で始まる装置が二つ増える。末尾が `0` のほうが JTAG、`1` のほうがコンソールである。

```sh
ls /dev/cu.usbserial-*
openFPGALoader -b arty_s7_50 --detect
```

`--detect` が `model xc7s50` を表示すれば、基板が見えている。

## 構成とフラッシュへの保存

第5章の JTAG での構成は、次のコマンドで行う。端末は先に開いておく（次節）。

```sh
openFPGALoader -b arty_s7_50 ~/vax-bitstream/arty_top_b.bit
```

最後に `done 1` と表示されれば、構成が終わっている。第5章と同じく、電源を切ると消える。

第6章のフラッシュへの保存は、`-f` を付ける。

```sh
openFPGALoader -b arty_s7_50 -f ~/vax-bitstream/arty_top_b.bit
```

フラッシュを書き換える前に、第6章と同じく、4.3BSD を止めておく。なお、著者が Mac から確かめたのは JTAG での構成までで、`-f` での保存は、まだ試していない。

## 端末

コンソールの線は 115200 bps・8N1 だが、picocom では 7 ビット・偶数パリティを指定して開く。

```sh
picocom -b 115200 -d 7 -p e /dev/cu.usbserial-XXXXXXXXXXXX1
```

`XXXXXXXXXXXX` は、基板ごとに違う番号である。picocom を終えるには、Ctrl-A を押してから Ctrl-X を押す。

7 ビットにするのは、4.3BSD がコンソールにも 7 ビットの文字に偶数パリティを付けて送ってくるからだ。8N1 のまま開くと、パリティの付いた 8 ビット目がそのまま文字の一部になり、`login:` の後の表示の一部が化ける。7 ビット・偶数パリティと 8N1 は、どちらも 1 文字がスタートビットを含めて 10 ビットなので、線の設定を変えずに読める。同じ理由で、macOS に最初から入っている `screen` は勧めない。`screen` では 7 ビットを指定できない。

ブート ROM とコンソールモニタの表示も、この設定で読める。ただし、コンソールモニタ（`>`）は、受け取った文字の 8 ビット目を落とさない。7 ビット・偶数パリティのまま Ctrl-P や Enter を押すと、モニタはそれを別の文字と受け取る。本書の手順では、モニタに直接打つことはないので、困ることはない。打つ必要があるときは、picocom で Ctrl-A Ctrl-I（データのビット数を切り替える）と Ctrl-A Ctrl-Y（パリティを切り替える）を押して、8 ビット・パリティなしにする。

コマンドは手で打つ。コンソールは一度に 1 文字しか受け取れないので、長いコマンドを貼り付けると、途中の文字が落ちる。著者が試したときは、`sum /boot` が `sum bot` になった。

第7章の 2 台目の端末（JC の DZ11）には、USB とシリアルの変換器を別につなぐ。変換器の装置名も `/dev/cu.usbserial-` で始まり、番号は変換器ごとに違う。4.3BSD の tty00 は 9600 bps・7 ビット・偶数パリティなので、picocom にそう指定する。`screen` では 7 ビットと偶数パリティを指定できない。

```sh
picocom -b 9600 -d 7 -p e /dev/cu.usbserial-XXXXXXXX
```

`login:` が出ないときは、付録Aの表のとおり、まず変換器の配線とケーブルを確かめる。著者は、変換器の USB ケーブルが抜けていたのに気づかず、しばらく原因を探した。

## カードへの書込み

第4章の方法Aは、balenaEtcher の Mac 版で同じように行える。書込みの後、macOS が「このコンピュータで読み取れないディスクです」と表示することがある。RP07 のイメージは macOS の形式ではないので、これで正しい。**「無視」**を選ぶ。「初期化」を選ぶと、書いたイメージが消える。なお、著者のカードは Linux で書いたもので、Mac 版の balenaEtcher では、まだ試していない。

## 自分でビルドする（第3章 方法B）

ここからは、回路を Mac で自分でビルドする読者だけが読む。

### 仕組み

Docker の設定と Vivado を入れる手順は、このフォルダのキット（[docker/](docker/)）にまとめてある。キットには二つのコンテナがある。

| コンテナ | 中身 | 動き方 |
| --- | --- | --- |
| `vivado` | Ubuntu 22.04（x86_64）、Vivado を動かすのに要るライブラリ | Docker Desktop の Rosetta で x86_64 の命令を訳して動かす |
| `sim` | Ubuntu 24.04、Verilator 5.020 | Apple Silicon の命令でそのまま動く |

Vivado 本体はキットに入っていない。約 50 GB と大きく、AMD の許諾で再配布もできないので、各自が AMD のサイトから取得して入れる。どちらのコンテナも、`dec_vax` の作業ツリーを `/work` として見るので、コンテナの中の `make` が作ったものは、そのまま Mac のファイルとして残る。

構成と端末は、前節までの Mac の道具で行う。Docker Desktop は、コンテナに USB の装置を渡せないからだ。

### ソースを入手してキットを置く

第3章と同じく、タグ `book-v1` の版を取得する。続けて、このフォルダのキット（[vax8600-mac-kit-book-v1.tgz](vax8600-mac-kit-book-v1.tgz)、中身は [docker/](docker/)）をダウンロードして、 `dec_vax` の直下に展開する。`docker/` というフォルダができる。

```sh
cd ~
git clone --branch book-v1 https://github.com/itoh5588/dec_vax.git
cd dec_vax
git rev-parse HEAD
tar xzf ~/Downloads/vax8600-mac-kit-*.tgz -C ~/dec_vax
ls ~/dec_vax/docker/compose.yaml
```

### Docker Desktop の設定

Docker Desktop の Settings で、次のように設定し、Apply & Restart を押す。

| 場所 | 設定 |
| --- | --- |
| General | 「Use Rosetta for x86_64/amd64 emulation on Apple Silicon」を ON |
| Resources | メモリー 12 GB 以上、スワップ 4 GB |

メモリーは既定の 8 GB では足りない。著者の Mac では、合成の途中で Vivado が強制終了された（`Killed`、`Error 137`）。Vivado が使ったメモリーは、最大で約 4.5 GB だった。そのほかに、Rosetta での翻訳とコンテナの分が要る。

### Vivado のインストーラを用意する

Vivado は、AMD のサイトから、AMD のアカウントでログインして入手する。Mac 用はないので、**Linux 用**を選ぶ。キットのスクリプトには、次の 3 つのどれかを渡せる。

| 渡すもの | 中身 | 著者の確認 |
| --- | --- | --- |
| ダウンロードイメージのフォルダ | `xsetup` のあるフォルダ（例: `Xilinx/2025.2/`）。約 18 GB | 確かめた |
| ダウンロードイメージの `.tar.gz` | 上のフォルダをまとめたもの。スクリプトがコンテナの中で展開する | 試していない |
| Web インストーラ（`FPGAs_AdaptiveSoCs_Unified_SDI_2025.2_*_Lin64.bin`） | 約 360 MB。コンテナの中で AMD のアカウントでログインし、約 45 GB を取得する | 試していない |

著者は、ダウンロードイメージを使った。作り方は次のとおりである。Linux の PC（WSL2 の Ubuntu でもよい。WSLg で画面が出る）で Web インストーラを起動し、ログインして「Download Image (Install Separately)」を選ぶ。プラットフォームは Linux、製品は Vivado、エディションは Vivado ML Standard、デバイスは **Spartan-7 だけ**にする。`Xilinx/2025.2/` というフォルダができるので、zip などにまとめて Mac に運ぶ。

### インストーラの置き場所

コンテナから見えるのは、`dec_vax` の中（`/work`）だけである。インストーラは、次のどちらかに置く。

| 置き場所 | コンテナへの見せ方 | 向いている場合 |
| --- | --- | --- |
| A　Mac の好きな場所（例: `~/Downloads/Xilinx/`） | `docker compose run` に `-v` を付けて、`/inst` に見せる | `dec_vax` を大きくしたくない（著者の方法） |
| B　キットの `docker/vivado/installer/` | `-v` は要らない。`/work/docker/vivado/installer/` に見える | コマンドを短くしたい。この場所は `.gitignore` に入っていて、git には入らない |

空き容量は、インストーラの分と、入れた後の Vivado の分の両方が要る。著者の場合、zip が 18.6 GB、展開したものが 18 GB、入れた後の Vivado が 51 GB だった。

zip で運んだときは、Mac で展開してから、実行権限を付け直す。zip の中の `xsetup` は実行権限が落ちていることがあり、そのままでは `Permission denied` になる。スクリプトは zip を直接読めない。

```sh
unzip ~/Downloads/Xilinx.zip -d ~/Downloads
chmod -R u+rwx ~/Downloads/Xilinx
ls -l ~/Downloads/Xilinx/2025.2/xsetup
```

最後の行が `-rwx` で始まればよい。

### Vivado を入れる

まず、Vivado の**入れ先**を決める。Vivado 本体は約 51 GB ある。Docker Desktop の仮想ディスク（既定で 60 GB 弱）には入りきらないので、Mac 側のフォルダに入れる。フォルダは APFS のディスクに置く。exFAT のディスクでは、シンボリックリンクと実行権限が使えない。入れ先は、キットの `.env` に書く。

```sh
cd ~/dec_vax/docker
cp .env.example .env
```

`.env` の `XILINX_DIR=` の行を、自分のフォルダ（例: `/Volumes/作業用のディスク/XilinxTools`）に書き換える。コンテナの中からは、どのフォルダも `/tools/Xilinx` に見える。

続けて、コンテナのイメージを作り、インストーラを渡して入れる。インストーラの置き場所によって、コマンドが違う。

```sh
docker compose build

# A: Mac の好きな場所に置いた場合（例: ~/Downloads/Xilinx/2025.2 に xsetup がある）
docker compose run --rm -v ~/Downloads/Xilinx:/inst vivado docker/vivado/install.sh /inst/2025.2

# B: キットの中に置いた場合（docker/vivado/installer/Xilinx/2025.2 に xsetup がある）
docker compose run --rm vivado docker/vivado/install.sh docker/vivado/installer/Xilinx/2025.2
```

スクリプトは製品とエディションを聞くので、Vivado（`2`）と Vivado ML Standard（`1`）を選ぶ。入れる内容を表示して確かめを求めるので、`Destination=/tools/Xilinx` であることを確かめて `y` を押す。`Modules=` は空で表示されることがある。Spartan-7 だけで作ったイメージでは、そうなる。そのときは、イメージの中身がそのまま入る。

著者の Mac では、展開に 42 分かかった。最後に `done: /tools/Xilinx/2025.2/Vivado/settings64.sh` と表示されれば終わりである。Vivado が動くことを確かめる。

```sh
docker compose run --rm vivado bash -c '. /tools/Xilinx/2025.2/Vivado/settings64.sh && vivado -version'
```

`vivado v2025.2 (64-bit)` と表示されればよい。インストーラは最後に `installLibs.sh` を実行するよう勧めるが、実行しなくてよい。必要なライブラリは、キットのイメージに入れてある。

入れ終わったら、インストーラ（展開したフォルダ、zip、`.bin`）は消してよい。ただし、入れ直すときにまた要るので、ほかのディスクに残しておくと安心だ。

### `/boot` を用意する

第3章の `make bit` は、最初に SIMH で 4.3BSD のディスクイメージを作り、そこからブート ROM に入れる `/boot` を取り出す。キットのコンテナには SIMH を入れていないので、Mac では `/boot` を別の方法で用意する。

配布イメージで 4.3BSD を起動できている読者は、動いている 4.3BSD から `/boot` を取り出せばよい。コンソールで root としてログインし、`uuencode` で `/boot` を文字にして端末に流す。それを Mac で記録して、元に戻す。

```sh
picocom -b 115200 -d 7 -p e --logfile /tmp/boot.log /dev/cu.usbserial-XXXXXXXXXXXX1
```

4.3BSD の側では、次の 2 行を打つ。

```text
# sum /boot
# uuencode /boot boot.aout
```

最後に `end` の行が出たら、picocom を終える。Mac で、記録から `begin` から `end` までを取り出して元に戻す。置き場所は、`make` が `/boot` を探す `arty/43bsd/work/boot.aout` である。

```sh
cd ~/dec_vax/arty
mkdir -p 43bsd/work
tr -d '\r' < /tmp/boot.log | sed -n '/^begin /,/^end$/p' | uudecode -o 43bsd/work/boot.aout
sum 43bsd/work/boot.aout
```

二つの `sum` の表示が同じなら、正しく取り出せている。著者の基板では `33674 27`（27,648 バイト）だった。この場所に `/boot` があれば、`make` はディスクイメージを作らない。

### 回路データを作る

VMB は Open SIMH のソースにある `VAX/vmb.exe` を使う。コンテナからは `dec_vax` の中しか見えないので、`arty/43bsd/work/` に置く。Open SIMH を clone していなければ、このファイルだけを取得すればよい。

```sh
cd ~/dec_vax/arty
curl -fL -o 43bsd/work/vmb.exe https://github.com/open-simh/simh/raw/master/VAX/vmb.exe
cd ~/dec_vax/docker
docker compose run --rm vivado make -C arty mig
docker compose run --rm vivado make -C arty bit NIC=none VMB=43bsd/work/vmb.exe
echo $?
grep "^TIMING" ../arty/build/vivadonone/vivado.log
```

`VIVADO_SETTINGS` は、キットがコンテナの中の場所に差し替えるので、指定しなくてよい。作られるものは、第3章と同じ `arty/build/vivadonone/arty_top_b.bit` である。

著者の Mac では、`make mig` が 2 分 55 秒、`make bit` が 7 分 34 秒かかった。Rosetta で訳しながら動かしているが、第3章の著者の PC（Ryzen 5 3600、約 9 分）より速かった。タイミングの結果と使用率は、第3章の Linux の PC と同じになった。

| 項目 | Mac（M3、Rosetta） | 第3章の Linux の PC |
| --- | --- | --- |
| `make bit` | 7 分 34 秒 | 9 分 6 秒 |
| WNS / WHS | +1.162 / +0.021 ns | +1.162 / +0.021 ns |
| Slice LUT | 30,278（92.88%） | 30,278（92.88%） |
| スライス | 8,131 / 8,150（99.77%） | 8,131 / 8,150（99.77%） |
| Vivado の最大メモリー | 約 4.5 GB | 約 3.6 GB |

`.bit` は、第5章と同じく openFPGALoader で構成する。著者の基板では、構成から 3 分 22 秒で 4.3BSD の `login:` が出た。

### うまくいかないとき

| 症状 | 原因と対応 |
| --- | --- |
| インストールが 99% で `the disk is full` | Docker の仮想ディスクに入りきらない。`.env` の `XILINX_DIR` で Mac 側のフォルダに入れる |
| インストールで `xsetup: Permission denied` | zip の展開で実行権限が落ちた。`chmod -R u+rwx` をやり直す |
| 確かめの表示に `Modules=:0` | キットの `install.sh` が古い。`y` を押さずに中止し、新しいキットを使う |
| `make` が `Failed to load feature 'core'` | イメージにライブラリが足りない（`libpixman-1.so.0` など）。新しいキットで `docker compose build vivado` をやり直す |
| 合成の途中で `Killed`（`Error 137`） | Docker Desktop のメモリーが足りない。12 GB 以上にする |
| 配線の後に `realloc(): invalid pointer`（`Error 134`） | 次の囲みのとおり。新しいキットで `docker compose build vivado` をやり直す |
| `openFPGALoader` が `unable to open ftdi device` | 基板の電源と USB ケーブル。データ通信のできるケーブルか |

### 囲み　配線の後で Vivado が落ちる

キットを作っている途中で、一番手間取ったのがこれだった。合成も配置も配線も終わり、「Routing Is Done.」と表示した直後に、Vivado が `realloc(): invalid pointer` で落ちる。設計にもメモリーにも関係がない。

Vivado が残した記録（`hs_err_pid*.log`）を読むと、落ちた場所は、配線の後に Vivado が利用状況を AMD に送る機能（WebTalk）のために、使っている計算機の情報を集める処理だった。その中で、ライセンスを扱うライブラリが Linux の `libudev` を読み込み、つながっている装置を数えようとして、`libudev` の中で落ちている。Rosetta の上のコンテナでは、この数え上げがうまくいかないらしい。

キットでは、何もしない `libudev`（どの関数も「何もない」と答える）を作り、Vivado に先に読み込ませて避けている。装置を数えないだけで、回路データには影響しない。
