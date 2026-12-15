#!/bin/bash
# Derive a loop-broken copy of bgr for loop-gain simulation (sim only): the gate of the gain stage
# (XMN3A/B/C, net O1) is moved to G3, fed from O1 through 1 TH and from INJ through 1 TF.
sed -e 's/^.subckt bgr VDD VSS VREF VBUF EN$/.subckt bgr_stb VDD VSS VREF VBUF EN INJ/' \
    -e 's/^\(XMN3[ABC] [^ ]*\) O1 /\1 G3 /' \
    -e 's/^.ends bgr$/LB O1 G3 1T\nCB G3 INJ 1T\n.ends bgr_stb/' netlist/bgr.spice > sim/tb/bgr_stb.spice
grep -c " G3 " sim/tb/bgr_stb.spice > /dev/null
