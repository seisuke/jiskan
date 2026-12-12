# jiskan の原資料

BDF は字形の高さで分類した。16ドットの字形はすべて [16px/](16px/) に、24ドットの字形はすべて [24px/](24px/) にある。各フォルダーで、X11 の原版と、後に文字を追加した版を見比べられる。

| 用途 | 16ドット | 24ドット |
|---|---|---|
| X11 の字形を調べる | [jiskan16](16px/jiskan16.bdf.gz) | [jiskan24](24px/jiskan24.bdf.gz) |
| JIS X 0213 第1面を使う | [2004年版](16px/jiskan16-2004-1.bdf.gz) | [2003年の改正案対応版](24px/jiskan24-2003-1.bdf.gz) |
| 第2面の漢字を使う | [JIS X 0213:2000 対応・バージョン1.06](16px/jiskan16-2000-2.bdf.gz) | [JIS X 0213:2000 対応](24px/jiskan24-2000-2.bdf.gz) |
| 半角の英数字を組み合わせる | [Sony 8×16](16px/8x16.bdf) | [Sony 12×24](24px/12x24.bdf) |

18・32・48ドットの BDF も同じ規則で収録した。[18px/](18px/)・[32px/](32px/)・[48px/](48px/)

直下には、全サイズに共通する資料を置いた。[JIS と Unicode の対応表](jisx0213-2004-std.txt)・[Sony の許諾文](COPYING-Sony)

## 入手先とファイルの照合

面別の BDF は配布元の gzip ファイルをそのまま収録した。X.Org と GNU の配布アーカイブから取り出した和文 BDF はこちらで gzip 圧縮した。以下の SHA-256 は展開後の BDF またはテキストについて計算した。

| ファイル | 配布元 | SHA-256 |
|---|---|---|
| [jiskan24-2003-1.bdf.gz](24px/jiskan24-2003-1.bdf.gz) | [CHISE](https://www.chise.org/dist/fonts/BDF/JISX0213/jiskan24-2003-1.bdf.gz) | `e84384f25dd39cf955240a06296a7d619e9785c74760729f49da6be85470d9d4` |
| [jiskan24-2000-1.bdf.gz](24px/jiskan24-2000-1.bdf.gz) | [Gentoo](https://distfiles.gentoo.org/distfiles/0d/jiskan24-2000-1.bdf.gz) | `507f20aef1ab857872b94b1a24d1eb6998d03bf9116ee0b57100da2eb8de2fbd` |
| [jiskan24-2000-2.bdf.gz](24px/jiskan24-2000-2.bdf.gz) | [Gentoo](https://distfiles.gentoo.org/distfiles/bd/jiskan24-2000-2.bdf.gz) | `feabc6ab4491186b457f121ae49fb5da1cb2f2df40d351764e8adc3b504b9ffa` |
| [jiskan16-2004-1.bdf.gz](16px/jiskan16-2004-1.bdf.gz) | [CHISE](https://www.chise.org/dist/fonts/BDF/JISX0213/jiskan16-2004-1.bdf.gz) | `6f10715b63b3807a986a9dbb7f9ad5e6605e89811b1b5a05cb5a6396d7b5ae7c` |
| [jiskan16-2000-1.bdf.gz](16px/jiskan16-2000-1.bdf.gz) | [CHISE](https://www.chise.org/dist/fonts/BDF/JISX0213/jiskan16-2000-1.bdf.gz) | `d9e34520ab459e4fafadada20ed5e0bd84608c811168e896a1bd01955f9a030c` |
| [jiskan16-2000-2.bdf.gz](16px/jiskan16-2000-2.bdf.gz) | [CHISE](https://www.chise.org/dist/fonts/BDF/JISX0213/jiskan16-2000-2.bdf.gz) | `cf23e5ba6760e3f5ec4132f186ba6f2fd87214253ca9ba32e60a7fee2dbadea7` |
| [12x24.bdf](24px/12x24.bdf) | [X.Org font-sony-misc 1.0.4](https://www.x.org/releases/individual/font/font-sony-misc-1.0.4.tar.xz) | `a0b1263d903b0b9bd5b5c39a8cba077f76b9b0294659b75a8104ec0224c3a354` |
| [8x16.bdf](16px/8x16.bdf) | [X.Org font-sony-misc 1.0.4](https://www.x.org/releases/individual/font/font-sony-misc-1.0.4.tar.xz) | `497f1cc5511023b636e6798886a7e43991fa8977a16c01d556e5f18f4ac2fd84` |
| jisx0213-2004-std.txt | [Project X0213](https://x0213.org/codetable/jisx0213-2004-std.txt) | `388ae7822cbf0aecff09b8466dd630ea343673d01a3c7df9d61947ad1ad5b2dd` |

## 当時の X11 版に関する記述

1991年の X11R5 リリースノートには、同梱の JIS 漢字フォントを JISX0208.1983-0 の符号化で使い、他の符号化への変換は避けるようにとの記述がある。ここで使ったのは後に JIS X 0213 へ拡張された BDF で、配布者の表記は下記のとおりである。1991年の記述が後の拡張版にどう引き継がれたかを明示する文書は確認できていない。[X11R5 の Font Changes](https://www.x.org/X11R5/#font-changes)

## 派生ファイルに引き継ぐ表示

- **24ドット拡張版**のBDFには public domain のコメントと、JIS X 9052-1983 から使用許諾を得た旨の `COPYRIGHT` プロパティが併記されている。来歴の記録として両方を残す。規格票そのものの再配布についてはこの記述から判断しない。[2003年版配布元](https://www.chise.org/dist/fonts/BDF/JISX0213/)
- **16ドット拡張版**はヘッダーに Public Domain と記し、今村俊幸氏・花高信哉氏の配布資料も商用・非商用を含む利用について説明している。原BDFにある作者・協力者の表記を保存した。[今村氏・花高氏の説明](https://sources.debian.org/data/main/x/xfonts-jisx0213/0%2B20040511-4/jisx0213.html)
- **Sony 8×16・12×24** はコメントに Copyright 1989 by Sony Corp.、プロパティに Copyright (c) 1987, 1988 Sony Corp. と記す。配布物に著作権表示、付属文書に著作権表示と許諾文を含める条件等がある。字形を埋め込む Wasm やデータファイルの配布にもこの表示と許諾文を添える。[同梱した Sony 許諾文](COPYING-Sony)・[X.Org 配布物](https://www.x.org/releases/individual/font/font-sony-misc-1.0.4.tar.xz)
- **Unicode 対応表**は earthian、I'O、Project X0213 の著作権表示を含み、使用・改変・配布を認めている。上流の表頭を保存した。[対応表の原文](https://x0213.org/codetable/jisx0213-2004-std.txt)

## X.Org と GNU のアーカイブ内のファイル名

| 元アーカイブ内のファイル | 展開後 SHA-256 |
|---|---|
| X.Org 1.0.4 / [jiskan16.bdf](16px/jiskan16.bdf.gz) | `e9ee1273ce9d6675e8f4a24e49e0d89ec49f003f464d22828af48915dd8f6dbf` |
| X.Org 1.0.4 / [jiskan24.bdf](24px/jiskan24.bdf.gz) | `e1b49ca8fbd735014166aa51ca50f0b01ab68a964dbd842ccbf229f6e162852e` |
| GNU 1.1 / Japanese/[kanji18.bdf](18px/kanji18.bdf.gz) | `d544abcb8c7bd46399486161b5f8d3b350d7594cc3984ac471a0f319387d8041` |
| GNU 1.1 / Japanese/[jiskan16-1978.bdf](16px/jiskan16-1978.bdf.gz) | `f5896b9c390c231b6d5db5c26235da5cc890396d4072401027c392c12b2f3635` |
| GNU 1.4.2 / Japanese/[j90-16.bdf](16px/j90-16.bdf.gz) | `db8c389dc55b106433495a2f6be8b6c547599cc01b1fd62cf39e016ff8fc5f91` |
| GNU 1.4.2 / Japanese/[jksp16.bdf](16px/jksp16.bdf.gz) | `c05b62fd600d2d7b8704151d6c9e467e64408ee6d98126a496f88725e07e358d` |
| GNU 1.4.2 / Japanese/[j83-18.bdf](18px/j83-18.bdf.gz) | `68a9c0e4d3fbee5b19a14d6290fbad12d375cbfa3ed3e49ce906c74861a7de84` |
| GNU 1.4.2 / Japanese.BIG/[jiskan32.bdf](32px/jiskan32.bdf.gz) | `6fd34eaa50de12970e59fe1a4aa21306a2aaec091a761fdb6099959b1e37cd62` |
| GNU 1.4.2 / Japanese.BIG/[jiskan48.bdf](48px/jiskan48.bdf.gz) | `6bdb2de1504a8232211db3fa73de3be3f39cf55fba87e9031a821ac7fd1c3e0f` |

歴史資料は各BDFのコメントと権利表示を保持する。GNU 1.1 の `kanji18.bdf` には Public domain とある。X.Org 版と GNU 1.4.2 の18・32・48ドット派生版には元の JIS 字形の使用許諾に関する表記、安岡氏に由来する上表の3ファイルには Public Domain の表記がある。[X.Org アーカイブ](https://www.x.org/releases/individual/font/font-jis-misc-1.0.4.tar.xz)・[GNU 1.1 Japanese](https://ftp.gnu.org/old-gnu/intlfonts/intlfonts-1.1-split/Japanese.tar.gz)・[GNU 1.4.2](https://ftp.gnu.org/gnu/intlfonts/intlfonts-1.4.2.tar.gz)

別途照合した拡張版変更表 `jiskan24-2003-mod.txt` の SHA-256 は `2aae14f8dba39cd06bd49fe3015c0982cec2bd3a7738d3e4abaa32c45d64df7a`。[変更表の保存版](https://web.archive.org/web/20030805093800id_/http://gitatsu.hp.infoseek.co.jp/bdf/jiskan24-2003-mod.txt)
