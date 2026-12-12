# jiskan

画面の解像度や使えるメモリーが限られた機器でも jiskan を利用できるよう、16ドット版と24ドット版を WebAssembly（Wasm）で配布します。各 Wasm には、元のビットマップフォント（BDF）から取り込んだ字形と、Unicode から字形を引く索引を収録しています。使いたいサイズの Wasm を一つ読み込めば、字形の幅と各行の画素を取り出せます。

jiskan は、JIS で定めた16ドットと24ドットの字形を X Window System で使えるようにした日本語のビットマップフォントです。16ドットの字形は表示装置用に、24ドットの字形はプリンター用に設計されました。[字形の開発に携わった小山壽久氏の記録](https://note.com/toshi_koyama/n/n3ca4c1d0a156)・[X11R5 のリリースノート](https://www.x.org/X11R5/)

## 配布ファイル

16ドット版と24ドット版で表示できる文字は同じです。どちらも第3・第4水準の漢字を含む JIS X 0213 の全文字と、Sony の半角221字形を収録しています。

| ファイル | 全角1字の大きさ | ファイルサイズ | フォント用メモリー |
|---|---|---:|---:|
| [jiskan16.wasm](wasm/jiskan16.wasm) | 16×16ドット | 352,594 B | 384 KiB |
| [jiskan24.wasm](wasm/jiskan24.wasm) | 24×24ドット | 645,496 B | 640 KiB |

フォント用メモリーは、フォントを読み込むときに Wasm が確保する容量です。

配布ファイルは、リポジトリのルートで `zig build` を実行すると生成できます。Zig 0.17.1 でビルドを確認しています。[ビルド手順](wasm/README.md#ビルド)

## 使用例

[ブラウザーで試し書き](https://seisuke.github.io/jiskan/)すると、入力した文章を16ドット版と24ドット版で見比べられます。

リポジトリのルートで次のコマンドを実行すると、Node.js が16ドット版の「辻」を読み込み、半角の `#` と空白でターミナルに表示します。

```sh
node --input-type=module <<'JS'
import { readFile } from "node:fs/promises";

const bytes = await readFile("./wasm/jiskan16.wasm");
const { instance } = await WebAssembly.instantiate(bytes);
const { glyph, glyph_width, glyph_row, font_height } = instance.exports;

const id = glyph("辻".codePointAt(0));
const width = glyph_width(id);
for (let y = 0; y < font_height(); y++) {
  const bits = glyph_row(id, y).toString(2).padStart(width, "0");
  console.log(bits.replaceAll("0", " ").replaceAll("1", "#"));
}
JS
```

```text
          #
 ##       #
  ##      #
   #      #
 ##       #
  ##      #
   # ###########
          #
####      #
   #      #
   #      #
   #      #
   #      #
  ##      #
 ## #
##   ###########
```

[Wasm API](wasm/README.md#api)・[半角と全角の指定](wasm/README.md#半角と全角)・[Unicode の索引と字形の格納形式](wasm/README.md#字形の格納形式)

## Wasm に収録したフォント

16ドット版と24ドット版には、JIS X 0213 の二つの文字表（第1面・第2面）に対応する jiskan と、Sony の半角フォントを収録しています。半角フォントには、英数字、空白、`%` や `¥`、`°` などの記号を収録しています。

| Wasm | jiskan（第1面） | jiskan（第2面） | 半角 |
|---|---|---|---|
| 16ドット版 | [jiskan16-2004-1](upstream/16px/jiskan16-2004-1.bdf.gz) | [jiskan16-2000-2](upstream/16px/jiskan16-2000-2.bdf.gz) | [Sony 8×16](upstream/16px/8x16.bdf) |
| 24ドット版 | [jiskan24-2003-1](upstream/24px/jiskan24-2003-1.bdf.gz) | [jiskan24-2000-2](upstream/24px/jiskan24-2000-2.bdf.gz) | [Sony 12×24](upstream/24px/12x24.bdf) |

## 調査資料

- [jiskan の来歴と現存する資料](HISTORY.md)
- [収録したフォントファイルの入手先と権利表示](upstream/README.md)
- [各版の字形の比較](research/sources.md)
- [配布版 Wasm の字形の格納方法と圧縮方式の比較](research/wasm.md)

## ライセンス

Wasm の読み出しコードと、ビルド・検証用のプログラムは MIT ライセンスで配布します。フォントと文字対応表には、それぞれの配布元の利用条件が適用されます。[MIT ライセンス](LICENSE)・[フォントと文字対応表の権利表示](upstream/README.md#派生ファイルに引き継ぐ表示)
