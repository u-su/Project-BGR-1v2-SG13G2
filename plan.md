# Bandgap Reference in IHP SG13G2: Plan

A bandgap voltage reference in the IHP SG13G2 130-nm BiCMOS open PDK, built in IIC-OSIC-TOOLS. Schematic and simulation use Xschem and ngspice; the layout is drawn by hand in the KLayout editor. The schematics are `xschem/bgr.sch` and `xschem/bgr_top.sch`. The core layout `layout/bgr.gds` (128.2 x 107.8 um, with the VREF buffer and enable) is DRC clean and matches in LVS. So is the chip `layout/bgr_top.gds` (870 x 870 um die with seal ring, `sg13g2_io` ring, 12 bondpads). The filled chip `layout/bgr_top_filled.gds` is DRC clean with the density rules. Post-layout results (kpex RC): 1.2029 V, 11.7 ppm/C typical and 26.2 ppm/C worst of 45 corners, 55.7 uA with the buffer (core 17.6 uA), PSRR 78 dB. Start-up settles in all 30 corner cases tested, and the mismatch sigma is 9.7 mV (`sim/results/postlayout_summary.md`, `sim/results/mc_summary.md`). Layout notes: `docs/layout_status.md`.

## Scope

- One analogue cell: `bgr` (core, start-up, error amplifier, VREF buffer, enable), placed in a pad ring (`bgr_top`) built from `sg13g2_io` cells. No digital.
- Deliverables: schematic, testbenches, hand-drawn GDS, DRC and LVS clean, post-layout simulation, build guide.
- Folder: `/foss/designs/Project-BGR-1v2-SG13G2`.

## Specification

| | Target | Pre-layout result | Post-layout result |
|---|---|---|---|
| Output | 1.20 V | 1.203 V (1.198 to 1.208 V over corners) | 1.203 V (1.198 to 1.207 V over corners) |
| Supply | 3.3 V nominal, 2.7 V to 3.6 V, 3.3 V devices | | |
| Temperature | -40 C to 125 C | | |
| Temperature coefficient | Below 20 ppm/C typical, below 30 ppm/C every corner, untrimmed | 11.5 / 25.9 ppm/C | 11.7 / 26.2 ppm/C |
| Line regulation | Below 0.05 %/V | 0.013 %/V | 0.013 %/V |
| PSRR | Above 70 dB at DC | 78 dB | 78 dB |
| Supply current | Below 20 uA (core) | core 17.6 uA; with buffer 55.9 uA typical, 71.5 uA worst | with buffer 55.7 uA typical, 71.2 uA worst |
| Phase margin | Above 60 deg | 65.4 to 66.9 deg; buffer 65.7 deg worst over corners | 64.4 to 65.9 deg; buffer 65.7 deg worst over corners |
| Start-up | Correct operating point from 10 us and 1 ms supply ramps, every corner | 270 of 270 | 30 of 30 (5 corners, with wire resistance) |
| Spread (not a target) | | Mismatch: VREF sigma 9.9 mV, none above 30 ppm/C | Mismatch: VREF sigma 9.7 mV, none above 30 ppm/C |
| Noise, 0.1 to 10 Hz (not a target) | | 121 uV rms | 121 uV rms |
| Buffer | VBUF for 0 to 100 uA and up to 100 pF; enable input | offset 0.42 mV, load regulation 0.20 mV, 100 uA step 46 mV | offset 0.43 mV, load regulation 0.48 mV, 100 uA step 47 mV |
| Pads | Analogue pads for VDDA, VSSA (supply, guard beside VREF, sense), VREF, VBUF and EN; IO supply pads; corner cells | | 12 pads with 70 um bondpads, three a side, 4 corners, pad ring 600 x 600 um, die 870 x 870 um with seal ring |

## Architecture

- Two PNP branches, emitter ratio 1:8, `pnpMPA` 2 x 1 um units. Q1 in the centre of a 3 x 3 array, Q2 the eight around it. Output PNP Q3 in a fourth column with a dummy above and below.
- PMOS current mirror (unit W/L = 2/6 um, two rows of eight, interdigitated with dummies, shared gate) feeds Q1, R1 + Q2 and R2 + Q3, the amplifier tail and the start-up sense branch.
- Error amplifier: PMOS input pair (W/L = 4/4 um, four units each, cross-coupled rows with dummies), NMOS mirror load and NMOS gain stage as stacks of three series 2/6 um devices, the gain stage driving the diode-connected PMOS of the mirror. Self-biased: tail current from the same mirror. Compensation 30 x 30 um `cap_cmim` at the first-stage output.
- R1 = 2 and R2 = 16 identical `rppd` units (w = 1 um, l = 40 um), interdigitated with two dummies.
- Start-up senses a mirrored copy of the core current and pulls the mirror gate down until that current is near nominal.
- VREF buffer: NMOS-input OTA, PMOS mirror load, NMOS source follower, MOS-capacitor compensation, biased from two mirror units. VREF filter: 13 x 100 um `cap_cmim` (2 pF) from VREF to VSS.
- Enable: RC filter on the pad, pull-up of four series 0.35/10 um PMOS, two inverters; EN low turns the mirror off and holds the start-up, the amplifier output and the buffer low.

## PDK and tools (release 2026.12)

| Need | Available |
|---|---|
| PDK | `/foss/pdks/ihp-sg13g2` |
| Devices used | `pnpMPA`, `sg13_hv_nmos`, `sg13_hv_pmos`, `rppd`, `cap_cmim` (Xschem symbols in `sg13g2_pr`) |
| Models | ngspice corner libraries for MOS, HBT, resistors, capacitors. Statistical and mismatch libraries for Monte Carlo |
| Schematic, simulation | Xschem, ngspice |
| Layout | KLayout 0.30.14 with the SG13G2 technology and PCells |
| DRC, LVS | KLayout decks: `run_drc.py`, `run_lvs.py` |
| Parasitic extraction | `kpex` (klayout-pex 0.15.0), 2.5D engine (RC and coupling-capacitance netlists) |

LVS recognises every device used (with the X prefix stripped and `--combine_devices`); kpex extracts resistance and coupling capacitance and models the MIM as extracted capacitance.

## Design flow

| # | Step | Output |
|---|---|---|
| 0 | PDK survey and device characterisation | `sim/char/`: `pnpMPA` VBE(T), resistor TCs, MOS curves |
| 1 | Hand design: branch currents, resistor values, amplifier topology | Architecture above |
| 2 | Netlist, schematic and pre-layout simulation: temperature, line, start-up, loop stability, 45 corners, Monte Carlo, noise | `netlist/bgr.spice`, `xschem/bgr.sch`, `sim/results/prelayout_summary.md`, `mc_summary.md` |
| 3 | Floorplan: block positions, matching patterns, guard rings, routing layers | `docs/layout_status.md` |
| 4 | Core layout, block by block, each block DRC clean before the next | `layout/bgr.gds` |
| 5 | Core LVS and antenna check | `make lvs`, `make drc` |
| 6 | Extraction and post-layout simulation: every pre-layout testbench rerun on the extracted netlist | `pex/`, `sim/results/postlayout_summary.md` |
| 7 | Chip: `sg13g2_io` pad ring, bondpads, seal ring, fill blockage; density fill; chip DRC, LVS and connectivity | `layout/bgr_top.gds`, `xschem/bgr_top.sch` |
| 8 | Chip-level simulation with the pad cells and bond wires | `make chip`, `sim/results/chip_*.txt` |
| 9 | Documentation and bench test plan | `README.md`, `docs/` |

Layout order in the core: PNP array, resistor array, current mirror, amplifier input pair, rest of the amplifier, start-up, MIM capacitors, buffer and enable column, guard rings, top-level wiring, pins and labels.

## Layout rules for this cell

- PNP array: common centroid, unit device in the centre of the 3 x 3, output PNP with dummies.
- Resistors: identical unit segments, interdigitated, dummy segments at both ends, one orientation.
- Mirrors and input pair: interdigitated or common centroid, dummies at the ends, same orientation, same metal over each device.
- Guard rings: substrate ring around the NMOS groups and the resistor array, n-well ring around PMOS groups; each `pnpMPA` has its own collector ring.
- Wiring: matched branches get matched wires. No signal wires over matched devices. Wide supply and ground.
- No block on top of another: the MIM capacitors have their own areas, with no devices under them.
- Grid and layers follow the PDK rules. DRC after every block.

## Checks

| Check | Tool | Pass |
|---|---|---|
| Pre-layout simulation | ngspice | Targets in the table above |
| DRC | KLayout deck | 0 violations |
| LVS | KLayout deck | Netlists match |
| Post-layout simulation | ngspice on the extracted netlist | Reported next to pre-layout, per testbench |

Every check script returns an error on failure. Results files are kept in the repository.

## Repository layout

| Path | Contents |
|---|---|
| `xschem/` | `bgr.sch`, symbol, `bgr_top.sch`, testbench schematic |
| `sim/` | ngspice decks, result files |
| `netlist/` | `bgr.spice` (the simulation netlist) |
| `layout/` | `bgr.gds`, `bgr_top.gds` (hand-drawn, the source); `bgr_top_filled.gds` (generated by `make fill`, not kept in git) |
| `pex/` | Extracted netlists |
| `scripts/` | Checks and extraction |
| `docs/` | Guide (`README.md`), layout notes, test plan, related work, images |
| `Makefile` | `sim`, `corners`, `fill`, `drc`, `lvs`, `pex`, `post`, `post-corners`, `mc`, `noise`, `stb`, `chip`, `check` |

Conventions: British spelling, LF line endings (`.gitattributes`), Apache-2.0 licence.

## Design decisions

1. Supply 3.3 V with a 1.2 V output, 3.3 V devices throughout.
2. Two outputs on their own pads: VREF unbuffered, VBUF from a buffer for 100 uA and 100 pF; an enable pad.
3. Pads and ESD: pad ring from `sg13g2_io`.
4. Error amplifier sized for mismatch: input pair 4/4 um x 4, NMOS mirror and gain stage as stacks of three 2/6 um devices (same current density as the mirror units). Mismatch sigma of VREF 9.9 mV (0.82 %).
5. Chip-level LVS with the IO cells reduced to their wiring and the grounds joined (`scripts/lvs_chip.lvs`), plus a metal connectivity check that keeps the grounds apart.
6. Post-layout start-up transients on a TICER-reduced RC netlist.
7. Density fill by the PDK filler scripts, the one exception to hand-drawn layout. The fill goes to `layout/bgr_top_filled.gds`; `bgr_top.gds` stays hand-drawn. A hand-placed `NoFillerStack` keeps fill out of the core. GatPoly filler 5 x 1.7 um, to reach the 15 % GatPoly minimum (`scripts/fill/`).
8. EN input: RC filter (series 0.35/10 um NMOS with its gate at VDD, 20/10 um PMOS capacitor in two 10 um fingers) and two inverters, so every enable function switches at one threshold (1.09 to 1.18 V over corners and temperature) and lows under 100 ns are ignored.
9. VREF filter capacitor XCV, 2 pF MIM from VREF to VSS: limits the VREF swing after a supply step to 4.9 mV after layout. It is a strip beside the core, so that no block sits on top of another.
10. Buffer biased from two mirror units (XMBP m = 2): 100 uA load-step dip 46 mV.
