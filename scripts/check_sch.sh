#!/bin/bash
# Netlist the schematic with Xschem, compare it with netlist/bgr.spice, then simulate it.
source sim/env.sh
mkdir -p sim/xschem
( cd xschem && xschem --rcfile xschemrc -q -x -n -s -o ../sim/xschem tb_bgr_temp.sch ) > sim/xschem/netlist.log 2>&1
python3 scripts/check_sch.py sim/xschem/tb_bgr_temp.spice || { cat sim/xschem/netlist.log | tail -5; exit 1; }
ngspice -b sim/xschem/tb_bgr_temp.spice 2>&1 | grep -E "TC_PPM|v25|i25|rror"
