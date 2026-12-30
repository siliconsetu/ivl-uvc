#!/usr/bin/env python3
"""Plant one bug at a time in a copy of the design; every one must be caught."""
import os
import subprocess
import sys
SRC = "example/rtl/debouncer.sv"
BUGS = [
    ("accepts one sample early", "cnt == W'(STABLE - 1)", "cnt == W'(STABLE - 2)"),
    ("accepts after half the time", "cnt == W'(STABLE - 1)", "cnt == W'(STABLE / 2)"),
    ("bounce does not restart the count", "end else cnt <= '0;", "end"),
    ("one synchronizer flop", "s1 <= s0;", "s1 <= btn_in;"),
    ("first stage drops some samples", "s0 <= btn_in;", "s0 <= btn_in & s0 | btn_in & ~s1;"),
    ("never releases", "btn_out <= s1;", "btn_out <= s1 | btn_out;"),
    ("output high out of reset", "cnt <= '0; btn_out <= 1'b0; end", "cnt <= '0; btn_out <= 1'b1; end"),
    ("synchronizer not reset", "s0 <= 1'b0; s1 <= 1'b0;", "s0 <= s0; s1 <= s1;"),
]
cmd = sys.argv[1:]                     # iverilog command without the design
os.makedirs("build/mutants", exist_ok=True)
good = open(SRC).read()
survived = 0
for i, (name, old, new) in enumerate(BUGS):
    assert good.count(old) >= 1, f"pattern not found: {name}"
    rtl = f"build/mutants/m{i}.sv"
    open(rtl, "w").write(good.replace(old, new, 1))
    vvp = f"build/mutants/m{i}.vvp"
    subprocess.run(cmd + [rtl, "-o", vvp], check=True)
    caught = []
    for t in ["fields", "press", "bounce", "boundary", "noise", "random", "reset"]:
        try:
            out = subprocess.run(["vvp", vvp, f"+UVM_TESTNAME={t}_test"], capture_output=True, text=True, timeout=120).stdout
        except subprocess.TimeoutExpired:
            out = ""
        if "BUTTON: PASS" not in out:
            caught.append(t)
    survived += not caught
    print(f"{'caught  ' if caught else 'SURVIVED'} {name:36} {' '.join(caught)}")
print(f"mutants caught: {len(BUGS) - survived}/{len(BUGS)}")
sys.exit(1 if survived else 0)
