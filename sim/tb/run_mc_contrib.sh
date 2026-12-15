#!/bin/bash
# Which devices set the VREF spread: mismatch on one group at a time (tt, 100 samples each).
source sim/env.sh
for g in "pair:^XMP[45] " "nmirror:^XMN[12][ABC] " "pmirror:^XMP[1237] " "gain:^XMN3[ABC] " "res:^XR[12]_" "startup:^XM(S|NS|ND|PS)" "enable:^XME" "buffer:^XMB"; do
  n=${g%%:*}; re=${g#*:}
  KIND=mismatch MOS=tt N=100 PAR=8 MMSEL="$re" TAGX=_$n bash sim/tb/run_mc.sh > sim/results/mc_mismatch_tt_$n.log 2>&1
done
