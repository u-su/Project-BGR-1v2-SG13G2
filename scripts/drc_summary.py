# Summarise KLayout lyrdb DRC results. Exit 1 if any violation.
import sys, glob, xml.etree.ElementTree as ET, collections
rd = sys.argv[1]
cnt = collections.Counter(); where = {}
for f in glob.glob(rd + "/**/*.lyrdb", recursive=True):
    root = ET.parse(f).getroot()
    for it in root.iter("item"):
        cat = (it.findtext("category") or "?").strip("'")
        cnt[cat] += 1
        v = it.find("values")
        if cat not in where and v is not None:
            where[cat] = (v.findtext("value") or "")[:120]
tot = sum(cnt.values())
print("DRC violations:", tot)
for k, n in sorted(cnt.items()):
    print("  %-28s %5d   e.g. %s" % (k, n, where.get(k, "")))
sys.exit(1 if tot else 0)
