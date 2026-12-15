# Chip-level connectivity check of layout/bgr_top.gds (metal and via layers only,
# flattened through the bondpads, IO cells, seal ring and core). Probes the bondpads and the core pins and
# checks that each pad reaches exactly the intended core pin and no other pad.
# Usage: klayout -zz -rd gds=layout/bgr_top.gds -r scripts/top_connect.py
import pya, sys, itertools
ly = pya.Layout(); ly.read(gds); top = ly.top_cell()
l2n = pya.LayoutToNetlist(pya.RecursiveShapeIterator(ly, top, []))
stack = [("Metal1", 8), ("Via1", 19), ("Metal2", 10), ("Via2", 29), ("Metal3", 30), ("Via3", 49), ("Metal4", 50),
         ("Via4", 66), ("Metal5", 67), ("TopVia1", 125), ("TopMetal1", 126), ("TopVia2", 133), ("TopMetal2", 134)]
L = {n: l2n.make_layer(ly.layer(g, 0), n) for n, g in stack}
for n in L: l2n.connect(L[n])
for (a, _), (b, _) in zip(stack, stack[1:]): l2n.connect(L[a], L[b])
l2n.extract_netlist()
ox, oy = 252.1, 246.1   # bgr instance origin
probes = {  # name: (layer, x, y); pads probed at the centre of each bondpad (TopMetal2)
  "pad VREF": ("TopMetal2", -39, 300), "pad VSSA": ("TopMetal2", 300, -39), "pad VDDA": ("TopMetal2", 220, 639),
  "pad IOVSS top": ("TopMetal2", 300, 639), "pad EN": ("TopMetal2", 380, 639), "pad IOVSS left": ("TopMetal2", -39, 380),
  "pad VSSA guard": ("TopMetal2", -39, 220), "pad VSSA sense": ("TopMetal2", 380, -39),
  "pad IOVDD": ("TopMetal2", 220, -39), "pad VDD (ring)": ("TopMetal2", 639, 220), "pad VSS (ring)": ("TopMetal2", 639, 380),
  "pad VBUF": ("TopMetal2", 639, 300), "seal ring": ("Metal1", -100.7, 260),
  "core VDD": ("Metal1", ox + 40, oy + 107.34), "core VSS": ("Metal1", ox + 20, oy + 0.35), "core VREF": ("Metal2", ox + 20, oy + 86.69),
  "core VBUF": ("Metal2", ox + 111.6, oy + 35.15), "core EN": ("Metal2", ox + 111.6, oy + 67.07)}
net = {}
for k, (l, x, y) in probes.items():
    n = l2n.probe_net(L[l], pya.DPoint(x, y))
    net[k] = (n.circuit().name, n.cluster_id) if n else None   # cluster ids are per circuit
    print("%-16s %-9s (%7.2f, %7.2f) -> net %s" % (k, l, x, y, net[k]))
expect_same = [("pad VREF", "core VREF"), ("pad VDDA", "core VDD"), ("pad VSSA", "core VSS"), ("pad VBUF", "core VBUF"),
               ("pad EN", "core EN"), ("pad IOVSS top", "pad IOVSS left"),
               ("pad VSSA guard", "core VSS"), ("pad VSSA sense", "core VSS")]
groups = [{"pad VREF", "core VREF"}, {"pad VDDA", "core VDD"}, {"pad VSSA", "pad VSSA guard", "pad VSSA sense", "core VSS"}, {"pad VBUF", "core VBUF"},
          {"pad EN", "core EN"}, {"pad IOVSS top", "pad IOVSS left"},
          {"pad IOVDD"}, {"pad VDD (ring)"}, {"pad VSS (ring)"}, {"seal ring"}]
bad = 0
for a, b in expect_same:
    ok = net[a] is not None and net[a] == net[b]; bad += not ok
    print("%-4s %s = %s" % ("ok" if ok else "FAIL", a, b))
for g1, g2 in itertools.combinations(groups, 2):
    a, b = sorted(g1)[0], sorted(g2)[0]
    ok = net[a] != net[b]; bad += not ok
    if not ok: print("FAIL short: %s - %s" % (a, b))
print("pairs of distinct pad nets checked:", len(list(itertools.combinations(groups, 2))), " failures:", bad)
sys.exit(1 if bad else 0)
