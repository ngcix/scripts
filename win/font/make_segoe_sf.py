#!/usr/bin/env python3
"""Rename SF Pro Display OTFs so Windows exposes them as Segoe UI families.

Only the 'name' table (and the table directory / checksums) is rewritten; outlines
are copied byte-for-byte. Run with: python3 -I make_segoe_sf.py <src_dir> <out_dir>
"""
import os
import struct
import sys

# output file -> (source file, legacy family, legacy subfamily,
#                 typographic family, typographic subfamily, full name, postscript name)
MAP = [
    ("SegoeUI-Regular.otf",        "SF-Pro-Display-Regular.otf",       "Segoe UI",          "Regular",     "Segoe UI", "Regular",     "Segoe UI",              "SegoeUI-Regular"),
    ("SegoeUI-Italic.otf",         "SF-Pro-Display-RegularItalic.otf", "Segoe UI",          "Italic",      "Segoe UI", "Italic",      "Segoe UI Italic",       "SegoeUI-Italic"),
    ("SegoeUI-Bold.otf",           "SF-Pro-Display-Bold.otf",          "Segoe UI",          "Bold",        "Segoe UI", "Bold",        "Segoe UI Bold",         "SegoeUI-Bold"),
    ("SegoeUI-BoldItalic.otf",     "SF-Pro-Display-BoldItalic.otf",    "Segoe UI",          "Bold Italic", "Segoe UI", "Bold Italic", "Segoe UI Bold Italic",  "SegoeUI-BoldItalic"),
    ("SegoeUI-Light.otf",          "SF-Pro-Display-Light.otf",         "Segoe UI Light",    "Regular",     "Segoe UI", "Light",       "Segoe UI Light",        "SegoeUI-Light"),
    ("SegoeUI-LightItalic.otf",    "SF-Pro-Display-LightItalic.otf",   "Segoe UI Light",    "Italic",      "Segoe UI", "Light Italic","Segoe UI Light Italic", "SegoeUI-LightItalic"),
    ("SegoeUI-Semilight.otf",      "SF-Pro-Display-Light.otf",         "Segoe UI Semilight","Regular",     "Segoe UI", "Semilight",   "Segoe UI Semilight",    "SegoeUI-Semilight"),
    ("SegoeUI-SemilightItalic.otf","SF-Pro-Display-LightItalic.otf",   "Segoe UI Semilight","Italic",      "Segoe UI", "Semilight Italic","Segoe UI Semilight Italic","SegoeUI-SemilightItalic"),
    ("SegoeUI-Semibold.otf",       "SF-Pro-Display-Semibold.otf",      "Segoe UI Semibold", "Regular",     "Segoe UI", "Semibold",    "Segoe UI Semibold",     "SegoeUI-Semibold"),
    ("SegoeUI-SemiboldItalic.otf", "SF-Pro-Display-SemiboldItalic.otf","Segoe UI Semibold", "Italic",      "Segoe UI", "Semibold Italic","Segoe UI Semibold Italic","SegoeUI-SemiboldItalic"),
    ("SegoeUI-Black.otf",          "SF-Pro-Display-Black.otf",         "Segoe UI Black",    "Regular",     "Segoe UI", "Black",       "Segoe UI Black",        "SegoeUI-Black"),
    ("SegoeUI-BlackItalic.otf",    "SF-Pro-Display-BlackItalic.otf",   "Segoe UI Black",    "Italic",      "Segoe UI", "Black Italic","Segoe UI Black Italic", "SegoeUI-BlackItalic"),
]

NAME_IDS_TO_SET = (1, 2, 3, 4, 6, 16, 17)


def read_tables(data):
    num = struct.unpack(">H", data[4:6])[0]
    tables = {}
    for i in range(num):
        tag, _cs, off, ln = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
        tables[tag.decode("latin-1")] = data[off:off + ln]
    return data[:4], tables


def checksum(b):
    b = b + b"\0" * ((4 - len(b) % 4) % 4)
    return sum(struct.unpack(">%dI" % (len(b) // 4), b)) & 0xFFFFFFFF


def parse_name(tbl):
    fmt, count, str_off = struct.unpack(">HHH", tbl[:6])
    recs = {}
    for i in range(count):
        pid, eid, lid, nid, ln, off = struct.unpack(">HHHHHH", tbl[6 + 12 * i:18 + 12 * i])
        recs[(pid, eid, lid, nid)] = tbl[str_off + off:str_off + off + ln]
    return recs


def encode(value, pid):
    return value.encode("utf-16-be") if pid == 3 else value.encode("ascii")


def build_name(recs):
    items = sorted(recs.items())
    strings = b""
    header = struct.pack(">HHH", 0, len(items), 6 + 12 * len(items))
    body = b""
    for (pid, eid, lid, nid), raw in items:
        body += struct.pack(">HHHHHH", pid, eid, lid, nid, len(raw), len(strings))
        strings += raw
    return header + body + strings


def rename(src_bytes, fam, sub, tfam, tsub, full, ps):
    _, tables = read_tables(src_bytes)
    recs = parse_name(tables["name"])
    values = {1: fam, 2: sub, 3: f"{ps};renamed", 4: full, 6: ps, 16: tfam, 17: tsub}
    # Drop old values for the ids we set, then write Mac + Windows records.
    recs = {k: v for k, v in recs.items() if k[3] not in NAME_IDS_TO_SET}
    for nid, val in values.items():
        recs[(3, 1, 0x409, nid)] = encode(val, 3)
        recs[(1, 0, 0, nid)] = encode(val, 1)
    tables["name"] = build_name(recs)
    return assemble(tables)


def assemble(tables):
    tags = sorted(tables)
    n = len(tags)
    sel = 1 << (n.bit_length() - 1)
    search = sel * 16
    entry_sel = sel.bit_length() - 1
    rng = n * 16 - search
    head = struct.pack(">4sHHHH", b"OTTO", n, search, entry_sel, rng)
    offset = 12 + 16 * n
    directory = b""
    body = b""
    for tag in tags:
        data = tables[tag]
        if tag == "head":
            data = data[:8] + b"\0\0\0\0" + data[12:]  # zero checkSumAdjustment first
        pad = data + b"\0" * ((4 - len(data) % 4) % 4)
        directory += struct.pack(">4sIII", tag.encode("latin-1"), checksum(data), offset, len(data))
        body += pad
        offset += len(pad)
    font = head + directory + body
    adj = (0xB1B0AFBA - checksum(font)) & 0xFFFFFFFF
    # patch head.checkSumAdjustment
    for i, tag in enumerate(tags):
        if tag == "head":
            off = struct.unpack(">I", directory[16 * i + 8:16 * i + 12])[0]
            font = font[:off + 8] + struct.pack(">I", adj) + font[off + 12:]
    return font


def main():
    src_dir, out_dir = sys.argv[1], sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    for out_name, src_name, fam, sub, tfam, tsub, full, ps in MAP:
        with open(os.path.join(src_dir, src_name), "rb") as f:
            data = f.read()
        with open(os.path.join(out_dir, out_name), "wb") as f:
            f.write(rename(data, fam, sub, tfam, tsub, full, ps))
        print("wrote", out_name, "<-", src_name)


if __name__ == "__main__":
    main()
