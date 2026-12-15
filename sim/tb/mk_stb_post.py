#!/usr/bin/env python3
"""Loop-broken copy of the extracted netlist for post-layout loop gain (check-side only).
Breaks the loop at the gates of the gain stage MN3A/B/C (gate net O1), as sim/tb/mk_stb.sh does for the
schematic: their gate pins move to a new node G3, joined to O1 by LB (1 TH) and to INJ by CB (1 TF).
O1 is found from the MIM capacitor (cap_cmim, or kpex's extracted capacitances to the MIM layer node on VSS):
its other terminal. kpex splits a net into sub-nodes (\$60.P3.GatPoly); the base name before the first dot
identifies the net. The gain-stage devices are the 2/6 um HV NMOS with a gate on O1 (the enable switch XMEO
only has its drain on O1). Their gates move to G3; LB joins G3 to the first of their original gate nodes.
Usage: python3 sim/tb/mk_stb_post.py pex/bgr_pex.spice sim/tb/bgr_stb_post.spice"""
import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src).read().replace("\n+", " ").splitlines()
base = lambda n: n.split(".")[0]
o1 = None
for ln in lines:
    t = ln.split()
    if not t: continue
    if "cap_cmim" in ln:
        o1 = base([n for n in t[1:3] if base(n).upper() != "VSS"][0])
    elif t[0].startswith("C") and len(t) > 3 and any(n.endswith(".MIM") for n in t[1:3]):
        o1 = base([n for n in t[1:3] if not n.endswith(".MIM")][0])
    if o1: break
if not o1: sys.exit("no MIM capacitor found")
out, hit, gate0 = [], 0, None
for ln in lines:
    t = ln.split()
    if t and t[0][0] in "XM" and "sg13_hv_nmos" in ln and len(t) > 3 and base(t[2]) == o1 and \
       ("l=6u" in ln.lower() or "l=6e-06" in ln.lower()):
        gate0 = gate0 or t[2]; t[2] = "G3"; ln = " ".join(t); hit += 1
    if ln.lower().startswith(".subckt bgr "):
        ln = ln + " INJ"
        ln = ln.replace(".SUBCKT bgr ", ".SUBCKT bgr_stb ").replace(".subckt bgr ", ".subckt bgr_stb ")
    if ln.lower().startswith(".ends"):
        out += ["LB %s G3 1T" % gate0, "CB G3 INJ 1T", "VMO1 %s O1M 0" % gate0]
    out.append(ln)
if hit != 3: sys.exit("expected three MN3 devices on O1 (%s), found %d" % (o1, hit))
open(dst, "w").write("\n".join(out) + "\n")
print("O1 =", o1, "; MN3A/B/C gates -> G3, loop broken at", gate0)
