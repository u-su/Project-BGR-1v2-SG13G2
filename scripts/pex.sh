#!/bin/bash
# Post-layout extraction with kpex (2.5D engine) of layout/bgr.gds. MODE=RC (default) or CC, OUT=<netlist>,
# REDUCE=ticer TAU=<s> for a TICER-reduced RC netlist (TAG names the run folder).
source sim/env.sh
bash scripts/lvs_netlist.sh
mkdir -p pex
kpex extract --pdk ihp-sg13g2 --gds layout/bgr.gds --schematic netlist/bgr.spice --cell bgr \
  --2.5D --mode ${MODE:-RC} ${REDUCE:+--reduce $REDUCE --reduce-tau ${TAU:-0.1p}} --out-dir pex/run${MODE:+_$MODE}${TAG:+_$TAG} --out-netlist ${OUT:-pex/bgr_pex.spice} > pex/kpex${MODE:+_$MODE}${TAG:+_$TAG}.log 2>&1
echo "exit $?"; tail -5 pex/kpex${MODE:+_$MODE}${TAG:+_$TAG}.log
