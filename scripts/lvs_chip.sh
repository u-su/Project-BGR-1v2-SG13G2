#!/bin/bash
# Chip-level LVS of layout/bgr_top.gds (core, bondpads, sg13g2_io ring, seal ring) against
# netlist/bgr_top_lvs.spice (from xschem/bgr_top.sch). PDK deck plus scripts/lvs_chip.lvs, which
# reduces the IO cells to their wiring and joins the three grounds; see that file.
# Exit 1 unless the netlists match. Usage: scripts/lvs_chip.sh [gds] [tag]
source sim/env.sh
GDS=${1:-layout/bgr_top.gds}; TAG=${2:-chip}
bash scripts/top_netlist.sh > /dev/null
RD=lvs/$TAG; rm -rf "$RD"; mkdir -p "$RD"
python3 scripts/lvs_chip.py --layout="$GDS" --netlist=netlist/bgr_top_lvs.spice --topcell=bgr_top \
  --run_dir="$RD" --run_mode=deep --disable_tap_extraction --top_lvl_pins --combine_devices > "$RD/run.log" 2>&1
grep -h "lvs_chip: BGR_TOP" "$RD/run.log"
grep -i "outcome" "$RD/run.log" | tail -1
grep -q "Netlists match" "$RD/run.log"   # exit status: 0 only if LVS matches
