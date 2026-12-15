#!/bin/bash
# Check-side only: derive the LVS netlist from the simulation netlist.
# The PDK LVS reader takes primitives as M/Q/R/C elements, so drop the X prefix
# that the ngspice models need (XM.. -> M.., XQ.. -> Q.., XR.. -> R.., XC.. -> C..).
sed -E 's/^X([MQRC])/\1/' netlist/bgr.spice > netlist/bgr_lvs.spice
