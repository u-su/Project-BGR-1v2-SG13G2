#!/bin/bash
set -e
# Post-layout corners: DC (TC, VREF, IDD) on the RC netlist at all 45 corners, and start-up
# transients on the TICER-reduced RC netlist (pex/bgr_pex_red.spice, `make pex`) at five corners.
NET=pex/bgr_pex.spice TAG=p OUT=sim/results/corners_post.txt PAR=6 STSET=none bash sim/tb/run_corners.sh > sim/results/corners_post.log 2>&1
NET=pex/bgr_pex_red.spice TAG=pr OUT=sim/results/corners_post_startup_rc.txt PAR=5 \
  STSET="tt_typ_typ ss_wcs_wcs ff_bcs_bcs sf_typ_typ fs_typ_typ" bash sim/tb/run_corners.sh > sim/results/corners_post_startup_rc.log 2>&1
