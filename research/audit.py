"""Compare the archived BDFs and check the 24-dot revision against its change log."""
import argparse
import collections
import gzip
import hashlib
import re
from pathlib import Path


def glyphs(raw):
    text = raw.decode("ascii")
    records = {}
    for block in re.findall(r"^STARTCHAR .+?^ENDCHAR$", text, re.M | re.S):
        key = int(re.search(r"^ENCODING (\d+)$", block, re.M)[1])
        assert key not in records
        records[key] = bytes.fromhex(block.split("BITMAP\n")[1].split("ENDCHAR")[0])
    assert len(records) == int(re.search(r"^CHARS (\d+)$", text, re.M)[1])
    return records


def verify_enlargements(directory):
    double_bits = [int("".join(bit * 2 for bit in format(b, "08b")), 2).to_bytes(2, "big")
                   for b in range(256)]
    for width in (16, 24):
        def load(size):
            path = directory / f"{size}px" / ("jiskan%d.bdf.gz" % size)
            return glyphs(gzip.decompress(path.read_bytes()))
        small = load(width)
        large = load(2 * width)
        assert small.keys() == large.keys()
        stride = width // 8
        for cp, bitmap in small.items():
            doubled = bytearray()
            for y in range(0, len(bitmap), stride):
                doubled.extend(b"".join(double_bits[b] for b in bitmap[y:y + stride]) * 2)
            assert doubled == large[cp], (width, cp)
        print("%d to %d dots: %d exact matches" % (width, width * 2, len(small)))


def verify_eighteen(directory):
    def read(size, name):
        return glyphs(gzip.decompress((directory / f"{size}px" / (name + ".bdf.gz")).read_bytes()))
    original = read(16, "jiskan16")
    old = read(18, "kanji18")
    new = read(18, "j83-18")
    assert old == original and new.keys() == original.keys()
    differences = collections.Counter()
    for pos, bitmap in original.items():
        # BDF rows are aligned to the high bit. Pad 16 pixels to 18, then to 3 bytes.
        centered = bytearray(3)
        for start in range(0, len(bitmap), 2):
            row = int.from_bytes(bitmap[start:start + 2], "big")
            centered.extend((row << 7).to_bytes(3, "big"))
        centered.extend(bytes(3))
        if centered != new[pos]:
            differences[(pos >> 8) - 32] += 1
    assert differences == {2: 1, 3: 5, 4: 83, 5: 86, 6: 48, 7: 66, 8: 32}
    print("GNU 1.1 kanji18: %d unchanged 16x16 bitmaps" % len(old))
    print("GNU 1.4.2 j83-18: %d centered; other glyphs by JIS row:" %
          (len(new) - sum(differences.values())), dict(sorted(differences.items())))


def audit(source, changes_path):
    verify_enlargements(source)
    verify_eighteen(source)
    fonts = {}
    for path in sorted(source.glob("*px/jiskan*-20??-[12].bdf.gz")):
        raw = gzip.decompress(path.read_bytes())
        fonts[path.name] = glyphs(raw)
        print(path.name, len(fonts[path.name]), "records, SHA-256", hashlib.sha256(raw).hexdigest())
    japanese = fonts["jiskan24-2003-1.bdf.gz"]
    mapping = (source / "jisx0213-2004-std.txt").read_text().splitlines()
    planes = {"3": set(), "4": set()}
    for line in mapping:
        if line.startswith(("3-", "4-")):
            pos, value, *_ = line.split("\t")
            if value:
                planes[pos[0]].add(int(pos[2:], 16))
    for name, positions in fonts.items():
        plane = "4" if "-2." in name else "3"
        print(name, "slots overlapping 2004 assignments:", len(positions.keys() & planes[plane]),
              "extra records:", len(positions.keys() - planes[plane]))
    old = fonts["jiskan24-2000-1.bdf.gz"]
    assert old.keys() == japanese.keys()
    changed = {k for k in old if old[k] != japanese[k]}
    print("Changed 24-dot plane 1 bitmaps, 2000 to 2003:", len(changed))
    if changes_path:
        groups = collections.defaultdict(set)
        for line in changes_path.read_bytes().decode("shift_jis_2004").splitlines():
            if not line.strip():
                continue
            if not line[0].isdigit():
                label = line.strip()
                continue
            _, row, cell = map(int, line.split()[0].split("-"))
            groups[label].add(((32 + row) << 8) | (32 + cell))
        assert changed == groups["Glyph differ:"] | groups["Added glyph:"]
        assert not changed & groups["Not modified:"]
        print("2003 change log verified:", {k: len(v) for k, v in groups.items()})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, nargs="?", default=Path(__file__).resolve().parents[1] / "upstream")
    parser.add_argument("--changes", type=Path, help="upstream jiskan24-2003-mod.txt in its original encoding")
    args = parser.parse_args()
    audit(args.source, args.changes)
