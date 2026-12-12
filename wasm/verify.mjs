// Compare the six Wasm calls with the source BDFs and the published mapping.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { gunzipSync } from "node:zlib";

function file(path) {
  return readFileSync(new URL(path, import.meta.url));
}

function readBdf(path) {
  const data = path.endsWith(".gz") ? gunzipSync(file(path)) : file(path);
  const records = new Map();
  for (const match of data.toString("ascii").matchAll(/^ENCODING (\d+)\n[\s\S]*?^BITMAP\n([0-9A-Fa-f\n]+)ENDCHAR$/gm)) {
    records.set(Number(match[1]), match[2].trim().split("\n").map(row => parseInt(row, 16)));
  }
  return records;
}

const mapping = file("../upstream/jisx0213-2004-std.txt").toString().split("\n");
for (const size of [16, 24]) {
  const { instance, module } = await WebAssembly.instantiate(file(`jiskan${size}.wasm`));
  const f = instance.exports;
  assert.deepEqual(WebAssembly.Module.imports(module), []);
  assert.deepEqual(Object.keys(f).sort(), [
    "font_height", "glyph", "glyph_jis", "glyph_pair", "glyph_row", "glyph_width", "memory",
  ]);
  assert.equal(f.font_height(), size);
  const dir = `../upstream/${size}px/`;
  const half = readBdf(dir + `${size / 2}x${size}.bdf`);
  const planes = [readBdf(dir + `jiskan${size}-${size === 16 ? 2004 : 2003}-1.bdf.gz`),
    readBdf(dir + `jiskan${size}-2000-2.bdf.gz`)];
  const seen = new Set(), assigned = new Set(), scalars = new Set();

  function check(id, width, rows) {
    assert(id && !seen.has(id));
    seen.add(id);
    assert.equal(f.glyph_width(id), width);
    assert.equal(rows.length, size);
    const padding = (8 - width % 8) % 8;
    rows.forEach((row, y) => assert.equal(f.glyph_row(id, y), row >>> padding));
  }

  for (const [cp, rows] of half) {
    check(f.glyph(cp), size / 2, rows);
    scalars.add(cp);
  }
  let pairs = 0;
  for (const line of mapping) {
    const [jis, utf, ...fields] = line.split("\t");
    if (!/^[34]-/.test(jis) || !utf) continue;
    const plane = Number(jis[0]) - 2;
    const code = parseInt(jis.slice(2), 16);
    const row = (code >> 8) - 32, cell = (code & 255) - 32;
    const id = f.glyph_jis(plane, row, cell);
    check(id, size, planes[plane - 1].get(code));
    assigned.add(`${plane},${row},${cell}`);
    const cps = utf.slice(2).split("+").map(v => parseInt(v, 16));
    if (cps.length === 2) {
      assert.equal(f.glyph_pair(...cps), id);
      pairs++;
    } else if (!half.has(cps[0])) {
      const unicodeId = f.glyph(cps[0]);
      if (cps[0] === 0x3000) {
        assert.equal(f.glyph_width(unicodeId), size);
        for (let y = 0; y < size; y++) assert.equal(f.glyph_row(unicodeId, y), 0);
      } else {
        assert.equal(unicodeId, id);
      }
      scalars.add(cps[0]);
    }
    for (const field of fields.filter(field => field.startsWith("Fullwidth:"))) {
      const cp = parseInt(field.split("U+")[1], 16);
      assert.equal(f.glyph(cp), id);
      scalars.add(cp);
    }
  }
  assert.equal(seen.size, 11454);
  assert.equal(pairs, 25);
  for (let cp = 0; cp <= 0x10ffff; cp++) assert.equal(f.glyph(cp) !== 0, scalars.has(cp));
  for (const p of [1, 2]) for (let r = 1; r <= 94; r++) for (let c = 1; c <= 94; c++) {
    assert.equal(Boolean(f.glyph_jis(p, r, c)), assigned.has(`${p},${r},${c}`));
  }
  for (const v of [0, -1, 99999]) {
    assert.equal(f.glyph_jis(v, 1, 1), 0);
    assert.equal(f.glyph_jis(1, v, 1), 0);
    assert.equal(f.glyph_jis(1, 1, v), 0);
    assert.equal(f.glyph_width(v), 0);
    assert.equal(f.glyph_row(v, 0), 0);
  }
  assert.equal(f.glyph_row(1, size), 0);
  assert.equal(f.glyph(-1), 0);
  assert.equal(f.glyph_pair(0x304b, 0x304b), 0);
  assert.throws(() => f.memory.grow(1), RangeError);
  console.log(`${size}px: ${seen.size} glyphs, ${pairs} pairs, ${f.memory.buffer.byteLength / 1024} KiB linear memory`);
}
