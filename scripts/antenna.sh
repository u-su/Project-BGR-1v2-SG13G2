#!/bin/bash
# Antenna checks. The PDK DRC deck skips antenna rules unless asked: this runs them
# (--antenna_only) and the stricter per-process-step check scripts/antenna_steps.drc.
# Usage: scripts/antenna.sh [gds] [topcell] [tag]   -> drc/ant_<tag>/; exit 1 on any violation
set -o pipefail
source sim/env.sh
GDS=${1:-layout/bgr.gds}; TOP=${2:-bgr}; TAG=${3:-core}
case "$GDS" in /*) AGDS=$GDS;; *) AGDS=$PWD/$GDS;; esac
RD=drc/ant_$TAG; rm -rf "$RD"; mkdir -p "$RD"
python3 $PDK_ROOT/$PDK/libs.tech/klayout/tech/drc/run_drc.py --path="$GDS" --topcell="$TOP" --run_dir="$RD" \
  --antenna_only --mp=4 > "$RD/run.log" 2>&1
python3 scripts/drc_summary.py "$RD" | tee "$RD/summary.txt"; a=$?
klayout -b -rd in="$AGDS" -rd top="$TOP" -rd out="$PWD/$RD/steps.lyrdb" -r scripts/antenna_steps.drc > "$RD/steps.log" 2>&1
n=$(grep -c "<item>" "$RD/steps.lyrdb"); echo "per-step antenna violations: $n" | tee -a "$RD/summary.txt"
[ $a -eq 0 ] && [ "$n" -eq 0 ]
