#!/bin/bash
# LVS of layout/bgr.gds against the Xschem-derived netlist (PDK KLayout deck). Exit 1 unless the netlists match.
source sim/env.sh
GDS=${1:-layout/bgr.gds}; TOP=${2:-bgr}; TAG=${3:-full}; NET=${4:-netlist/bgr_lvs.spice}
bash scripts/lvs_netlist.sh
RD=lvs/$TAG; rm -rf "$RD"; mkdir -p "$RD"
python3 $PDK_ROOT/$PDK/libs.tech/klayout/tech/lvs/run_lvs.py --layout="$GDS" --netlist="$NET" \
  --topcell="$TOP" --run_dir="$RD" --disable_tap_extraction --top_lvl_pins --combine_devices > "$RD/run.log" 2>&1
grep -i "outcome\|congrat\|don't match" "$RD/run.log" | tail -3
grep -q "Netlists match" "$RD/run.log"   # exit status: 0 only if LVS matches
