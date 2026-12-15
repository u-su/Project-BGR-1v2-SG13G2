#!/usr/bin/env python3
"""Loop-broken copy of a bgr netlist for the buffer loop gain (sim only): the buffer's inverting
input (gates of XMBB, net VBUF) moves to BG, fed from VBUF through 1 TH and from INJ through 1 TF.
Works on the schematic netlist (XMBB) and on a kpex netlist, where XMBB is the 4/4 um HV NMOS pair
with a gate on a VBUF sub-node (VBUF.P0.GatPoly); LBB then joins BG to the first such gate node.
Usage: mk_stb_buf.py in.spice out.spice"""
import re, sys
lines = open(sys.argv[1]).read().replace("\n+", " ").splitlines()
out, hit, g0 = [], 0, None
for ln in lines:
    t = ln.split()
    if t and re.match(r"(?i)\.subckt bgr ", ln):
        ln = re.sub(r"(?i)\.subckt bgr ", ".subckt bgrb ", ln) + " INJ"
    elif t and t[0][0] in "XM" and "sg13_hv_nmos" in ln and len(t) > 3 and t[2].split(".")[0] == "VBUF" and \
         (t[0] == "XMBB" or re.search(r"(?i)\bl=(4u|4e-06)", ln)):
        g0 = g0 or t[2]; t[2] = "BG"; ln = " ".join(t); hit += 1
    elif t and re.match(r"(?i)\.ends", ln):
        out += ["LBB %s BG 1T" % g0, "CBB BG INJ 1T"]
    out.append(ln)
if hit < 1: sys.exit("no XMBB gate on VBUF found")
open(sys.argv[2], "w").write("\n".join(out) + "\n")
