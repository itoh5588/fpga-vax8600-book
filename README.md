# 『れがしーなOS達: FPGAで動かす VAX 8600 と 4.3BSD・VMS』サポートページ

伊藤明雄 著『れがしーなOS達: FPGAで動かす VAX 8600 と 4.3BSD・VMS』（2026年12月28日 第1版第1刷発行）のサポートページです。お知らせ、正誤表、本書のコマンドをまとめたスクリプトの案内、Web 付録、本書に出てくるリンクの一覧を載せています。

<a href="https://www.amazon.co.jp/dp/B0HXZ92F2Q"><img src="cover.jpg" width="300" alt="『れがしーなOS達: FPGAで動かす VAX 8600 と 4.3BSD・VMS』の表紙。VAX-11/780 のロゴの写真と、Arty S7 の基板の写真が上下に並ぶ"></a>

本書は Kindle 版で読めます：[Amazon.co.jp の本書のページ](https://www.amazon.co.jp/dp/B0HXZ92F2Q)

- [お知らせ](#お知らせ)
- [正誤表](ERRATA.md)
- [本書のコマンドを入力せずに使う](#本書のコマンドを入力せずに使う)
- [Web 付録　Mac（Apple Silicon）で使う](mac/README.md)
- [誤りや質問を知らせる](#誤りや質問を知らせる)
- [リンク集](#リンク集)

## お知らせ

新しいものを上に書きます。

- 2026-12-28　第1版第1刷を発行しました。[Amazon.co.jp の本書のページ](https://www.amazon.co.jp/dp/B0HXZ92F2Q)で販売しています。
- 2026-12-21　[本書のコマンドを入力せずに使う](#本書のコマンドを入力せずに使う)方法の説明を加えました。
- 2026-12-20　サポートページと[配布ファイル（book-v1）](https://github.com/itoh5588/dec_vax/releases/tag/book-v1)を公開しました。本は 2026年12月28日に発行の予定です。
- 2026-12-20　[Web 付録「Mac（Apple Silicon）で使う」](mac/README.md)を公開しました。本書は Windows 11 の PC を前提に書いていますが、同じことを Mac で行う方法をまとめました。回路を自分でビルドするための docker のキットもあります。

## 本書のコマンドを入力せずに使う

本書に出てくるコマンドを、節ごとに一つのファイルにまとめた [book-scripts](https://github.com/itoh5588/dec_vax/tree/book-v1/book-scripts) を用意しています。PC で使うコマンドはスクリプトになっているので、一つずつ入力しなくても、ファイルを実行すれば進められます。ファイル名は `Chapter03-1-download-bit.ps1` のように、本の章と、その中の順番に合わせてあります。

| ファイルの末尾 | 使い方 |
| --- | --- |
| `.ps1` | Windows の PowerShell で実行する |
| `.sh` | Ubuntu の端末で実行する |
| `.tcl` | Vivado の Tcl Console で `source` する |
| `-43bsd.txt`、`-vms.txt` | 4.3BSD と VMS に打つ行の一覧。スクリプトではないので、見ながら一行ずつ打つ |

4.3BSD と VMS に打つ行は、端末に貼り付けないでください。基板のコンソールは一度に 1 文字しか受け取れないので、文字が落ちることがあります。

まとめて取得するには、[ZIP ファイル](https://github.com/itoh5588/dec_vax/archive/refs/tags/book-v1.zip)をダウンロードして展開し、中の `book-scripts` フォルダーを開きます。第3章の手順でソースを取得した場合は、`~/dec_vax/book-scripts` にあります。

PowerShell でスクリプトの実行が止められるときは、`book-scripts` フォルダーで次のように実行します。

```powershell
powershell -ExecutionPolicy Bypass -File .\Chapter03-1-download-bit.ps1
```

カードの装置名など、環境によって違う値は引数で渡します。ファイルの一覧と注意は、[book-scripts の説明](https://github.com/itoh5588/dec_vax/blob/book-v1/book-scripts/README.md)にあります。

## 誤りや質問を知らせる

本書の誤りに気づいたときや、手順どおりに進まないときは、このリポジトリの [Issues](https://github.com/itoh5588/fpga-vax8600-book/issues) で知らせてください（GitHub のアカウントが必要です）。「本の誤り」の書式を選ぶと、書く項目が出てきます。次のことがわかると、早く調べられます。

- 本の版と刷（奥付にあります）、章と節の見出し
- 誤りと思われる箇所の文と、正しいと思われる内容
- 手順の問題なら、PC の OS、使った配布物のタグ（`book-v1` など）、最後に表示された画面

VAX/VMS のディスクイメージや配布テープは、ここでは配布していません。

確かめた誤りは[正誤表](ERRATA.md)に載せ、このページのお知らせにも書きます。

## リンク集

本書に出てくるリンクを、章の順に並べました。電子書籍の端末でリンクが開けないときや、PC で作業するときに使ってください。

- 対応する版：タグ `book-v1`
- リンク先が移ったときは、このページを直します。本と違うときは、このページの URL を使ってください。

### よく使うもの

- [配布ファイル（GitHub Releases、book-v1）](https://github.com/itoh5588/dec_vax/releases/tag/book-v1)：`.bit`、4.3BSD の microSD のイメージ、SHA-256
- [arty/README.md](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/README.md)：回路の構成と `make` の目標（英語）
- [book-scripts](https://github.com/itoh5588/dec_vax/tree/book-v1/book-scripts)：本文のコマンドを節ごとに切り出したファイル

第3章でソースを取得するコマンド：

```sh
git clone --branch book-v1 https://github.com/itoh5588/dec_vax.git
```

第3章・第4章・第8章で配布ファイルを取得する場所：

```text
https://github.com/itoh5588/dec_vax/releases/download/book-v1
```

### はじめに

- [itoh5588/dec_vax](https://github.com/itoh5588/dec_vax)：本書の回路のリポジトリ

### 第2章　部品と道具を準備する

- [AMD のダウンロードページ（2025.2）](https://www.amd.com/en/support/downloads/adaptive-socs-and-fpgas/development-tools/2025-2.html)：Vivado Lab Edition を入れる
- [Tera Term のプロジェクトのページ](https://teratermproject.github.io/)：端末ソフト
- [Open SIMH](https://github.com/open-simh/simh)：回路や媒体を自分で作る場合

### 第3章　回路データを用意する

- [配布 `.bit` のリリースのページ（book-v1）](https://github.com/itoh5588/dec_vax/releases/tag/book-v1)

### 第4章　4.3BSD の microSD を用意する

- [配布イメージ（book-v1）](https://github.com/itoh5588/dec_vax/releases/tag/book-v1)：`43bsd-rp07.img.xz`

### 第6章　構成フラッシュへ保存する

- [Arty S7 Reference Manual（PDF）](https://digilent.com/reference/_media/reference/programmable-logic/arty-s7/arty-s7_rm.pdf)：JP1 の位置（第2節・図2.1）とフラッシュ（第4節）

### 第8章　4.3BSD が自分自身をビルドする

- [ソース入りの配布イメージ（book-v1）](https://github.com/itoh5588/dec_vax/releases/tag/book-v1)：`43bsd-rp07-src.img.xz`

### 第9章　VAX/VMS V4.6 のカードを作る

- [simtools](https://github.com/open-simh/simtools)：`ods2`

### 付録B　ブロック図と Verilog ファイルの対応

ソースはすべてタグ `book-v1` の版です。

- 全体の接続（ピン）：[arty_top_b.v](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/arty_top_b.v)
- 基板の上のシステム：[arty_sys.v](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/arty_sys.v)
- VAX の本体：[vax_core.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_core.v)
- CPU：[cpu.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/cpu.v)
- マイクロコード：[ucode.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/ucode.v)、[ucode.def](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/ucode.def)
- 演算：[alu.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/alu.v)、[div.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/div.v)、[fpunit.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/fpunit.v)、[decunit.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/decunit.v)
- 割込みと時計：[intrpt.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/intrpt.v)、[intclk.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/intclk.v)
- 8600 のコンソール：[cons86.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/cons86.v)、[console.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/console.v)、[constx.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/constx.v)、[consrx.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/consrx.v)
- 番地の変換（メモリー管理）：[mmu.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mmu.v)
- 命令の取出しのキャッシュ：[vcache.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/vcache.v)
- 主記憶のキャッシュ：[vax_cache.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_cache.v)
- DDR3L への接続：[arty_mem_mig.v](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/arty_mem_mig.v)
- 入出力のまとめ：[vax_io.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_io.v)
- SBIA（入出力の接続口）：[vax_sbi.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_sbi.v)
- UBA（Unibus）：[vax_uba.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_uba.v)
- RH780（Massbus）：[vax_mba.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_mba.v)
- RP07 ディスク：[vax_rp07.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_rp07.v)
- microSD：[arty_sdcard.v](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/arty_sdcard.v)
- SD の制御と信号：[sdspi_ctl.vhd](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/sdspi/sdspi_ctl.vhd)、[sdspi_phy.vhd](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/sdspi/sdspi_phy.vhd)
- DZ11（2 台目の端末）：[arty_dz11.v](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/rtl/arty_dz11.v)
- UART：[vax_uart.v](https://github.com/itoh5588/dec_vax/blob/book-v1/rtl/mister/vax_uart.v)
- [mkbootrom.py](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/tools/mkbootrom.py)：4.3BSD の `/boot` と VMB から、ブート ROM の中身（`bootrom.hex`）を作る。SW1 で選ぶ VMS の起動の入口もここで作る
- [Makefile](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/Makefile)：`make bit`、`make disk`、`make vms46`、`make flash` などの入口
- [build.tcl](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/tcl/build.tcl)：Vivado で読むファイルの一覧と、合成、配置、配線の手順
- [arty_s7_50_b.xdc](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/xdc/arty_s7_50_b.xdc)：ピンの割当てと、タイミングの制約
- [README.md](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/README.md)：英語の説明。本書の手順の元になった記録

### 付録C　参考文献とオンライン資料

#### BSD と歴史的背景

- [バークレーUNIXの20年](https://www.oreilly.co.jp/BOOK/osp/OpenSource_Web_Version/chapter03/chapter03.html)（Marshall Kirk McKusick 著、倉骨彰 訳）

#### VAX と VAX 8600

- [業界に痕跡を残して消えたメーカー　CPU設計に大きな影響を与えたDEC](https://ascii.jp/elem/000/001/199/1199091/)（大原雄介、ASCII.jp）
- [DEC の VAX の資料](http://bitsavers.org/pdf/dec/vax/)（bitsavers）

#### VAX/VMS

- [simtools](https://github.com/open-simh/simtools)（open-simh）

#### 回路のソースと SIMH

- [dec_vax](https://github.com/Maverick-Shark/dec_vax)（Maverick-Shark）
- [itoh5588/dec_vax](https://github.com/itoh5588/dec_vax)（本書の版）
- [Release book-v1](https://github.com/itoh5588/dec_vax/releases/tag/book-v1)（本書の版）
- [arty/README.md](https://github.com/itoh5588/dec_vax/blob/book-v1/arty/README.md)（本書の版）
- [SIMH](https://github.com/open-simh/simh)（open-simh）

#### 4.3BSD の配布物と利用条件

- [4.3BSD の配布物](https://www.tuhs.org/Archive/Distributions/UCB/4BSD/4.3BSD/)（TUHS）
- [Ancient UNIX の使用許諾](https://www.tuhs.org/Archive/Caldera-license.pdf)（Caldera International）
- [Installing 4.3 BSD on SIMH](https://gunkies.org/wiki/Installing_4.3_BSD_on_SIMH)（Computer History Wiki）

#### FPGA・ディジタル回路設計の日本語入門書

- [作ろう！CPU ― 基礎から理解するコンピューターのしくみ](https://book.mynavi.jp/manatee/books/detail/id=117231)（上原 周）
- [Verilog HDLで学ぶコンピュータアーキテクチャ](https://www.coronasha.co.jp/np/isbn/9784339029406/)（浅川 毅、四柳 浩之、土屋 秀和）
- [SystemVerilogによるFPGA/ディジタル回路設計入門](https://www.ohmsha.co.jp/book/9784274231018.html)（小林 和淑 監修・共著、寺澤 真一、吉河 武文、塩見 準、門本 淳一郎 共著）

#### FPGA 基板・開発ツール・端末

- [Arty S7 Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/arty-s7/arty-s7_rm.pdf)（Digilent）
- [Downloads 2025.2](https://www.amd.com/en/support/downloads/adaptive-socs-and-fpgas/development-tools/2025-2.html)（AMD）
- [Vivado Design Suite User Guide: Programming and Debugging（UG908）](https://docs.amd.com/r/2022.1-English/ug908-vivado-programming-debugging/Programming-Configuration-Memory-Devices)（AMD）
- [balenaEtcher](https://etcher.balena.io/)（balena）
- [Tera Term](https://teratermproject.github.io/)（Tera Term プロジェクト）
- [picocom manual](https://raw.githubusercontent.com/npat-efault/picocom/master/picocom.1.md)（picocom プロジェクト）
- [usbipd-win](https://github.com/dorssel/usbipd-win)（dorssel）

#### 写真の出典

- [RP07 Disk Drive Service Manual](http://bitsavers.org/pdf/dec/disc/rp07/ER-ORP07-SV_RP07_ServiceMan_Oct80.pdf)（bitsavers.org）
- VAX-11/780 の帯（「はじめに」）（Emiliano Russo（Associazione Culturale VerdeBinario）、パブリックドメイン）：[Wikimedia Commons](<https://commons.wikimedia.org/wiki/File:Vax_11-780_(2).jpg>)
- VAX-11/780（第1章）（Emiliano Russo（Associazione Culturale VerdeBinario）、パブリックドメイン）：[Wikimedia Commons](https://commons.wikimedia.org/wiki/File:VAX_11-780_intero.jpg)
- VT100（Jason Scott、[CC BY 2.0](https://creativecommons.org/licenses/by/2.0/)）：[Wikimedia Commons](https://commons.wikimedia.org/wiki/File:DEC_VT100_terminal.jpg)
- Bill Joy（「はじめに」、一部を切り抜き）（Joi Ito、[CC BY 2.0](https://creativecommons.org/licenses/by/2.0/)）：[Wikimedia Commons](<https://commons.wikimedia.org/wiki/File:Bill_Joy_and_Paul_Saffo_at_World_Economic_Forum_(Davos)--2003-01-20.jpg>)
- デービッド・カトラー（第9章）（John P. Beck、[CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)）：[Wikimedia Commons](https://commons.wikimedia.org/wiki/File:DavidCutler_WindowsAzure.JPG)
