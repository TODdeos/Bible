# -*- coding: utf-8 -*-
from pathlib import Path

raw = Path(r"D:\Codding\Bibble\tool\rus-synodal.zefania.xml").read_bytes()
marker = b'vnumber="1">'
i = raw.find(marker)
print("pos", i)
chunk = raw[i : i + 100]
print(chunk)
print("bytes after >", list(chunk[len(marker) : len(marker) + 40]))

payload = chunk[len(marker) :]
for enc in ("utf-8", "cp1251", "koi8-r", "latin1"):
    print(enc, repr(payload.decode(enc, errors="replace")[:50]))

# double encoding checks
s = payload.decode("latin1")
for a, b in (("latin1", "utf-8"), ("cp1251", "utf-8"), ("latin1", "cp1251")):
    try:
        fixed = s.encode(a).decode(b)
        print(f"{a}->{b}", repr(fixed[:50]))
    except Exception as e:
        print(f"{a}->{b}", e)
