#!/usr/bin/env python3
"""Merge the +COV files and print functional coverage by group.
usage: cov_report.py STABLE file.cov..."""
import sys
GROUPS = [("event kind", 0, 3), ("bounces before press", 3, 4), ("gap before press", 7, 3),
          ("bounces before release", 10, 4), ("hold length", 14, 3), ("widest rejected pulse", 17, 3),
          ("noise burst size", 20, 3), ("press x release bounce", 23, 16)]
hits = {}
unreachable = {18} if int(sys.argv[1]) < 4 else set()   # no middle width when N is 3
for name in sys.argv[2:]:
    for line in open(name):
        ch, b, n = line.split()
        key = (ch, int(b[3:]))
        hits[key] = hits.get(key, 0) + int(n)
total = covered = 0
for ch in sorted({k[0] for k in hits}):
    print(ch)
    for label, first, count in GROUPS:
        bins = [i for i in range(first, first + count) if i not in unreachable]
        holes = [i for i in bins if not hits.get((ch, i), 0)]
        got = len(bins) - len(holes)
        print(f"  {label:24} {got:2}/{len(bins):<2} {'missing bins ' + str(holes) if holes else ''}")
        total += len(bins)
        covered += got
print(f"functional coverage: {covered}/{total}")
sys.exit(0 if total and covered == total else 1)
