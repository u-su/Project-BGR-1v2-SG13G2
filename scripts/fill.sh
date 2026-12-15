#!/bin/bash
# Density fill (the one generated-layout step, see plan.md decision 7): runs the PDK fillers
# (Activ/GatPoly with a larger GatPoly tile, scripts/fill/; Metal1-5, TopMetal1-2 unchanged)
# on the hand-drawn chip and writes a separate file.
# layout/bgr_top.gds is only read; the fill goes to layout/bgr_top_filled.gds (the tapeout file).
# The NoFillerStack over the core (placed by hand) keeps fill out of the bandgap.
# Usage: scripts/fill.sh [in.gds] [out.gds]
set -o pipefail
source sim/env.sh
IN=${1:-layout/bgr_top.gds}; OUT=${2:-layout/bgr_top_filled.gds}
mkdir -p drc/fill
klayout -n sg13g2 -zz -r scripts/fill/filler.py \
  -rd output_file="$OUT" "$IN" > drc/fill/fill.log 2>&1 || { tail -20 drc/fill/fill.log; exit 1; }
grep -E "^Start|^Skip" drc/fill/fill.log
ls -l "$OUT"
