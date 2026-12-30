#!/bin/sh
# Assertions and code coverage in Verilator, replaying the Icarus runs.
# usage: sva.sh <rtl file> <STABLE> [extra verilator flags]
set -e
RTL=$1; N=$2; shift 2
V=${VERILATOR:-verilator}
mkdir -p build/sva
common="--cc --exe --build --timing -Wno-fatal -DSTABLE=$N --top-module replay $*"
$V $common --assert --coverage-user -DBTN_SVA --Mdir build/obj_sva sva/btn_sva.sv $RTL example/sva/replay.sv $PWD/example/sva/main.cpp > build/sva/build_sva.log 2>&1 || { cat build/sva/build_sva.log; exit 1; }
$V $common --coverage-line --coverage-toggle --Mdir build/obj_cc $RTL example/sva/replay.sv $PWD/example/sva/main.cpp > build/sva/build_cc.log 2>&1 || { cat build/sva/build_cc.log; exit 1; }
status=0
for stim in build/*.stim; do
  t=$(basename $stim .stim)
  for kind in sva cc; do
    if (cd build/sva && ../obj_$kind/Vreplay +STIM=../$t.stim +verilator+error+limit+1000 > $t.$kind.log 2>&1); then :; else status=1; fi
    [ -f build/sva/coverage.dat ] && mv build/sva/coverage.dat build/sva/$t.$kind.dat
    grep -q ' 0 output mismatches' build/sva/$t.$kind.log || status=1
    grep -q 'Assertion failed' build/sva/$t.$kind.log && status=1
  done
  echo "$t: $(grep -h REPLAY build/sva/$t.sva.log) $(grep -c 'Assertion failed' build/sva/$t.sva.log || true) assertion failures"
done
echo "--- assertion covers"; python3 scripts/vl_report.py btn_sva build/sva/*.sva.dat
echo "--- code coverage of the design"; python3 scripts/vl_report.py debouncer build/sva/*.cc.dat
[ $status = 0 ] && echo "SVA: PASS" || { echo "SVA: FAIL"; exit 1; }
