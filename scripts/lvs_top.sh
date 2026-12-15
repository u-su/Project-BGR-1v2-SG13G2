#!/bin/bash
# Metal-only connectivity check of layout/bgr_top.gds (scripts/top_connect.py): each bondpad
# reaches its core pin and no other pad, the seal ring touches nothing. It complements the chip
# LVS (scripts/lvs_chip.sh), which joins the grounds; here their metal is checked to stay apart.
set -o pipefail
source sim/env.sh
GDS=${1:-layout/bgr_top.gds}
bash scripts/top_netlist.sh > /dev/null
klayout -zz -rd gds="$GDS" -r scripts/top_connect.py 2>&1 | grep -v "^registered"
