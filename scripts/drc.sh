#!/bin/bash
# DRC check. Usage: scripts/drc.sh [gds] [topcell] [tag]
# DENSITY=1 adds the density rules (for the filled chip); default is without them.
# Exit 1 if any violation. Summary in drc/<tag>/summary.txt
set -o pipefail
source sim/env.sh
GDS=${1:-layout/bgr.gds}; TOP=${2:-bgr}; TAG=${3:-latest}
RD=drc/$TAG; rm -rf "$RD"; mkdir -p "$RD"
python3 $PDK_ROOT/$PDK/libs.tech/klayout/tech/drc/run_drc.py --path="$GDS" --topcell="$TOP" --run_dir="$RD" --mp=4 ${DENSITY:+--density_thr=4} $([ -z "$DENSITY" ] && echo --no_density) > "$RD/run.log" 2>&1
python3 scripts/drc_summary.py "$RD" | tee "$RD/summary.txt"
