# -*- coding: utf-8 -*-
"""Convert eng-kjv.osis.xml (milestone verses) into assets/bible/kjv.json."""
from __future__ import annotations

import json
import re
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
XML = ROOT / "tool" / "eng-kjv.osis.xml"
OUT = ROOT / "assets" / "bible" / "kjv.json"
TRANSLATION_ID = 3

OSIS_TO_APP = {
    "Gen": 1, "Exod": 2, "Lev": 3, "Num": 4, "Deut": 5,
    "Josh": 6, "Judg": 7, "Ruth": 8, "1Sam": 9, "2Sam": 10,
    "1Kgs": 11, "2Kgs": 12, "1Chr": 13, "2Chr": 14, "Ezra": 15,
    "Neh": 16, "Esth": 17, "Job": 18, "Ps": 19, "Prov": 20,
    "Eccl": 21, "Song": 22, "Isa": 23, "Jer": 24, "Lam": 25,
    "Ezek": 26, "Dan": 27, "Hos": 28, "Joel": 29, "Amos": 30,
    "Obad": 31, "Jonah": 32, "Mic": 33, "Nah": 34, "Hab": 35,
    "Zeph": 36, "Hag": 37, "Zech": 38, "Mal": 39,
    "Matt": 40, "Mark": 41, "Luke": 42, "John": 43, "Acts": 44,
    "Rom": 45, "1Cor": 46, "2Cor": 47, "Gal": 48, "Eph": 49,
    "Phil": 50, "Col": 51, "1Thess": 52, "2Thess": 53, "1Tim": 54,
    "2Tim": 55, "Titus": 56, "Phlm": 57, "Heb": 58, "Jas": 59,
    "1Pet": 60, "2Pet": 61, "1John": 62, "2John": 63, "3John": 64,
    "Jude": 65, "Rev": 66,
}

VERSE_ID_RE = re.compile(r"^([1-3]?[A-Za-z]+)\.(\d+)\.(\d+)$")
SKIP_TAGS = {"note", "title", "milestone", "reference"}


def local(tag: str) -> str:
    return tag.rsplit("}", 1)[-1] if "}" in tag else tag


def parse_osis_id(osis_id: str) -> tuple[int, int, int] | None:
    osis_id = osis_id.split()[0]
    m = VERSE_ID_RE.match(osis_id)
    if not m:
        return None
    book = OSIS_TO_APP.get(m.group(1))
    if book is None:
        return None
    return book, int(m.group(2)), int(m.group(3))


def main() -> None:
    print(f"parsing {XML}", flush=True)
    root = ET.parse(XML).getroot()

    verses: list[dict] = []
    current: tuple[int, int, int] | None = None
    buf: list[str] = []
    unknown: set[str] = set()

    def flush() -> None:
        nonlocal current, buf
        if current is None:
            buf = []
            return
        text = " ".join("".join(buf).split()).strip()
        buf = []
        if text:
            book_id, chapter, verse = current
            verses.append(
                {
                    "book_id": book_id,
                    "chapter": chapter,
                    "verse": verse,
                    "text": text,
                    "translation_id": TRANSLATION_ID,
                }
            )
        current = None

    def walk(el: ET.Element) -> None:
        nonlocal current
        name = local(el.tag)

        if name == "verse":
            # Milestone start
            if "sID" in el.attrib or ("osisID" in el.attrib and "eID" not in el.attrib):
                flush()
                osis_id = el.attrib.get("osisID")
                if osis_id:
                    parsed = parse_osis_id(osis_id)
                    if parsed is None:
                        unknown.add(osis_id.split()[0])
                        current = None
                    else:
                        current = parsed
                # milestone elements usually have no children/text
                if el.tail and current is not None:
                    buf.append(el.tail)
                return
            # Milestone end
            if "eID" in el.attrib:
                flush()
                if el.tail and current is not None:
                    buf.append(el.tail)
                return

        if name in SKIP_TAGS:
            # still keep tails that belong to current verse
            if el.tail and current is not None:
                buf.append(el.tail)
            return

        if current is not None and el.text:
            buf.append(el.text)

        for child in el:
            walk(child)

        if current is not None and el.tail:
            buf.append(el.tail)

    walk(root)
    flush()

    verses.sort(key=lambda v: (v["book_id"], v["chapter"], v["verse"]))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", encoding="utf-8") as f:
        json.dump(verses, f, ensure_ascii=False, separators=(",", ":"))

    print(f"wrote {OUT} size={OUT.stat().st_size}", flush=True)
    print(f"count={len(verses)} books={len({v['book_id'] for v in verses})}", flush=True)
    gen = next(v for v in verses if v["book_id"] == 1 and v["chapter"] == 1 and v["verse"] == 1)
    john = next(v for v in verses if v["book_id"] == 43 and v["chapter"] == 1 and v["verse"] == 1)
    print("gen1:1", gen["text"][:100], flush=True)
    print("john1:1", john["text"][:100], flush=True)
    if unknown:
        print("unknown", sorted(unknown)[:15], flush=True)


if __name__ == "__main__":
    main()
