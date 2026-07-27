# -*- coding: utf-8 -*-
"""Download Modern Russian (RBO) text from JustBible API into JSON asset."""
from __future__ import annotations

import json
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "bible" / "rbo_modern.json"

BOOKS = [
    (1, 50), (2, 40), (3, 27), (4, 36), (5, 34), (6, 24), (7, 21), (8, 4),
    (9, 31), (10, 24), (11, 22), (12, 25), (13, 29), (14, 36), (15, 10),
    (16, 13), (17, 10), (18, 42), (19, 150), (20, 31), (21, 12), (22, 8),
    (23, 66), (24, 52), (25, 5), (26, 48), (27, 12), (28, 14), (29, 3),
    (30, 9), (31, 1), (32, 4), (33, 7), (34, 3), (35, 3), (36, 3),
    (37, 2), (38, 14), (39, 4), (40, 28), (41, 16), (42, 24), (43, 21),
    (44, 28), (45, 16), (46, 16), (47, 13), (48, 6), (49, 6), (50, 4),
    (51, 4), (52, 5), (53, 3), (54, 6), (55, 4), (56, 3), (57, 1),
    (58, 13), (59, 5), (60, 5), (61, 3), (62, 5), (63, 1), (64, 1),
    (65, 1), (66, 22),
]

APP_TO_JB = {i: i for i in range(1, 45)}
APP_TO_JB.update(
    {
        45: 52, 46: 53, 47: 54, 48: 55, 49: 56, 50: 57, 51: 58, 52: 59,
        53: 60, 54: 61, 55: 62, 56: 63, 57: 64, 58: 65, 59: 45, 60: 46,
        61: 47, 62: 48, 63: 49, 64: 50, 65: 51, 66: 66,
    }
)

TRANSLATION_ID = 2
API = "https://justbible.ru/api/bible?translation=rbo&book={book}&chapter={chapter}"


def log(msg: str) -> None:
    print(msg, flush=True)


def fetch_chapter(app_book: int, chapter: int) -> tuple[int, int, dict | None, str | None]:
    jb_book = APP_TO_JB[app_book]
    url = API.format(book=jb_book, chapter=chapter)
    last_err = None
    for attempt in range(5):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "BibbleDownloader/1.0"})
            with urllib.request.urlopen(req, timeout=40) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            return app_book, chapter, data, None
        except Exception as exc:  # noqa: BLE001
            last_err = str(exc)
            time.sleep(0.4 * (attempt + 1))
    return app_book, chapter, None, last_err


def main() -> None:
    jobs = [(book, ch) for book, chapters in BOOKS for ch in range(1, chapters + 1)]
    log(f"jobs={len(jobs)}")
    verses: list[dict] = []
    errors: list[str] = []
    done = 0

    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = [pool.submit(fetch_chapter, b, c) for b, c in jobs]
        for fut in as_completed(futures):
            app_book, chapter, payload, err = fut.result()
            done += 1
            if err or payload is None:
                errors.append(f"app={app_book} ch={chapter}: {err}")
            else:
                for key, text in payload.items():
                    if key == "info":
                        continue
                    try:
                        verse_num = int(key)
                    except ValueError:
                        continue
                    if not isinstance(text, str) or not text.strip():
                        continue
                    verses.append(
                        {
                            "book_id": app_book,
                            "chapter": chapter,
                            "verse": verse_num,
                            "text": text.strip(),
                            "translation_id": TRANSLATION_ID,
                        }
                    )
            if done % 50 == 0 or done == len(jobs):
                log(f"progress {done}/{len(jobs)} verses={len(verses)} errors={len(errors)}")

    verses.sort(key=lambda v: (v["book_id"], v["chapter"], v["verse"]))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", encoding="utf-8") as f:
        json.dump(verses, f, ensure_ascii=False, separators=(",", ":"))

    gen = next(v for v in verses if v["book_id"] == 1 and v["chapter"] == 1 and v["verse"] == 1)
    log(f"wrote {OUT} size={OUT.stat().st_size}")
    log(f"count={len(verses)} books={len({v['book_id'] for v in verses})}")
    log(f"gen1:1 cps={[ord(c) for c in gen['text'][:15]]}")
    log(f"errors={len(errors)}")
    for e in errors[:20]:
        log(e)


if __name__ == "__main__":
    main()
