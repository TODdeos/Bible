# -*- coding: utf-8 -*-
import json
from pathlib import Path

# Re-convert ensuring UTF-8 file is correct
import xml.etree.ElementTree as ET

xml_path = Path(r"D:\Codding\Bibble\tool\rus-synodal.zefania.xml")
out_path = Path(r"D:\Codding\Bibble\assets\bible\synodal_rst.json")
check_path = Path(r"D:\Codding\Bibble\tool\check_verse.txt")

raw = xml_path.read_bytes()
# strip BOM if present
if raw.startswith(b"\xef\xbb\xbf"):
    raw = raw[3:]
text = raw.decode("utf-8")
root = ET.fromstring(text)
verses = []
for book in root.findall("BIBLEBOOK"):
    book_id = int(book.get("bnumber"))
    for chapter in book.findall("CHAPTER"):
        chapter_num = int(chapter.get("cnumber"))
        for vers in chapter.findall("VERS"):
            vnum = int(vers.get("vnumber"))
            body = (vers.text or "").strip()
            if not body:
                continue
            verses.append(
                {
                    "book_id": book_id,
                    "chapter": chapter_num,
                    "verse": vnum,
                    "text": body,
                    "translation_id": 1,
                }
            )

# Zefania source uses Hebrew Joel numbering (4 chapters). Synodal editions
# use 3 chapters: Heb 3:1-5 → Syn 2:28-32, Heb 4:1-21 → Syn 3:1-21.
def remap_joel_to_synodal(rows: list[dict]) -> list[dict]:
    remapped: list[dict] = []
    for row in rows:
        if row["book_id"] != 29:
            remapped.append(row)
            continue
        chapter = row["chapter"]
        verse = row["verse"]
        if chapter == 3:
            remapped.append({**row, "chapter": 2, "verse": 27 + verse})
        elif chapter == 4:
            remapped.append({**row, "chapter": 3, "verse": verse})
        else:
            remapped.append(row)
    return remapped


verses = remap_joel_to_synodal(verses)

out_path.parent.mkdir(parents=True, exist_ok=True)
with out_path.open("w", encoding="utf-8") as f:
    json.dump(verses, f, ensure_ascii=False, separators=(",", ":"))

gen = next(v for v in verses if v["book_id"] == 1 and v["chapter"] == 1 and v["verse"] == 1)
john = next(v for v in verses if v["book_id"] == 43 and v["chapter"] == 1 and v["verse"] == 1)
check_path.write_text(f"{gen['text']}\n{john['text']}\n", encoding="utf-8")

# Validate codepoints without printing Cyrillic
print("verse_count", len(verses))
print("gen_codepoints", [ord(c) for c in gen["text"][:20]])
print("john_codepoints", [ord(c) for c in john["text"][:20]])
print("gen_starts_with_V", ord(gen["text"][0]) == 0x0412)  # В
print("json_size", out_path.stat().st_size)
# reload and verify
reloaded = json.loads(out_path.read_text(encoding="utf-8"))
r0 = reloaded[0]["text"]
print("reload_ok", ord(r0[0]) == 0x0412, [ord(c) for c in r0[:10]])
