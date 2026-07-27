# -*- coding: utf-8 -*-
import xml.etree.ElementTree as ET
from pathlib import Path

XML = Path(r"D:\Codding\Bibble\tool\eng-kjv.osis.xml")
root = ET.parse(XML).getroot()
print("root", root.tag, root.attrib)


def local(tag: str) -> str:
    return tag.rsplit("}", 1)[-1] if "}" in tag else tag

count = 0
for el in root.iter():
    if local(el.tag) != "verse":
        continue
    count += 1
    if count <= 5 or count in (100, 1000):
        print("attrib", el.attrib)
        print("text_sample", repr((el.text or "")[:80]))
        # children
        kids = [(local(c.tag), c.attrib, (c.text or "")[:40]) for c in list(el)[:5]]
        print("kids", kids)
print("total", count)

# Also look for sID / eID milestone pattern
mile = 0
for el in root.iter():
    if local(el.tag) == "verse" and ("sID" in el.attrib or any("sID" in k for k in el.attrib)):
        mile += 1
print("milestone_startish", mile)
