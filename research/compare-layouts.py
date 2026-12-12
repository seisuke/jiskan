"""Measure lossless bitmap layouts for the release fonts and the 24-dot transfer experiment."""
import argparse
import gzip
import struct
import sys
import zlib
from pathlib import Path

sys.dont_write_bytecode = True
from audit import glyphs

ROOT = Path(__file__).resolve().parents[1]
TRANSFER_LAYOUTS = ("rows", "vertical-strips", "xor-rows", "xor-strips", "8x8-tiles")


def source_bitmaps(height):
    directory = ROOT / "upstream" / f"{height}px"
    half = glyphs((directory / f"{height // 2}x{height}.bdf").read_bytes())
    bitmaps = [half[key] for key in sorted(half)]
    mapping = (ROOT / "upstream/jisx0213-2004-std.txt").read_text().splitlines()
    for plane, year in [(1, 2004 if height == 16 else 2003), (2, 2000)]:
        path = directory / f"jiskan{height}-{year}-{plane}.bdf.gz"
        records = glyphs(gzip.decompress(path.read_bytes()))
        for line in mapping:
            if line.startswith(f"{plane + 2}-") and line.split("\t")[1]:
                bitmaps.append(records[int(line[2:6], 16)])
    return bitmaps


def tile_size(bitmaps, height, tile_width, tile_height, reference=None):
    assert height % tile_height == 0
    assert (tile_width * tile_height) % 8 == 0
    tile_bytes = tile_width * tile_height // 8
    mask = (1 << tile_width) - 1
    dictionary = {}
    indices = []
    for bitmap in bitmaps:
        stride = len(bitmap) // height
        columns = (stride * 8 + tile_width - 1) // tile_width
        pad = columns * tile_width - stride * 8  # Align BDF rows to whole tiles.
        rows = [int.from_bytes(bitmap[i:i + stride], "big") << pad
                for i in range(0, len(bitmap), stride)]
        for top in range(0, height, tile_height):
            for col in range(columns):
                shift = (columns - col - 1) * tile_width
                tile = 0
                for row in rows[top:top + tile_height]:
                    tile = (tile << tile_width) | ((row >> shift) & mask)
                indices.append(dictionary.setdefault(tile, len(dictionary)))

    refs = b"".join(i.to_bytes(2, "little") for i in indices)
    tiles = b"".join(tile.to_bytes(tile_bytes, "big") for tile in dictionary)
    if reference is not None:
        assert refs + tiles in reference

    offset = 0
    for bitmap in bitmaps:
        stride = len(bitmap) // height
        columns = (stride * 8 + tile_width - 1) // tile_width
        pad = columns * tile_width - stride * 8
        restored = bytearray()
        for _ in range(0, height, tile_height):
            rows = [0] * tile_height
            for _ in range(columns):
                index = int.from_bytes(refs[offset:offset + 2], "little")
                offset += 2
                start = index * tile_bytes
                tile = int.from_bytes(tiles[start:start + tile_bytes], "big")
                for y in reversed(range(tile_height)):
                    rows[y] = (rows[y] << tile_width) | (tile & mask)
                    tile >>= tile_width
            for row in rows:
                restored.extend((row >> pad).to_bytes(stride, "big"))
        assert restored == bitmap
    assert offset == len(refs)
    return len(refs) + len(tiles)


def block_size(bitmaps, height, vertical):
    per_block = 64
    offsets = bytearray()
    payload = bytearray()
    for i in range(0, len(bitmaps), per_block):
        block = bytearray()
        for bitmap in bitmaps[i:i + per_block]:
            stride = len(bitmap) // height
            if vertical:
                for x in range(stride):
                    block.extend(bitmap[x::stride])
            else:
                block.extend(bitmap)
        offsets.extend(len(payload).to_bytes(3, "little"))
        compressor = zlib.compressobj(level=9, wbits=-15)
        payload.extend(compressor.compress(block) + compressor.flush())

    starts = [int.from_bytes(offsets[i:i + 3], "little") for i in range(0, len(offsets), 3)]
    for i, (start, end) in enumerate(zip(starts, starts[1:] + [len(payload)])):
        block = zlib.decompress(payload[start:end], wbits=-15)
        pos = 0
        for bitmap in bitmaps[i * per_block:(i + 1) * per_block]:
            stored = block[pos:pos + len(bitmap)]
            if vertical:
                stored = b"".join(stored[y::height] for y in range(height))
            assert stored == bitmap
            pos += len(bitmap)
        assert pos == len(block)
    return len(offsets) + len(payload)


def measure_release_layouts():
    print("zlib", zlib.ZLIB_RUNTIME_VERSION)
    for height in (16, 24):
        bitmaps = source_bitmaps(height)
        wasm = (ROOT / "wasm" / f"jiskan{height}.wasm").read_bytes()
        print(f"{height}px ({len(bitmaps)} glyphs), bytes")
        print("  row-major pixels:", sum(len(bitmap) for bitmap in bitmaps))
        for width, rows in [(4, 4), (4, 8), (8, 2), (8, 4), (8, 8), (16, 2), (16, 4)]:
            reference = wasm if (width, rows) == (8, 4) else None
            total = tile_size(bitmaps, height, width, rows, reference)
            print(f"  {width}x{rows} tiles: {total}")
        print("  DEFLATE, 64 glyphs, rows:", block_size(bitmaps, height, False))
        print("  DEFLATE, 64 glyphs, strips:", block_size(bitmaps, height, True))


def transfer_entries():
    directory = ROOT / "upstream" / "24px"
    records = glyphs((directory / "12x24.bdf").read_bytes())
    plane = glyphs(gzip.decompress((directory / "jiskan24-2003-1.bdf.gz").read_bytes()))
    for line in (ROOT / "upstream" / "jisx0213-2004-std.txt").read_text().splitlines():
        if not line.startswith("3-"):
            continue
        jis, value, *_ = line.split("\t")
        if not value or "+" in value[2:]:
            continue
        cp = int(value[2:], 16)
        if cp > 255:
            assert cp not in records
            records[cp] = plane[int(jis[2:], 16)]
    assert len(records) == 8804
    return sorted(records.items())


def transfer_index(entries):
    pages = {}
    for rank, (cp, _) in enumerate(entries):
        page, slot = divmod(cp, 256)
        if page not in pages:
            pages[page] = bytearray(struct.pack("<HH", page, rank) + bytes(32))
        pages[page][4 + slot // 8] |= 1 << (slot % 8)
    return b"".join(pages.values())


def pack_transfer(entries, index, layout):
    half_count = sum(cp < 256 for cp, _ in entries)
    header = struct.pack("<4sBBHH", b"JD01", layout, 0, len(index) // 36, half_count)
    body = bytearray()
    tiles = {}
    for _, bitmap in entries:
        stride = len(bitmap) // 24
        if layout == 4:
            for x in range(stride):
                for y in range(0, 24, 8):
                    tile = bitmap[y * stride + x:(y + 8) * stride:stride]
                    body.extend(struct.pack("<H", tiles.setdefault(tile, len(tiles))))
        else:
            if layout in (2, 3):
                bitmap = bitmap[:stride] + bytes(a ^ b for a, b in zip(bitmap[stride:], bitmap))
            if layout in (1, 3):
                bitmap = b"".join(bitmap[x::stride] for x in range(stride))
            body.extend(bitmap)
    if layout == 4:
        body = struct.pack("<I", 4 + len(body)) + body + b"".join(tiles)
    return header + index + body


def verify_transfer(packed, entries):
    magic, layout, _, page_count, half_count = struct.unpack_from("<4sBBHH", packed)
    assert magic == b"JD01" and half_count == sum(cp < 256 for cp, _ in entries)
    index_end = 10 + 36 * page_count
    keys = []
    for page, rank, mask in struct.iter_unpack("<HH32s", packed[10:index_end]):
        assert rank == len(keys)
        keys.extend(page * 256 + i for i in range(256) if mask[i // 8] & (1 << (i % 8)))
    assert keys == [cp for cp, _ in entries]

    data = memoryview(packed)[index_end:]
    pos = 0
    if layout == 4:
        tile_start, = struct.unpack_from("<I", data)
        tiles = data[tile_start:]
        data = data[4:tile_start]
    for cp, expected in entries:
        stride = 2 if cp < 256 else 3
        if layout == 4:
            bitmap = bytearray(24 * stride)
            for x in range(stride):
                for y in range(0, 24, 8):
                    ref, = struct.unpack_from("<H", data, pos)
                    bitmap[y * stride + x:(y + 8) * stride:stride] = tiles[ref * 8:(ref + 1) * 8]
                    pos += 2
        else:
            bitmap = bytearray(data[pos:pos + 24 * stride])
            pos += len(bitmap)
            if layout in (1, 3):
                bitmap = bytearray(b"".join(bitmap[y::24] for y in range(24)))
            if layout in (2, 3):
                for i in range(stride, len(bitmap)):
                    bitmap[i] ^= bitmap[i - stride]
        assert bitmap == expected
    assert pos == len(data)


def measure_transfer(write_strips):
    try:
        import brotli
    except ModuleNotFoundError as exc:
        if exc.name != "brotli":
            raise
        brotli = None

    print("item raw gzip-9" + (" brotli-11" if brotli else "") + " (bytes)")
    if brotli is None:
        print("Brotli column omitted (optional Python package: Brotli).")

    def sizes(name, data):
        values = [len(data), len(gzip.compress(data, compresslevel=9, mtime=0))]
        if brotli:
            values.append(len(brotli.compress(data, quality=11, lgwin=22)))
        print(name, *values)

    for height in (16, 24):
        path = ROOT / "wasm" / f"jiskan{height}.wasm"
        sizes(path.name, path.read_bytes())
    entries = transfer_entries()
    index = transfer_index(entries)
    for layout, name in enumerate(TRANSFER_LAYOUTS):
        packed = pack_transfer(entries, index, layout)
        verify_transfer(packed, entries)
        sizes(name, packed)
        if layout == 1 and write_strips is not None:
            write_strips.write_bytes(packed)
    print(f"Verified {len(entries)} glyphs in {len(index) // 36} pages.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write-strips", type=Path, help="save the 24-dot vertical-strip data")
    args = parser.parse_args()
    measure_release_layouts()
    measure_transfer(args.write_strips)
