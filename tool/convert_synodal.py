# -*- coding: utf-8 -*-
"""Convert Zefania Synodal XML → synodal_rst.json with Synodal chapter/verse numbers.

The Zefania source mostly follows English/Hebrew chapter breaks. This script remaps
known boundaries to Russian Synodal numbering and strips Psalm cross-ref prefixes.
Refs: https://www.ph4.org/btraduk_ruennum.php
      CrossWire canon_synodal.h
"""
from __future__ import annotations

import json
import re
from pathlib import Path

import xml.etree.ElementTree as ET

xml_path = Path(r"D:\Codding\Bibble\tool\rus-synodal.zefania.xml")
out_path = Path(r"D:\Codding\Bibble\assets\bible\synodal_rst.json")
check_path = Path(r"D:\Codding\Bibble\tool\check_verse.txt")

_PSALM_SYN_REF = re.compile(r"^\((\d+):(\d+)\)\s+")


def _load_raw_verses() -> list[dict]:
    raw = xml_path.read_bytes()
    if raw.startswith(b"\xef\xbb\xbf"):
        raw = raw[3:]
    root = ET.fromstring(raw.decode("utf-8"))
    verses: list[dict] = []
    for book in root.findall("BIBLEBOOK"):
        book_id = int(book.get("bnumber"))
        for chapter in book.findall("CHAPTER"):
            chapter_num = int(chapter.get("cnumber"))
            for vers in chapter.findall("VERS"):
                body = (vers.text or "").strip()
                if not body:
                    continue
                verses.append(
                    {
                        "book_id": book_id,
                        "chapter": chapter_num,
                        "verse": int(vers.get("vnumber")),
                        "text": body,
                        "translation_id": 1,
                    }
                )
    return verses


def _put(row: dict, chapter: int, verse: int) -> dict:
    return {**row, "chapter": chapter, "verse": verse}


def remap_to_synodal_numbering(rows: list[dict]) -> list[dict]:
    """Remap English/Hebrew coordinates to Russian Synodal."""
    remapped: list[dict] = []
    for row in rows:
        book = row["book_id"]
        chapter = row["chapter"]
        verse = row["verse"]

        # Genesis: Eng 32:1 → Syn 31:55; Eng 32:2+ → Syn 32:1+
        if book == 1:
            if chapter == 32 and verse == 1:
                remapped.append(_put(row, 31, 55))
            elif chapter == 32 and verse >= 2:
                remapped.append(_put(row, 32, verse - 1))
            else:
                remapped.append(row)
            continue

        # Exodus: Eng 7:26-29 → Syn 8:1-4; Eng 8:x → Syn 8:x+4
        #         Eng 21:37 → Syn 22:1; Eng 22:x → Syn 22:x+1
        if book == 2:
            if chapter == 7 and verse >= 26:
                remapped.append(_put(row, 8, verse - 25))
            elif chapter == 8:
                remapped.append(_put(row, 8, verse + 4))
            elif chapter == 21 and verse == 37:
                remapped.append(_put(row, 22, 1))
            elif chapter == 22:
                remapped.append(_put(row, 22, verse + 1))
            else:
                remapped.append(row)
            continue

        # Leviticus: Eng 5:20-26 → Syn 6:1-7; Eng 6:x → Syn 6:x+7
        if book == 3:
            if chapter == 5 and verse >= 20:
                remapped.append(_put(row, 6, verse - 19))
            elif chapter == 6:
                remapped.append(_put(row, 6, verse + 7))
            else:
                remapped.append(row)
            continue

        # Numbers: Eng 12:16 → Syn 13:1; Eng 13:x → Syn 13:x+1
        # (16/17 already Synodal in this Zefania file: 16=35, 17=28)
        if book == 4:
            if chapter == 12 and verse == 16:
                remapped.append(_put(row, 13, 1))
            elif chapter == 13:
                remapped.append(_put(row, 13, verse + 1))
            else:
                remapped.append(row)
            continue

        # Deuteronomy boundaries
        if book == 5:
            if chapter == 13 and verse == 1:
                remapped.append(_put(row, 12, 32))
            elif chapter == 13 and verse >= 2:
                remapped.append(_put(row, 13, verse - 1))
            elif chapter == 23 and verse == 1:
                remapped.append(_put(row, 22, 30))
            elif chapter == 23 and verse >= 2:
                remapped.append(_put(row, 23, verse - 1))
            elif chapter == 28 and verse == 69:
                remapped.append(_put(row, 29, 1))
            elif chapter == 29:
                remapped.append(_put(row, 29, verse + 1))
            else:
                remapped.append(row)
            continue

        # Joshua: Eng 6:1 → Syn 5:16; Eng 6:2+ → Syn 6:1+
        if book == 6:
            if chapter == 6 and verse == 1:
                remapped.append(_put(row, 5, 16))
            elif chapter == 6 and verse >= 2:
                remapped.append(_put(row, 6, verse - 1))
            else:
                remapped.append(row)
            continue

        # 1 Samuel: Eng 21:1 → Syn 20:43; Eng 21:2+ → Syn 21:1+
        if book == 9:
            if chapter == 21 and verse == 1:
                remapped.append(_put(row, 20, 43))
            elif chapter == 21 and verse >= 2:
                remapped.append(_put(row, 21, verse - 1))
            else:
                remapped.append(row)
            continue

        # 2 Samuel: Eng 19:1 → Syn 18:33; Eng 19:2+ → Syn 19:1+
        if book == 10:
            if chapter == 19 and verse == 1:
                remapped.append(_put(row, 18, 33))
            elif chapter == 19 and verse >= 2:
                remapped.append(_put(row, 19, verse - 1))
            else:
                remapped.append(row)
            continue

        # 1 Kings: Eng 5:1-14 → Syn 4:21-34; Eng 5:15+ → Syn 5:1+
        if book == 11:
            if chapter == 5 and verse <= 14:
                remapped.append(_put(row, 4, 20 + verse))
            elif chapter == 5 and verse >= 15:
                remapped.append(_put(row, 5, verse - 14))
            else:
                remapped.append(row)
            continue

        # 2 Kings: Eng 12:1 → Syn 11:21; Eng 12:2+ → Syn 12:1+
        if book == 12:
            if chapter == 12 and verse == 1:
                remapped.append(_put(row, 11, 21))
            elif chapter == 12 and verse >= 2:
                remapped.append(_put(row, 12, verse - 1))
            else:
                remapped.append(row)
            continue

        # 1 Chronicles: Eng 5:27-41 → Syn 6:1-15; Eng 6:x → Syn 6:x+15
        if book == 13:
            if chapter == 5 and verse >= 27:
                remapped.append(_put(row, 6, verse - 26))
            elif chapter == 6:
                remapped.append(_put(row, 6, verse + 15))
            else:
                remapped.append(row)
            continue

        # 2 Chronicles: Eng 1:18 → Syn 2:1; Eng 2:x → Syn 2:x+1
        # Zefania already moved Eng 14:1 to 13:23; Synodal/CrossWire keep Eng split.
        if book == 14:
            if chapter == 1 and verse == 18:
                remapped.append(_put(row, 2, 1))
            elif chapter == 2:
                remapped.append(_put(row, 2, verse + 1))
            elif chapter == 13 and verse == 23:
                remapped.append(_put(row, 14, 1))
            elif chapter == 14:
                remapped.append(_put(row, 14, verse + 1))
            else:
                remapped.append(row)
            continue

        # Nehemiah: Eng 3:33-38 → Syn 4:1-6; Eng 4:x → Syn 4:x+6
        #           Eng 10:1 → Syn 9:38; Eng 10:2+ → Syn 10:1+
        if book == 16:
            if chapter == 3 and verse >= 33:
                remapped.append(_put(row, 4, verse - 32))
            elif chapter == 4:
                remapped.append(_put(row, 4, verse + 6))
            elif chapter == 10 and verse == 1:
                remapped.append(_put(row, 9, 38))
            elif chapter == 10 and verse >= 2:
                remapped.append(_put(row, 10, verse - 1))
            else:
                remapped.append(row)
            continue

        # Job: Zefania keeps Eng 40:1-24 then appends Eng 41:1-8 as 40:25-32;
        #      Eng 41:9-34 are already Syn 41:1-26.
        # Eng 40:1-5 → Syn 39:31-35; Eng 40:6-32 → Syn 40:1-27.
        if book == 18:
            if chapter == 40 and verse <= 5:
                remapped.append(_put(row, 39, 30 + verse))
            elif chapter == 40 and verse >= 6:
                remapped.append(_put(row, 40, verse - 5))
            else:
                remapped.append(row)
            continue

        # Psalms: Hebrew chapters with Synodal "(ch:v)" prefixes in the text.
        if book == 19:
            match = _PSALM_SYN_REF.match(row["text"])
            if match:
                remapped.append(
                    {
                        **row,
                        "chapter": int(match.group(1)),
                        "verse": int(match.group(2)),
                        "text": row["text"][match.end() :],
                    }
                )
            else:
                remapped.append(row)
            continue

        # Isaiah: Eng 8:23 → Syn 9:1; Eng 9:x → Syn 9:x+1
        # Zefania already put Eng 64:1 at 63:20; Synodal keeps it as 64:1.
        # Eng 3:20 is second half of Syn 3:19.
        if book == 23:
            if chapter == 3 and verse == 20:
                remapped.append(_put(row, 3, 19))
            elif chapter == 3 and verse > 20:
                remapped.append(_put(row, 3, verse - 1))
            elif chapter == 8 and verse == 23:
                remapped.append(_put(row, 9, 1))
            elif chapter == 9:
                remapped.append(_put(row, 9, verse + 1))
            elif chapter == 63 and verse == 20:
                remapped.append(_put(row, 64, 1))
            elif chapter == 64:
                remapped.append(_put(row, 64, verse + 1))
            else:
                remapped.append(row)
            continue

        # Jeremiah: Zefania already moved Eng 9:1 to 8:23; Synodal keeps Eng 8/9 split.
        if book == 24:
            if chapter == 8 and verse == 23:
                remapped.append(_put(row, 9, 1))
            elif chapter == 9:
                remapped.append(_put(row, 9, verse + 1))
            else:
                remapped.append(row)
            continue

        # Ezekiel: Eng 21:1-5 → Syn 20:45-49; Eng 21:6+ → Syn 21:1+
        if book == 26:
            if chapter == 21 and verse <= 5:
                remapped.append(_put(row, 20, 44 + verse))
            elif chapter == 21 and verse >= 6:
                remapped.append(_put(row, 21, verse - 5))
            else:
                remapped.append(row)
            continue

        # Daniel: Eng 6:1 → Syn 5:31; Eng 6:2+ → Syn 6:1+
        # (ch 3 Prayer of Azariah and ch 13–14 kept as in Synodal Orthodox)
        if book == 27:
            if chapter == 6 and verse == 1:
                remapped.append(_put(row, 5, 31))
            elif chapter == 6 and verse >= 2:
                remapped.append(_put(row, 6, verse - 1))
            else:
                remapped.append(row)
            continue

        # Hosea: Eng 2:1-2 → Syn 1:10-11; Eng 2:3+ → Syn 2:1+
        #        Eng 12:1 → Syn 11:12; Eng 12:2+ → Syn 12:1+
        if book == 28:
            if chapter == 2 and verse <= 2:
                remapped.append(_put(row, 1, 9 + verse))
            elif chapter == 2 and verse >= 3:
                remapped.append(_put(row, 2, verse - 2))
            elif chapter == 12 and verse == 1:
                remapped.append(_put(row, 11, 12))
            elif chapter == 12 and verse >= 2:
                remapped.append(_put(row, 12, verse - 1))
            else:
                remapped.append(row)
            continue

        # Joel: Heb 3 → Syn 2:28-32; Heb 4 → Syn 3
        if book == 29:
            if chapter == 3:
                remapped.append(_put(row, 2, 27 + verse))
            elif chapter == 4:
                remapped.append(_put(row, 3, verse))
            else:
                remapped.append(row)
            continue

        # Nahum: Eng 2:1 → Syn 1:15; Eng 2:2+ → Syn 2:1+
        if book == 34:
            if chapter == 2 and verse == 1:
                remapped.append(_put(row, 1, 15))
            elif chapter == 2 and verse >= 2:
                remapped.append(_put(row, 2, verse - 1))
            else:
                remapped.append(row)
            continue

        # Zechariah: Eng 2:1-4 → Syn 1:18-21; Eng 2:5+ → Syn 2:1+
        if book == 38:
            if chapter == 2 and verse <= 4:
                remapped.append(_put(row, 1, 17 + verse))
            elif chapter == 2 and verse >= 5:
                remapped.append(_put(row, 2, verse - 4))
            else:
                remapped.append(row)
            continue

        # Romans: Eng 16:25-27 → Syn 14:24-26
        if book == 45:
            if chapter == 16 and verse >= 25:
                remapped.append(_put(row, 14, verse - 1))  # 25→24, 26→25, 27→26
            else:
                remapped.append(row)
            continue

        remapped.append(row)
    return remapped


def _find(book: int, chapter: int, verse: int) -> str:
    return next(
        v["text"]
        for v in verses
        if v["book_id"] == book and v["chapter"] == chapter and v["verse"] == verse
    )


def _count(book: int, chapter: int) -> int:
    return sum(1 for v in verses if v["book_id"] == book and v["chapter"] == chapter)


def _assert_unique() -> None:
    seen: set[tuple[int, int, int]] = set()
    for v in verses:
        key = (v["book_id"], v["chapter"], v["verse"])
        assert key not in seen, f"duplicate verse {key}"
        seen.add(key)


def merge_duplicate_refs(rows: list[dict]) -> list[dict]:
    """Merge verses that share book/chapter/verse (e.g. Isa 63:19 + Eng 64:1)."""
    merged: dict[tuple[int, int, int], dict] = {}
    order: list[tuple[int, int, int]] = []
    for row in rows:
        key = (row["book_id"], row["chapter"], row["verse"])
        if key not in merged:
            merged[key] = dict(row)
            order.append(key)
        else:
            prev = merged[key]["text"].rstrip()
            nxt = row["text"].lstrip()
            merged[key]["text"] = f"{prev} {nxt}" if prev and nxt else prev or nxt
    return [merged[k] for k in order]


verses = merge_duplicate_refs(remap_to_synodal_numbering(_load_raw_verses()))
verses.sort(key=lambda v: (v["book_id"], v["chapter"], v["verse"]))
_assert_unique()

out_path.parent.mkdir(parents=True, exist_ok=True)
with out_path.open("w", encoding="utf-8") as f:
    json.dump(verses, f, ensure_ascii=False, separators=(",", ":"))

# Spot-check remapped boundaries against Synodal expectations
assert _count(1, 31) == 55 and _count(1, 32) == 32
assert _count(2, 7) == 25 and _count(2, 8) == 32
assert _count(2, 21) == 36 and _count(2, 22) == 31
assert _count(3, 5) == 19 and _count(3, 6) == 30
assert _count(4, 12) == 15 and _count(4, 13) == 34
assert _count(4, 16) == 35 and _count(4, 17) == 28  # Russian printed Synodal
assert _count(5, 12) == 32 and _count(5, 13) == 18
assert _count(5, 22) == 30 and _count(5, 23) == 25
assert _count(5, 28) == 68 and _count(5, 29) == 29
assert _count(6, 5) == 16 and _count(6, 6) == 26
assert _count(9, 20) == 43 and _count(9, 21) == 15
assert _count(10, 18) == 33 and _count(10, 19) == 43
assert _count(11, 4) == 34 and _count(11, 5) == 18
assert _count(12, 11) == 21 and _count(12, 12) == 21
assert _count(13, 5) == 26 and _count(13, 6) == 81
assert _count(14, 1) == 17 and _count(14, 2) == 18
assert _count(14, 13) == 22 and _count(14, 14) == 15
assert _count(16, 3) == 32 and _count(16, 4) == 23
assert _count(16, 9) == 38 and _count(16, 10) == 39
assert _count(18, 39) == 35 and _count(18, 40) == 27 and _count(18, 41) == 26
assert _count(19, 9) == 39 and _count(19, 113) == 26
assert _count(19, 136) == 9 and _count(19, 137) == 8
assert "Вавилон" in _find(19, 136, 1)
assert not any(v["text"].startswith("(") for v in verses if v["book_id"] == 19)
assert _count(23, 3) == 25
assert _count(23, 8) == 22 and _count(23, 9) == 21
assert _count(23, 63) == 19 and _count(23, 64) == 12
assert _count(24, 8) == 22 and _count(24, 9) == 26
assert _count(26, 20) == 49 and _count(26, 21) == 32
assert _count(27, 3) == 100 and _count(27, 5) == 31 and _count(27, 6) == 28
assert _count(27, 13) == 64 and _count(27, 14) == 42
assert _count(28, 1) == 11 and _count(28, 2) == 23
assert _count(28, 11) == 12 and _count(28, 12) == 14
assert _count(29, 2) == 32 and _count(29, 3) == 21
assert _count(34, 1) == 15 and _count(34, 2) == 13
assert _count(38, 1) == 21 and _count(38, 2) == 13
assert _count(45, 14) == 26 and _count(45, 16) == 24
assert "Фаран" in _find(4, 13, 1) or "фаран" in _find(4, 13, 1).lower()

print("gen_31_32", _count(1, 31), _count(1, 32))
print("exod_7_8", _count(2, 7), _count(2, 8))
print("num_12_13", _count(4, 12), _count(4, 13))
print("josh_5_6", _count(6, 5), _count(6, 6))
print("job_39_40_41", _count(18, 39), _count(18, 40), _count(18, 41))
print("ps_9_113_136", _count(19, 9), _count(19, 113), _count(19, 136))
print("dan_3_5_6", _count(27, 3), _count(27, 5), _count(27, 6))
print("joel_2_3", _count(29, 2), _count(29, 3))
print("rom_14_16", _count(45, 14), _count(45, 16))

gen = next(v for v in verses if v["book_id"] == 1 and v["chapter"] == 1 and v["verse"] == 1)
john = next(v for v in verses if v["book_id"] == 43 and v["chapter"] == 1 and v["verse"] == 1)
check_path.write_text(f"{gen['text']}\n{john['text']}\n", encoding="utf-8")

print("verse_count", len(verses))
print("gen_codepoints", [ord(c) for c in gen["text"][:20]])
print("john_codepoints", [ord(c) for c in john["text"][:20]])
print("gen_starts_with_V", ord(gen["text"][0]) == 0x0412)
print("json_size", out_path.stat().st_size)
reloaded = json.loads(out_path.read_text(encoding="utf-8"))
r0 = reloaded[0]["text"]
print("reload_ok", ord(r0[0]) == 0x0412, [ord(c) for c in r0[:10]])
