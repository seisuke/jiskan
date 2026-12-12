# jiskan 各版の字形の比較

[16ドット版と24ドット版の来歴](../HISTORY.md#16ドット版と24ドット版の来歴)

## JIS X 0213 の2004年改正と jiskan24

JIS X 0213 の2004年改正では、第1面に「𠮟」など10字が加わり、すでに収録されていた168字について規格に掲載する字形の見本が変わった。第2面に変更はなかった。[2004年の追加文字と例示字形の変更一覧（付属資料 A・B）](https://itscj.ipsj.or.jp/ir/233.pdf)

gitatsu 氏の2003年版には、2004年の改正で加わった10字がすべてそろっている。規格の見本が変わった168字のうち、155字はドットの配置が変わり、13字は従来の字形を保っている。[gitatsu 氏の変更表](https://web.archive.org/web/20030805093800id_/http://gitatsu.hp.infoseek.co.jp/bdf/jiskan24-2003-mod.txt)・[改訂前の第1面](../upstream/24px/jiskan24-2000-1.bdf.gz)・[改訂後の第1面](../upstream/24px/jiskan24-2003-1.bdf.gz)

![jiskan24 の第1面。上段は2000年規格対応版、下段は2003年の改訂版。](glyph-changes.png)

上段と下段を比べると、「辻」のしんにょうは点が一つから二つに変わり、「蟹」は同じ字形のままである。右端では、文字の位置を示す番号「1-47-52」が「𠮟」の字形に置き換わった。

配布している `jiskan24.wasm` は、追加した10字と字形を改めた155字をすべて収録している。どの字も24行すべてのドットが2003年版の第1面と一致する。[Wasm と BDF の照合コード](../wasm/verify.mjs)

24ドット版の BDF は、JIS X 0213 で文字を割り当てていない位置にもデータを持つ。Wasm にはこれらの位置（第1面の39件、第2面の9件）を収録していない。[文字の割り当てと Unicode の対応表](../upstream/jisx0213-2004-std.txt)

## 24ドット版の全角空白

X11 版の jiskan24 では、1区1点の全角空白はすべての画素が0である。gitatsu 氏の2002年の拡張版では、この位置に点が格子状に並び、2003年の改訂版にも同じ字形が残る。2002年の変更表は全角空白を「変更したもの」に挙げている。[X11 版の BDF](../upstream/24px/jiskan24.bdf.gz)・[2002年版の BDF](../upstream/24px/jiskan24-2000-1.bdf.gz)・[gitatsu 氏の変更表](https://web.archive.org/web/20030805093800id_/http://gitatsu.hp.infoseek.co.jp/bdf/jiskan24-mod.txt)

## jiskan をもとにした他のフォント

### jiskan16 から作られた18ドット版

GNU のフォント集 intlfonts には、jiskan16 をもとにした18ドット版が2種類ある。intlfonts 1.1 は `kanji18` を収録し、その作者として K. Odajima 氏を挙げている。X.Org の16ドット版と比べると、全6,877字で16×16の画素が一致した。18ドット幅で並べたときは、左端を1ドット空けて16ドットの字形を描き、次の字まで1ドット空ける。[GNU 1.1 の BDF と README](https://ftp.gnu.org/old-gnu/intlfonts/intlfonts-1.1-split/Japanese.tar.gz)

後の GNU intlfonts 1.4.2 には `j83-18.bdf` がある。こちらの README には jiskan16 から「半自動で生成した」とある。全字を照合すると、6,556字は上下左右に1ドットずつ余白を付けるだけで再現できた。「花」を含む漢字はすべてここに入る。残る321字はかな、ギリシャ文字、記号などで、余白を除いても画素に違いがある。たとえば「あ」の字形を構成する画素は、16ドット版では67個、18ドット版では52個である。[GNU 1.4.2 の BDF と README](https://ftp.gnu.org/gnu/intlfonts/intlfonts-1.4.2.tar.gz)・[全字の照合手順](audit.py)

### 自家製フォント工房の TrueType 版

自家製フォント工房は jiskan のビットマップを TrueType 形式に変換し、2015年に配布した。24ドットの「JFドットjiskan24」では、全角の字形の制作者として電子情報技術産業協会と矢木達也氏を挙げている。配布ページと同梱説明書は Wikipedia の「Jiskan」を参照先としており、元の BDF の入手先やファイル名は記していない。[工房の配布案内](https://web.archive.org/web/20200101000000id_/http://jikasei.me/font/jf-dotfont/)・[説明書とフォントを収録した2015年の配布物](https://ftp.jaist.ac.jp/pub/sourceforge.jp/users/8/8541/jfdotfont-20150527.7z)

半角の出典は版によって異なる。「JFドットjiskan24」のフォント本体には、Sony の12×24ドットを使ったとある。配布ページと同梱説明書の書体一覧では、同じフォントの半角を8×16ドットと記載している。「JFドットjiskan24h」の半角には平木敬太郎氏の「日比谷24」を使っている。[工房の配布案内](https://web.archive.org/web/20200101000000id_/http://jikasei.me/font/jf-dotfont/)・[工房の配布物](https://ftp.jaist.ac.jp/pub/sourceforge.jp/users/8/8541/jfdotfont-20150527.7z)
