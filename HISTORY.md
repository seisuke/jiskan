# jiskan の来歴と現存する資料

## 16ドット版と24ドット版の来歴

jiskan16 と jiskan24 のもとになったのは、JIS が表示装置用に定めた16ドットの字形と、プリンター用に定めた24ドットの字形である。MIT X Consortium は日本規格協会から両サイズのフォントを購入し、ビットマップフォント形式（BDF）に変換したものを X Window System の配布版（X11R5）に収録した。どちらも JIS X 0208 の6,877字を収めていた。[X11R5 のリリースノート](https://www.x.org/X11R5/#font-changes)・[両ファイルを収録した X11R5 の配布物](https://www.x.org/archive/X11R5/mit-3.tar.Z)

JIS X 0213 は、第3・第4水準の漢字などを加え、文字を第1面と第2面に分けて定めた。この規格に合わせて、今村俊幸氏と花高信哉氏は16ドット版を、gitatsu 氏は24ドット版を拡張し、それぞれの面に対応するフォントを配布した。[今村氏・花高氏の配布案内](https://sources.debian.org/data/main/x/xfonts-jisx0213/0%2B20040511-4/jisx0213.html)・[24ドット版の拡張者を記した移植者の配布案内](https://web.archive.org/web/20080101000000id_/http://members.at.infoseek.co.jp/yu_izumi/x11/)

| 時期と規格 | 16ドット版（jiskan16） | 24ドット版（jiskan24） |
|---|---|---|
| 1983～1984年　JIS の字形の制定 | JIS X 9051（1984年）が表示装置用の字形を定めた。[設計に携わった小山壽久氏の記録](https://note.com/toshi_koyama/n/n3ca4c1d0a156) | JIS X 9052（1983年）がプリンター用の字形を定めた。写研で両サイズの設計に携わった小山壽久氏によると、24ドットの手本は「石井中明朝‒新かなL」だった。[小山氏による24ドットの設計の記録](https://note.com/toshi_koyama/n/nc994a425ae2d) |
| 1991年9月　X11R5 での配布 | 表示装置用の字形をビットマップフォント形式（BDF）にした `jiskan16.bdf` を収録。[16ドットの原本](upstream/16px/jiskan16.bdf.gz) | プリンター用の字形を BDF にした `jiskan24.bdf` を収録。[24ドットの原本](upstream/24px/jiskan24.bdf.gz) |
| 1996～1998年　16ドット版の改編と補助漢字 | 安岡孝一氏は jiskan16 を JIS X 0208 の1990年版に合わせて改編した。安岡氏と今村氏を含む6人は、JIS X 0212 の補助漢字用にも16ドットの字形を作った。[1996年の改編を記した BDF](upstream/16px/j90-16.bdf.gz)・[1998年版の補助漢字フォント](upstream/16px/jksp16.bdf.gz) | — |
| 2000～2002年　JIS X 0213 への対応 | 今村氏と花高氏は、安岡氏の `jiskan16-1990` と補助漢字用の `jisksp16-1990` に新しく描いた字形を加え、`jiskan16-2000` を作った。GNU のフォント集 intlfonts に残る第1面と第2面は、どちらも2000年5月6日付のバージョン1.01である。[元のフォント名を記した BDF](upstream/16px/jiskan16-2000-1.bdf.gz)・[intlfonts の配布物](https://ftp.gnu.org/gnu/intlfonts/intlfonts-1.4.2.tar.gz) | gitatsu 氏は X11 の jiskan24 をもとに規格に加わった文字を収録し、第1面を2002年9月17日、第2面を11月1日に公開した。[gitatsu 氏の更新履歴](https://web.archive.org/web/20030805093800id_/http://gitatsu.hp.infoseek.co.jp/bdf/index.shtml)・[第1面](https://distfiles.gentoo.org/distfiles/0d/jiskan24-2000-1.bdf.gz)・[第2面](https://distfiles.gentoo.org/distfiles/bd/jiskan24-2000-2.bdf.gz) |
| 2003～2004年　JIS X 0213 の改正 | 今村氏と花高氏は第1面を改訂し、2004年4月25日の配布案内で、第1面には `jiskan16-2004-1`、第2面には従来の `jiskan16-2000-2` を使うよう指定した。[2004年の配布案内](https://sources.debian.org/data/main/x/xfonts-jisx0213/0%2B20040511-4/jisx0213.html) | gitatsu 氏は正式な改正に先立ち、改正案に合わせて第1面を改訂した。2003年2月11日に改訂版 `jiskan24-2003-1` と字形の変更表を公開した。[改訂版の配布案内](https://web.archive.org/web/20030805093800id_/http://gitatsu.hp.infoseek.co.jp/bdf/index.shtml)・[改訂版の BDF](https://www.chise.org/dist/fonts/BDF/JISX0213/jiskan24-2003-1.bdf.gz)・[「辻」「𠮟」などの字形の比較](research/sources.md#jis-x-0213-の2004年改正と-jiskan24) |

## Wasm に収録した字形の出典

配布する Wasm の第1面には、16ドット版では今村氏と花高氏が2004年に改訂した字形を、24ドット版では gitatsu 氏が2003年に改訂した字形を収録した。第2面は両サイズとも JIS X 0213:2000 に対応する。16ドットの第2面に採用したのは、2004年4月25日付のバージョン1.06である。2000年のバージョン1.01と収録位置は同じだが、23字の字形が異なる。[今村氏・花高氏の更新履歴](https://sources.debian.org/data/main/x/xfonts-jisx0213/0%2B20040511-4/jisx0213.html)

| Wasm | jiskan の第1面 | jiskan の第2面 | Sony の半角フォント |
|---|---|---|---|
| [16ドット版](wasm/jiskan16.wasm) | [jiskan16-2004-1](upstream/16px/jiskan16-2004-1.bdf.gz) | [jiskan16-2000-2](upstream/16px/jiskan16-2000-2.bdf.gz) | [8×16ドット](upstream/16px/8x16.bdf) |
| [24ドット版](wasm/jiskan24.wasm) | [jiskan24-2003-1](upstream/24px/jiskan24-2003-1.bdf.gz) | [jiskan24-2000-2](upstream/24px/jiskan24-2000-2.bdf.gz) | [12×24ドット](upstream/24px/12x24.bdf) |

16ドット版と24ドット版で表示できる文字は同じである。どちらも第3・第4水準の漢字を含む JIS X 0213 の11,233字と、半角の英数字や記号など221字形を収録している。[Wasm と原本の照合](wasm/README.md#テスト)

## 現存するビットマップフォント

X11R5 に収録された jiskan16 と jiskan24 は、X.Org の配布物に同じ内容で残っている。GNU のフォント集 intlfonts には、異なる漢字規格に対応した16ドット版や補助漢字フォント、jiskan16 と jiskan24 をもとに作った18・32・48ドット版がある。下表のフォント名から、それぞれの配布物に収録された BDF を参照できる。[X.Org の配布物](https://www.x.org/releases/individual/font/font-jis-misc-1.0.4.tar.xz)・[intlfonts 1.1 の日本語フォント](https://ftp.gnu.org/old-gnu/intlfonts/intlfonts-1.1-split/Japanese.tar.gz)・[intlfonts 1.4.2 の配布物](https://ftp.gnu.org/gnu/intlfonts/intlfonts-1.4.2.tar.gz)

| フォント | 由来と特徴 |
|---|---|
| [jiskan16](upstream/16px/jiskan16.bdf.gz)・[jiskan24](upstream/24px/jiskan24.bdf.gz) | X11R5 に収録された16ドット版と24ドット版。同じ6,877字を収録しており、字形はそれぞれの大きさに合わせて設計された。 |
| [jiskan16-1978](upstream/16px/jiskan16-1978.bdf.gz) | 安岡孝一氏が、1978年の漢字コード規格（JIS C 6226）に合わせて jiskan16 を改編した。バージョン0.97（1996年8月23日付）の6,802字形のうち、929字形は jiskan16 のどの字形ともドットの配置が異なる。 |
| [j90-16](upstream/16px/j90-16.bdf.gz) | 安岡氏が JIS X 0208 の1990年版に合わせて作った `jiskan16-1990.bdf.Z` をもとにしている。X11R5 版になかった「凜」と「熙」を収録している。GNU のフォント集 intlfonts に収録された j90-16 では、K. Handa 氏がかなの字形を手直しした。 |
| [jksp16](upstream/16px/jksp16.bdf.gz) | jiskan16 にない「丂」などの文字を16ドットで表示するために、安岡氏ら6人が制作した。補助漢字の規格 JIS X 0212 に対応し、6,067字形を収録している。安岡氏の配布名は `jisksp16-1990.bdf.Z`。 |
| [kanji18](upstream/18px/kanji18.bdf.gz) | intlfonts 1.1 に収録された18ドット版。全6,877字のドットの配置は jiskan16 と同じで、左右に1ドットずつ余白を取る。 |
| [j83-18](upstream/18px/j83-18.bdf.gz) | intlfonts 1.4.2 に収録された18ドット版。6,556字は jiskan16 の上下左右に1ドットずつ余白を加えれば再現できる。残る321字は「あ」などのかなや記号を含み、ドットの配置も異なる。 |
| [jiskan32](upstream/32px/jiskan32.bdf.gz)・[jiskan48](upstream/48px/jiskan48.bdf.gz) | intlfonts 1.4.2 に収録された拡大版。jiskan32 は jiskan16 を、jiskan48 は jiskan24 を `bdfresize-1.4` で縦横2倍に拡大した。どちらも全6,877字が元の字形の2倍表示で再現できる。 |

龍谷大学の目録には、1978年・1983年・1990年の各規格に対応する16ドット版が掲載されている。[龍谷大学の目録](https://ftp.st.ryukoku.ac.jp/pub/published/oreilly/nutshell/cjkv/fonts/)・[このリポジトリに収録した BDF の入手先](upstream/README.md)
