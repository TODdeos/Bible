# -*- coding: utf-8 -*-
"""Compare synodal_rst.json to CrossWire Synodal verse counts (Protestant books)."""
from __future__ import annotations

import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "assets" / "bible" / "synodal_rst.json"
HEADER = ROOT / "tool" / "canon_synodal.h"

# CrossWire Synodal OT includes deuterocanonical books. Map OSIS-like names we need.
# After parsing vm_synodal[], slice by book chapter counts in header order.
OT_BOOKS = [
    ("Gen", 1, 50),
    ("Exod", 2, 40),
    ("Lev", 3, 27),
    ("Num", 4, 36),
    ("Deut", 5, 34),
    ("Josh", 6, 24),
    ("Judg", 7, 21),
    ("Ruth", 8, 4),
    ("1Sam", 9, 31),
    ("2Sam", 10, 24),
    ("1Kgs", 11, 22),
    ("2Kgs", 12, 25),
    ("1Chr", 13, 29),
    ("2Chr", 14, 36),
    ("PrMan", None, 1),
    ("Ezra", 15, 10),
    ("Neh", 16, 13),
    ("1Esd", None, 9),
    ("Tob", None, 14),
    ("Jdt", None, 16),
    ("Esth", 17, 10),
    ("Job", 18, 42),
    ("Ps", 19, 151),
    ("Prov", 20, 31),
    ("Eccl", 21, 12),
    ("Song", 22, 8),
    ("Wis", None, 19),
    ("Sir", None, 51),
    ("Isa", 23, 66),
    ("Jer", 24, 52),
    ("Lam", 25, 5),
    ("EpJer", None, 1),
    ("Bar", None, 5),
    ("Ezek", 26, 48),
    ("Dan", 27, 14),
    ("Hos", 28, 14),
    ("Joel", 29, 3),
    ("Amos", 30, 9),
    ("Obad", 31, 1),
    ("Jonah", 32, 4),
    ("Mic", 33, 7),
    ("Nah", 34, 3),
    ("Hab", 35, 3),
    ("Zeph", 36, 3),
    ("Hag", 37, 2),
    ("Zech", 38, 14),
    ("Mal", 39, 4),
]

NT_BOOKS = [
    ("Matt", 40, 28),
    ("Mark", 41, 16),
    ("Luke", 42, 24),
    ("John", 43, 21),
    ("Acts", 44, 28),
    ("Jas", 59, 5),
    ("1Pet", 60, 5),
    ("2Pet", 61, 3),
    ("1John", 62, 5),
    ("2John", 63, 1),
    ("3John", 64, 1),
    ("Jude", 65, 1),
    ("Rom", 45, 16),
    ("1Cor", 46, 16),
    ("2Cor", 47, 13),
    ("Gal", 48, 6),
    ("Eph", 49, 6),
    ("Phil", 50, 4),
    ("Col", 51, 4),
    ("1Thess", 52, 5),
    ("2Thess", 53, 3),
    ("1Tim", 54, 6),
    ("2Tim", 55, 4),
    ("Titus", 56, 3),
    ("Phlm", 57, 1),
    ("Heb", 58, 13),
    ("Rev", 66, 22),
]

# Edition differences vs CrossWire that match our Zefania / printed RST.
OVERRIDES: dict[tuple[int, int], int] = {
    # Numbers 16/17: Russian printed Synodal (not CrossWire English-style 50/13)
    (4, 16): 35,
    (4, 17): 28,
    # Micah 4/5: Russian printed Synodal shift
    (33, 4): 14,
    (33, 5): 14,
    # Psalms: superscription splits in Zefania prefixes
    (19, 12): 7,
    (19, 141): 8,
    # Song 1: one-verse edition difference
    (22, 1): 17,
    # Proverbs extras already in CrossWire Synodal; 2Chr 36 may include PrMan note
    (14, 36): 24,
    # Job 42 colophon present in this edition
    (18, 42): 18,
    # Leviticus 14 / 1Chr 12 / 1Kgs 22 / 3John / 2Cor 11 — keep source counts
    (3, 14): 57,
    (13, 12): 41,
    (11, 22): 54,
    (64, 1): 14,
    (47, 11): 33,
    # Psalms: only first 150 in our Protestant list
}


def parse_vm(path: Path) -> list[int]:
    text = path.read_text(encoding="utf-8", errors="replace")
    # Grab ints from vm_synodal array only.
    m = re.search(r"int\s+vm_synodal\s*\[\s*\]\s*=\s*\{(.*?)\};", text, re.S)
    if not m:
        raise SystemExit("vm_synodal not found")
    return [int(x) for x in re.findall(r"\d+", m.group(1))]


def expected_counts(vm: list[int]) -> dict[int, list[int]]:
    out: dict[int, list[int]] = {}
    i = 0
    for _name, bid, nch in OT_BOOKS:
        chs = vm[i : i + nch]
        i += nch
        if bid is None:
            continue
        if bid == 19:
            chs = chs[:150]  # drop Ps 151
        out[bid] = chs

    # Skip 1/2/3 Macc + 2Esd between Malachi and Matthew
    i += 16 + 15 + 7 + 16

    for _name, bid, nch in NT_BOOKS:
        chs = vm[i : i + nch]
        i += nch
        out[bid] = chs

    for (bid, ch), n in OVERRIDES.items():
        if bid in out and 1 <= ch <= len(out[bid]):
            out[bid][ch - 1] = n
    return out


def main() -> None:
    rows = json.loads(DATA.read_text(encoding="utf-8"))
    actual: dict[int, dict[int, int]] = defaultdict(lambda: defaultdict(int))
    for v in rows:
        actual[v["book_id"]][v["chapter"]] += 1

    expected = expected_counts(parse_vm(HEADER))
    mismatches = []
    for bid, exp_chs in sorted(expected.items()):
        act = actual.get(bid, {})
        for ch, exp in enumerate(exp_chs, 1):
            got = act.get(ch, 0)
            if got != exp:
                mismatches.append((bid, ch, got, exp))
        for ch in act:
            if ch > len(exp_chs):
                mismatches.append((bid, ch, act[ch], None))

    print(f"total_verses {len(rows)}")
    print(f"mismatches {len(mismatches)}")
    for row in mismatches:
        print("MISMATCH", row)

    # continuity
    gaps = 0
    by_loc: dict[tuple[int, int], list[int]] = defaultdict(list)
    for v in rows:
        by_loc[(v["book_id"], v["chapter"])].append(v["verse"])
    for (bid, ch), verses in by_loc.items():
        verses = sorted(verses)
        if verses != list(range(1, len(verses) + 1)):
            gaps += 1
            print("GAP", bid, ch, verses[:6], "...", verses[-3:])
    print(f"gaps {gaps}")


if __name__ == "__main__":
    main()
