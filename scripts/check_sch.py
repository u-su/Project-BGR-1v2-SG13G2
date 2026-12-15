#!/usr/bin/env python3
"""Compare the bgr subcircuit netlisted by Xschem with netlist/bgr.spice:
same devices, models, terminal nets and parameters. Exit 1 on any mismatch."""
import sys, re
def devices(text, sub="bgr"):
    m = re.search(r"^\.subckt\s+%s\b(.*?)^\.ends" % sub, text, re.S | re.M | re.I)
    if not m: sys.exit("no .subckt %s" % sub)
    lines = []
    for ln in m.group(1).replace("\n+", " ").splitlines():
        ln = re.sub(r"\{([^}]*)\}", lambda m: "{" + m.group(1).replace(" ", "") + "}", ln.strip())
        if ln and not ln.startswith(("*", ".")): lines.append(ln)
    hdr = m.group(0).splitlines()[0].split()[2:]
    d = {}
    for ln in lines:
        t = ln.split(); name = t[0].upper()
        nets = [x.upper() for x in t[1:] if "=" not in x]
        model = nets.pop()
        prm = {}
        for x in t[1:]:
            if "=" in x:
                k, v = x.split("=", 1); prm[k.lower()] = v.lower()
        d[name] = (model.lower(), nets, prm)
    return [h.upper() for h in hdr], d
def num(v):
    s = {"f":1e-15,"p":1e-12,"n":1e-9,"u":1e-6,"m":1e-3,"k":1e3,"meg":1e6}
    m = re.match(r"^([-+0-9.e]+)(meg|[fpnumk])?$", v)
    return float(m.group(1)) * s.get(m.group(2) or "", 1) if m else v
ref_ports, ref = devices(open("netlist/bgr.spice").read())
sch_ports, sch = devices(open(sys.argv[1]).read())
bad = 0
if set(ref_ports) != set(sch_ports): print("ports differ", ref_ports, sch_ports); bad += 1
for n in sorted(set(ref) | set(sch)):
    if n not in sch: print("missing in schematic:", n); bad += 1; continue
    if n not in ref: print("extra in schematic:", n); bad += 1; continue
    (m1, n1, p1), (m2, n2, p2) = ref[n], sch[n]
    if m1 != m2: print(n, "model", m1, m2); bad += 1
    if n1 != n2: print(n, "nets", n1, n2); bad += 1
    for k in ("w", "l", "m", "ng", "b"):
        if k in p1 and k in p2 and num(p1[k]) != num(p2[k]): print(n, k, p1[k], p2[k]); bad += 1
    if m1 == "pnpmpa":
        if p2.get("a") not in ("{1u*2u}", "2p", "2e-12"): print(n, "area", p2.get("a")); bad += 1
print("devices compared:", len(ref), "mismatches:", bad)
sys.exit(1 if bad else 0)
