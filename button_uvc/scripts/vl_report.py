#!/usr/bin/env python3
"""Summarize Verilator coverage.dat files: vl_report.py FILTER file.dat..."""
import re
import sys
want = sys.argv[1]
points = {}
for name in sys.argv[2:]:
    for line in open(name, errors="replace"):
        m = re.match(r"C '(.*)' (\d+)", line)
        if not m:
            continue
        keys = dict(kv.split("\x02", 1) for kv in m.group(1).split("\x01") if "\x02" in kv)
        if want not in keys.get("f", ""):
            continue
        points[m.group(1)] = points.get(m.group(1), 0) + int(m.group(2))
kinds = {}
for key, count in points.items():
    page = re.search("page\x02(v_[a-z]+)", key)
    kind = page.group(1)[2:] if page else "other"
    hit, tot = kinds.get(kind, (0, 0))
    kinds[kind] = (hit + (count > 0), tot + 1)
    if count == 0:
        f = dict(kv.split("\x02", 1) for kv in key.split("\x01") if "\x02" in kv)
        print(f"  not covered: {kind} line {f.get('l')} {f.get('o', '')} {f.get('h', '')}")
for kind, (hit, tot) in sorted(kinds.items()):
    print(f"{kind}: {hit}/{tot}")
sys.exit(0 if kinds else 1)
