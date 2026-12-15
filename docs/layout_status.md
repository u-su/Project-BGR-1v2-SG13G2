# Layout

Files: `layout/bgr.gds` (core, top cell `bgr`), `layout/bgr_top.gds` (chip, top cell `bgr_top`). All shapes drawn in the KLayout editor. Coordinates in um, on the 5 nm grid. Picture of the core: `docs/img/layout_core.png`; chip: `docs/img/chip_top.png`, `chip_pins.png`, `chip_pins_core.png`, `chip_core_route.png`; filled chip: `chip_filled.png`, `chip_filled_core.png`.

## Core floorplan

The core is 128.2 x 107.8 um (x -16.2 to 112, y 0 to 107.8). The VREF capacitor is a strip along the left edge. Four columns follow: A (mirror, MIM, PNP), B (amplifier over the resistor array), C (start-up, resistor array) and D (buffer and enable). No block sits on top of another.

| Block | Devices | Placement (instance origin; ring extent) |
|---|---|---|
| PMOS mirror | `pmosHV` 2/6 um r90, 8 x 2 array | origin (28.73, 76.49); n-well `guard_ring` x 0 to 31.3, y 74.04 to 99.84 |
| Input pair | `pmosHV` 4/4 um r90, 5 x 2 array | origin (62.01, 86.7); n-well ring x 35.3 to 63.76, y 84.6 to 100.8 |
| NMOS block (amplifier mirror and gain stage, start-up sense) | `nmosHV` 2/6 um r90, 8 x 2 array | origin (61.81, 61.0); p-substrate ring x 35.3 to 63.76, y 59.97 to 79.0 |
| Start-up pull-up MS2 | `pmosHV` 0.35/10 um, 1 x 8 array | origin (69.41, 85.49); n-well ring x 67.76 to 81.66, y 83.64 to 99.84 |
| Start-up switch MS1 | `nmosHV` 0.5/1 um | (73.87, 75.04); p-substrate ring x 71.18 to 78.24, y 72.26 to 78.32 |
| Compensation capacitor XCC | `cmim` 30 x 30 um | (0.6, 24.66) |
| PNP array | `pnpMPA` 1 x 2 um, 4 x 3, pitch 6.3 x 6.82 um | origin (6.2, 3.21); extent x 3.25 to 28.05, y 0 to 20.06; each cell has its own p+ collector ring |
| Resistor array | `rppd` 1 x 40 um, 20 units r90, column vector (0, 2.7) | origin (78.48, 1.48); p-substrate ring x 35.27 to 81.69, y 0 to 55.29 |
| VREF capacitor XCV | `cmim` 13 x 100 um | (-15.6, 3.4); Metal5 plate x -16.2 to -2.0, y 2.8 to 104.0, left of column A, nothing under it |
| Buffer and enable, NMOS | see below | p-tap ring x 84.97 to 110.43, y 0 to 62.33 |
| Buffer and enable, PMOS | see below | n-well ring x 84.65 to 110.75, y 63.65 to 107.84 |

Device order in the arrays (D = dummy):

| Array | Order |
|---|---|
| PMOS mirror, row A (bottom), left to right | D, MP6, MP1, MP2, MP3, MP7, MP6, D |
| PMOS mirror, row B (top) | MPS, MP6, MP7, MP3, MP2, MP1, MP6, D |
| Input pair, row 1 / row 2 | A B B A D / D B A A B (A = MP4, B = MP5) |
| NMOS block, row 1 / row 2 | D, MN2A-C, MN1C-A, D / D, MN3A-C, MND, MNS, MNS, D |
| PNP array | Q1 in the centre of the left 3 x 3, Q2 around it; Q3 in the fourth column between two dummies |
| Resistor array | R1 and R2 units interdigitated, a dummy at each end |

## Buffer and enable column

| Devices | Placement |
|---|---|
| XMBC (MOS capacitor) | `nmosHV` 30/10 um ng 3 r90, 2 x 1 array (six 10/10 um fingers), extent x 86.58 to 109.02, y 1.33 to 33.31 |
| XMBF | `nmosHV` 20/0.5 um ng 4 at (98.9, 36.0) |
| XMBS | `nmosHV` 10/0.5 um r90 at (102.72, 43.0) |
| XMES, XMEO, XMBE1, XMBE2 | `nmosHV` 1/0.5 um, 1 x 4 at (86.6, 38.0), pitch 2, gates on one GatPoly bar (ENB) |
| XMEIN, XMEJN | `nmosHV` 1/1 um at (94.6, 38.0) and (107.3, 38.0) |
| XMEF (EN filter) | `nmosHV` 0.35/10 um r90 at (105.3, 42.0) |
| XMBN x 4, XMBT | `nmosHV` 2/6 um r90, 5 x 1 at (103.96, 46.5), gates bridged in GatPoly |
| XMBA, XMBB | `nmosHV` 4/4 um r90, 4 x 1 at (107.72, 56.0), order A B B A |
| XMBP (two units), XMBL1, XMBL2 | `pmosHV` 2/6 um r90 at (89.76, 66.0) and 3 x 1 at (99.48, 66.0) |
| XMEG, XMEIP, XMEJP | `pmosHV` 2/0.5 um at (101.5, 67.5); 1/1 um at (104.5, 67.5) and (107.4, 67.5) |
| EN pull-up XMEU1-4 | `pmosHV` 0.35/10 um, 4 devices from (88.0, 76.0), wired in series |
| XMEC (EN filter capacitor) | `pmosHV` 20/10 um ng 2 at (87.3, 85.0) |

## Wiring and pins

- Metal2 horizontal, Metal3 vertical; Metal4 for long crossings. The PMOS mirror's drain buses run on Metal2 between its rows; the amplifier's D1 and O1 buses on Metal2 at y 92.2 and 93.1, with Metal3 risers.
- Column D joins the core through a 3.4 um channel with four Metal3 tracks: VG x 82.4, O1 83.0, VREF 83.6, SU 84.2. VREF reaches the buffer on Metal4 at y 58.6, O1 on Metal4 at y 57.0.
- XCC: TopMetal1 top plate to VSS, Metal5 bottom plate to O1 (Metal4/Via4).
- XCV: Metal5 bottom plate to VSS through a Metal5 wire (-2.6, 19.375)-(5.31, 19.995) onto the VSS via stack of XCC at (5.0, 19.685); TopMetal1 top plate to VREF through a TopMetal1 strap (-6.6, 57.6)-(3.0, 59.6), TopVia1 onto a Metal5 island at (2.0, 58.6) and Via4 onto the VREF Metal4 track, which runs at y 58.6 from x 1.7 through the free strip between the mirror and XCC to the buffer.
- EN: pin stub on Metal2 at y 67.07 (x 109.2 to 112), Metal3 riser at x 109.4 to the XMEF input; the filtered node ENF feeds the pull-up, XMEIN and XMEIP; ENI (second inverter) drives XMEG.
- VDD: Metal1 bar along the top; VSS: Metal1 bar along the bottom, joined to the resistor and column D rings.

| Pin | Layer | Position |
|---|---|---|
| VDD | Metal1.text | (40.0, 107.34) |
| VSS | Metal1.text | (20.0, 0.35) |
| VREF | Metal2.text | (20.0, 86.69) |
| VBUF | Metal2.text | (111.6, 35.15) |
| EN | Metal2.text | (111.6, 67.07) |

## Chip `bgr_top`

Pad ring 600 x 600 um (x and y 0 to 600) with three pad slots a side; die (seal-ring boundary) 870 x 870 um, x and y -135 to 735. IO cells from the `sg13g2_io` library; bondpads, seal ring and fill blockage are SG13_dev PCells. Schematic `xschem/bgr_top.sch`.

| Instance | Cell | Origin, rotation |
|---|---|---|
| Core | `bgr` | (252.1, 246.1), 0; extent x 235.9 to 364.1, y 246.1 to 353.9, centred in the pad ring |
| Corners | `sg13g2_Corner` | (0, 0) 0; (600, 0) 90; (600, 600) 180; (0, 600) 270 |
| IOVDD, VSSA, VSSA sense (bottom) | IOPadIOVdd, IOPadAnalog, IOPadAnalog | (180, 0) 0, (260, 0) 0, (340, 0) 0 |
| VDDA, IOVSS, EN (top) | IOPadAnalog, IOPadIOVss, IOPadAnalog | (260, 600) 180, (340, 600) 180, (420, 600) 180 |
| VSSA guard, VREF, IOVSS (left) | IOPadAnalog, IOPadAnalog, IOPadIOVss | (0, 260) 270, (0, 340) 270, (0, 420) 270 |
| VDD, VBUF, VSS (right) | IOPadVdd, IOPadAnalog, IOPadVss | (600, 180) 90, (600, 260) 90, (600, 340) 90 |
| Bondpads | `bondpad`, square 70 um, TopMetal1 to TopMetal2 | centres: bottom (220, -39), (300, -39), (380, -39); top (220, 639), (300, 639), (380, 639); left (-39, 220), (-39, 300), (-39, 380); right (639, 220), (639, 300), (639, 380) |
| Bondpad straps | TopMetal1 and TopMetal2 boxes, 70 x 4 um | between each bondpad and its IO cell's pad stub |
| Seal ring | `sealring`, 820 x 820 um | origin (-135, -135) |
| Fill blockage | `NoFillerStack`, 139 x 119 um | origin (230.9, 240.5): the core plus 5 um |

| Route (top cell) | Shapes |
|---|---|
| VDDA | 4 Via1 at the left end of the core VDD bar, y 353.345 to 353.535; Metal2, 2 um: (252.45, 353.29)-(254.45, 388.5), (226.2, 386.5)-(254.45, 388.5), (226.2, 386.5)-(228.2, 421) |
| VSSA | 4 Via1 on the core VSS bar at y 246.155 to 246.345; Metal2, 2 um: (308, 179)-(310, 246.4) |
| VSSA guard | 4 Via1 at the left end of the core VSS bar, y 246.38 to 246.57; Metal2, 2 um, from the pad below VREF: (179, 212)-(257.55, 214), (255.55, 212)-(257.55, 246.7) |
| VSSA sense | 4 Via1 at the right end of the core VSS bar, y 246.155 to 246.345; Metal2, 2 um, sharing no route metal with VSSA: (366.5, 179)-(368.5, 214), (360.5, 212)-(368.5, 214), (360.5, 212)-(362.5, 246.4) |
| VREF | TopMetal1 strap, 2 um, from the XCV top plate out of the left edge: (221, 303.7)-(238.7, 305.7); stack at (222, 304.7): TopVia1 0.42, Metal5 0.62, Via4, Metal4 0.62, Via3; Metal3, 2 um, straight to the left-centre pad: (179.71, 303.7)-(223, 305.7) |
| VBUF | Metal2, 1 um: (362.9, 280.75)-(392, 281.75), (391, 280.75)-(392, 291), (391, 290)-(421, 291) |
| EN | Metal2, 1 um: (362.9, 312.67)-(381, 313.67), (380, 312.67)-(381, 421) |
| Pad labels | Metal2.text on the IO cells' pad pins: IOVDD (220, 1.5), VSSA (300, 1.5), (380, 1.5) and (1.5, 220), VDDA (220, 598.5), IOVSS (300, 598.5) and (1.5, 380), VREF (1.5, 300), EN (380, 598.5), VDD (598.5, 220), VBUF (598.5, 300), VSS (598.5, 380) |

The bondpads sit 4 um outside the IO cells' pad stubs and are joined by the straps: 7 um metal exit (Pad.fR) and 12.1 um from the pad opening to the IO cell Activ (Pad.d1R); seal ring to pad opening 26.7 um.

## Checks

| Check | Result |
|---|---|
| DRC, PDK deck, all rules including recommended: core, chip, filled chip with density | 0, 0, 0 |
| Antenna, PDK deck and per-step check: core, chip | 0, 0 |
| Fill density (`make fill`) | Activ 47.4 %, GatPoly 16.7 %, Metal1 49.2 %, Metal2 41.7 %, Metal3-5 51.8 to 52.2 %, TopMetal1 50.6 %, TopMetal2 49.3 % |
| Core LVS (`scripts/lvs.sh`, strict ports, `--combine_devices`) | match, 82 devices |
| Chip LVS (`scripts/lvs_chip.sh`), unfilled and filled | match: core devices, pins VDDA, VREF, VBUF, EN, IOVDD, VDD and the joined grounds |
| Metal connectivity (`scripts/lvs_top.sh`) | pass, probed at the bondpads; 10 pad nets, 45 pairs distinct; seal ring on no pad net |
| Extraction (`scripts/pex.sh`) | XCV 1.98 pF from VREF to VSS; XCC 1.36 pF from O1 to VSS |

Chip LVS (`scripts/lvs_chip.lvs`) reduces the IO cells to their wiring on both sides. Their devices and subcircuits are removed and the rest is flattened, so the comparison covers the pad, core-side and rail wiring. Two steps act on the check side only, both in memory. First, the corner cells' Activ is cleared before extraction. The PDK deck finds `pnpMPA` emitters inside holes of closed p+ tap rings, and the IO guard ring (closed by the corners) would otherwise make the whole core one PNP. Second, VSS, IOVSS and VSSA are joined in the schematic, as the substrate joins them in the extraction.
