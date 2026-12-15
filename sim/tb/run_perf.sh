#!/bin/bash
# Typical-corner performance (tb_perf) on a chosen netlist. Usage: run_perf.sh <netlist> <tag>
NET=${1:-netlist/bgr.spice}; TAG=${2:-tt}
source sim/env.sh   # PDK and ngspice settings, also when run outside make
mkdir -p sim/tb/gen
sed -e "s#^.include netlist/bgr.spice#.include $NET#" -e "s#_tt.txt#_$TAG.txt#g" sim/tb/tb_perf.spice > sim/tb/gen/perf_$TAG.spice
out=$(ngspice -b sim/tb/gen/perf_$TAG.spice 2>&1 | grep -E "FINAL|line %|v33|idd33|psrr_(dc|1k|100k|min)")
echo "$out" | sed "s/^/[$TAG] /"
grep -q "FINAL tc=[0-9]" <<< "$out" || { echo "[$TAG] run_perf.sh: no result, the simulation failed" >&2; exit 1; }
