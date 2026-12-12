# jiskan の WebAssembly モジュール

jiskan の16ドット版と24ドット版を WebAssembly（Wasm）で配布しています。どちらも同じ API で、文字を指定すると字形の幅と各行の画素を取得できます。フォントデータは各ファイルに収録しており、WASI や外部ライブラリーは不要です。

| ファイル | 全角 | 半角 | 読み込み時に確保するメモリー |
|---|---|---|---:|
| [jiskan16.wasm](jiskan16.wasm) | 16×16ドット | 8×16ドット | 384 KiB |
| [jiskan24.wasm](jiskan24.wasm) | 24×24ドット | 12×24ドット | 640 KiB |

両サイズとも、JIS X 0213 の第1面の8,797字形と第2面の2,436字形を収録しています。半角の英数字や記号には Sony の221字形を収録しています。[収録したフォントと権利表示](../upstream/README.md)・[読み出しコードのライセンス](../LICENSE)

## 使用例

Node.js で16ドット版の「辻」を読み取り、半角の `#` と空白で表示します。リポジトリのルートで実行します。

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

## API

一字を読み出すには、`glyph` で字形番号（`id`）を取得します。「あ」の符号位置は U+3042 なので、`glyph(0x3042)` と指定します。その字形の高さと幅を調べ、`glyph_row` で画素を1行ずつ読みます。

| 関数 | 戻り値 |
|---|---|
| `glyph(codepoint)` | Unicode の符号位置に対応する字形番号。該当する字形がなければ0 |
| `font_height()` | 字形の高さ（16または24ドット） |
| `glyph_width(id)` | 指定した字形の幅（ドット） |
| `glyph_row(id, y)` | 指定した字形の上から `y` 行目の画素（先頭行は0） |

`glyph_row` の戻り値は1画素1ビットで、1が線、0が背景を表します。最下位ビットが右端です。たとえば幅16ドットならビット15が左端、ビット0が右端です。

引数と戻り値はすべて Wasm の `i32` です。字形番号は取得元のモジュールで使います。`glyph_width` と `glyph_row` は無効な字形番号に対して0を返します。`glyph_row` は行番号が範囲外の場合も0を返します。

### 半角と全角

同じ Unicode の符号位置に Sony の半角字形と jiskan の全角字形が対応するとき、`glyph` は半角字形を返します。全角用の符号位置がある94字は、その値で全角字形を取得できます。

| 文字 | 呼び出し | 取得する字形 |
|---|---|---|
| 半角の「A」（U+0041） | `glyph(0x0041)` | Sony の半角字形 |
| 全角の「Ａ」（U+FF21） | `glyph(0xFF21)` | jiskan の全角字形 |

### 二つの符号位置で表す文字

JIS X 0213 の25字は、Unicode では二つの符号位置で一字を表します。`glyph_pair(first, second)` はその組に対応する字形番号を返します。たとえば「か」に半濁点を付けた「か゚」は、「か」（U+304B）と半濁点（U+309A）の組なので、`glyph_pair(0x304B, 0x309A)` と指定します。該当する組がなければ0を返します。

### JIS X 0213 での指定

元のフォントと同じ面・区・点で字形を指定するには、`glyph_jis(plane, row, cell)` を使います。面は1～2、区と点は1～94です。指定した位置に字形があれば字形番号を、なければ0を返します。

半角と全角が同じ Unicode の符号位置に対応する場合も、全角字形は JIS の位置で指定できます。たとえば全角の「Ａ」は第1面の3区33点にあり、`glyph_jis(1, 3, 33)` と `glyph(0xFF21)` は同じ字形番号を返します。

全角空白（U+3000）は `glyph(0x3000)` で取得でき、16ドット版でも24ドット版でも全行の画素が0になります。24ドット版の原本に描かれた格子模様は `glyph_jis(1, 1, 1)` で取得できます。[24ドット版の全角空白](../research/sources.md#24ドット版の全角空白)

## 字形の格納形式

16ドット版と24ドット版の元にした jiskan のビットマップフォント（BDF）では、JIS X 0213 の文字表の位置で字形を指定します。Wasm には、Unicode からも同じ字形を取り出せるように、JIS X 0213 と Unicode の対応表から作った索引を収録しています。[文字対応表](../upstream/jisx0213-2004-std.txt)・[索引の生成コード](pack.zig)

元の BDF の画素は8×4ドットのタイルに分けて収録しています。同じ模様のタイルを共有することで容量を抑えています。[格納方法と容量の比較](../research/wasm.md#字形の格納方法による違い)

## ビルド

Zig 0.17.1 でビルドを確認しています。

```sh
zig build
```

## テスト

Zig のテストでは、字形の検索・読み出し関数を開発機上で実行します。16ドット版、24ドット版ともに、全11,454字形の幅と各行の画素を元の BDF と照合します。Unicode と JIS からの検索結果は文字対応表と照合します。

```sh
zig build test
```

配布ファイルの検査では、`jiskan16.wasm` と `jiskan24.wasm` を直接読み込み、公開している6関数を通して同じ照合を行います。

```sh
node wasm/verify.mjs
```
