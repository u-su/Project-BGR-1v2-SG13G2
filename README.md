# 1.2 V Bandgap Voltage Reference in IHP SG13G2

A 1.2 V bandgap voltage reference in the IHP SG13G2 130-nm BiCMOS open PDK. It runs from 3.3 V and has an output buffer (100 uA, 100 pF) and an enable input. The layout is hand-drawn in KLayout and sits in an `sg13g2_io` pad ring with bondpads and a seal ring. Built in IIC-OSIC-TOOLS with Xschem, ngspice, KLayout and kpex.

![Chip with pads named](docs/img/chip_pins.png)

## Results

Simulated, typical corner, 3.3 V, -40 to 125 C unless stated. Post-layout uses the kpex 2.5D RC extraction of the core.

| | Target | Pre-layout | Post-layout |
|---|---|---|---|
| VREF at 25 C | 1.20 V | 1.2031 V | 1.2029 V |
| VREF at 25 C, 45 corners | | 1.1984 to 1.2077 V | 1.1982 to 1.2074 V |
| Temperature coefficient (box) | below 20 ppm/C | 11.5 ppm/C | 11.7 ppm/C |
| Temperature coefficient, worst corner | below 30 ppm/C | 25.9 ppm/C | 26.2 ppm/C |
| Supply current, core / with buffer | below 20 uA (core) | 17.6 / 55.9 uA (43.1 to 71.5 over corners) | 55.7 uA (43.0 to 71.2) |
| Supply current, EN low | | 1.3 uA | 1.3 uA |
| Line regulation, 2.7 to 3.6 V | below 0.05 %/V | 0.013 %/V | 0.013 %/V |
| PSRR at DC / 100 kHz | above 70 dB at DC | 78 / 43 dB | 78 / 43 dB |
| PSRR at the pins, 1 kHz / 100 kHz (chip level): VREF with 10 nF on the pin / VBUF | | 98 / 104 dB; 55 / 52 dB | 98 / 104 dB; 55 / 48 dB |
| Supply step 3.3 to 3.6 V in 100 ns: peak VREF error | | 4.3 mV | 4.9 mV |
| Loop phase margin, -40 to 125 C | above 60 deg | 65.4 to 66.9 deg | 64.4 to 65.9 deg |
| Start-up, 10 us and 1 ms ramps | every corner | 270 of 270 | 30 of 30 (5 corners, with wire resistance) |
| VREF spread, device mismatch (Monte Carlo) | | sigma 9.9 mV, 3 sigma 2.5 % | sigma 9.7 mV, 3 sigma 2.4 % |
| Temperature coefficient with mismatch, 95th percentile / max | | 22.5 / 28.4 ppm/C (none above 30) | 20.5 / 25.3 ppm/C (none above 30) |
| Output noise, 0.1 to 10 Hz | | 121 uV rms | 121 uV rms |
| Buffer offset VBUF - VREF: systematic / mismatch sigma | | 0.42 / 1.8 mV | 0.43 / 1.9 mV |
| Buffer load regulation, 0 to 100 uA | | 0.20 mV | 0.48 mV |
| Buffer phase margin, 0 to 100 uA, 10 to 100 pF | above 60 deg | 67.8 deg worst | 67.8 deg worst |
| 100 uA load step, 100 pF: dip / overshoot | | 46 / 50 mV | 47 / 51 mV |
| Buffer over 45 corners: offset / phase margin, worst | above 60 deg | 0.16 to 0.77 mV / 65.7 deg | 0.17 to 0.79 mV / 65.7 deg |
| VBUF start-up, 10 us and 1 ms ramps, 100 pF, EN on VDD | within 1.2 V +- 80 mV | 42 of 42 (7 corners) | 30 of 30 (5 corners) |
| Enable to VBUF at 1.19 V | | 11 us | 11 us |
| EN threshold, 5 MOS corners, -40 to 125 C | | 1.09 to 1.18 V | 1.09 to 1.18 V |
| VBUF error after an EN low of 10 / 100 ns | | 0 / 0.004 mV | 0.01 / 0.11 mV |
| Core area | | | 128.2 x 107.8 um (0.014 mm2) |
| Chip (seal ring) | | | 870 x 870 um (0.76 mm2), 12 bondpads, three a side |

Full tables: `sim/results/prelayout_summary.md`, `sim/results/postlayout_summary.md`, `sim/results/mc_summary.md`. Similar published and open-source cores: `docs/related_work.md`.

## Plots

![ngspice plot of VREF and VBUF against temperature](docs/img/ngspice_vref_temp.png)

ngspice DC temperature sweep of the extracted netlist at 3.3 V, typical corner: VREF moves 2.3 mV from -40 to 125 C, and VBUF follows it 0.4 mV higher.

In the plots below, solid blue is post-layout (extracted netlist) and dashed grey is pre-layout; typical corner, 3.3 V.

<p>
<img src="docs/img/plot_vref_temp.png" width="49%" alt="VREF against temperature">
<img src="docs/img/plot_line_regulation.png" width="49%" alt="VREF against supply voltage">
</p>
<p>
<img src="docs/img/plot_psrr.png" width="49%" alt="PSRR against frequency">
<img src="docs/img/plot_mc_mismatch.png" width="49%" alt="VREF over 300 mismatch runs">
</p>
<p>
<img src="docs/img/plot_loop_gain.png" width="49%" alt="Loop gain and phase at three temperatures">
<img src="docs/img/plot_supply_step.png" width="49%" alt="VREF after a supply step">
</p>

VREF over temperature and over the supply; PSRR at VREF with no capacitor on the pin; VREF over 300 mismatch runs; loop gain and phase at -40, 27 and 125 C; VREF after a 3.3 to 3.6 V supply step. The curves are the raw output of `make sim`, `make post` and `make stb` (`sim/tb/res_*.txt`) and of the post-layout mismatch run (`sim/results/mc_mismatch_tt_post.txt`).

## Circuit

![Schematic](docs/img/bgr_sch.png)

The core is a PNP pair with a 1:8 emitter ratio (`pnpMPA`) under a PMOS current mirror. A self-biased, PMOS-input error amplifier drives the mirror gate. Its input pair is 4/4 um x 4, and its NMOS mirror and gain stage are stacks of three 2/6 um devices; both are sized for mismatch. R1 = 2 and R2 = 16 `rppd` units. Compensation is a 30 x 30 um MIM capacitor, and the start-up senses a mirrored copy of the core current. The VREF buffer is an NMOS-input OTA with a PMOS mirror load and an NMOS source follower (VBUF). It has MOS-capacitor compensation and is biased from two core-mirror units. A 13 x 100 um MIM capacitor (2 pF) on VREF filters supply steps that couple in through the wiring. EN high runs the chip; the pin is pulled up inside. EN low pulls the mirror gate to VDD and holds the start-up, the error-amplifier output and the buffer low. EN passes through an RC filter (a 0.35/10 um series NMOS and a 20/10 um MOS capacitor) and two inverters. Every enable function therefore switches at one threshold, and EN lows shorter than about 100 ns are ignored. All devices are 3.3 V types. The netlist is `netlist/bgr.spice`; the schematic `xschem/bgr.sch` is checked against it device by device.

## Layout

![Core layout](docs/img/layout_core.png)

The core is a grid of blocks with routing channels between them: the PMOS mirror, the input pair over the NMOS block, and the start-up; the MIM capacitor and the PNP array; and the resistor array. A fourth column on the right holds the buffer and enable. Its MOS capacitor, buffer and switch NMOS share one p-tap ring, and the buffer PMOS and EN pull-up share an n-well ring. The PNP array is common-centroid, the mirror and resistors are interdigitated with dummies, and each group has its own guard ring. The VREF capacitor is a strip along the left edge. No block sits on top of another. The layout is drawn by hand in the KLayout editor. Block positions are in `docs/layout_status.md`.

![Filled chip](docs/img/chip_filled.png)

The chip with density fill, as checked by DRC with the density rules and by LVS. The PDK fillers write the fill to a separate file, `layout/bgr_top_filled.gds` (`make fill`). A blockage keeps fill out of the core, which sits at the centre of the pad ring (close-up: `docs/img/chip_filled_core.png`).

## Pins

| Pad | Cell | Net | Use |
|---|---|---|---|
| VDDA | IOPadAnalog | core VDD | 3.3 V supply of the bandgap |
| VSSA | IOPadAnalog | core VSS | Ground of the bandgap, carries the supply current |
| VSSA guard | IOPadAnalog | core VSS | Ground pad beside VREF: bond it to ground; return for a filter capacitor on VREF |
| VSSA sense | IOPadAnalog | core VSS | Ground sense with its own route to the core ground bar: measure VREF and VBUF against it, draw no current from it |
| VREF | IOPadAnalog | core VREF | 1.2 V output, unbuffered: output resistance 177 kOhm (`sim/tb/tb_zout.spice`). For a high-impedance input or measurement. With 10 nF to ground on the board, VREF PSRR is 98 dB at 1 kHz and 104 dB at 100 kHz; the loop is unchanged with up to 100 nF there |
| VBUF | IOPadAnalog | core VBUF | 1.2 V buffered output: 0 to 100 uA, up to 100 pF |
| EN | IOPadAnalog | core EN | Enable, high = on, threshold 1.1 to 1.2 V; pulled up inside (four 0.35/10 um PMOS in series), so it can be left open (the pad then sits at about 2.4 V, one threshold below VDD, behind the filter). Low: 1.3 uA, VBUF at 0 V; lows under 100 ns ignored |
| IOVDD | IOPadIOVdd | ring | 3.3 V, ESD rail |
| IOVSS (x2) | IOPadIOVss | ring | Ground, ESD rail |
| VDD | IOPadVdd | ring | 1.2 V ring core rail |
| VSS | IOPadVss | ring | Ground, ring core rail |

VSSA, IOVSS and VSS are separate metal nets that share the p-substrate; tie them together on the board. Power IOVDD with or before VDDA. Close-up of the core pins: `docs/img/chip_pins_core.png`.

## Verification

| Check | Command | Result |
|---|---|---|
| Schematic vs netlist | `make sim` | 82 of 82 devices match |
| Density fill | `make fill` | `layout/bgr_top_filled.gds`; Activ 47.4 %, GatPoly 16.7 %, Metal1-5 42 to 52 %, TopMetal1-2 49 to 51 % |
| DRC, PDK deck, all rules including recommended | `make drc` | 0 (core), 0 (chip), 0 (filled chip, with density) |
| Antenna, PDK deck and a per-process-step check (`scripts/antenna.sh`) | `make drc` | 0 (core), 0 (chip) |
| LVS, core | `make lvs` | match |
| LVS, chip (core, bondpads, IO ring wiring) | `make lvs` | match, unfilled and filled |
| Chip metal connectivity | `make lvs` | each bondpad reaches its core pin; 45 pad-net pairs distinct; seal ring isolated |
| Extraction | `make pex` | `pex/bgr_pex.spice` (RC), `pex/bgr_pex_cc.spice` (C only) |
| Post-layout | `make post`, `make post-corners` | table above |
| Monte Carlo, noise, loop gain | `make mc`, `make noise`, `make stb` | table above |
| Buffer and enable | `sim/tb/run_buf.sh [netlist] [tag]` | `sim/results/buf_pre.txt`, `buf_post.txt` |
| Buffer over 45 corners, with start-up | `sim/tb/run_buf_corners.sh` | `sim/results/buf_corners.txt`, `buf_corners_post.txt` |
| Chip level: pad cells and bond wires; DC, loop gain with 0 to 100 nF on VREF, power-up order, supply and load steps, PSRR at both pins | `make chip` | `sim/results/chip_pre.txt`, `chip_post.txt` |
| EN threshold, pull-up, glitches | `sim/tb/run_en.sh [netlist] [tag]` | `sim/results/en_pre.txt`, `en_post.txt` |

`make help` lists the targets; every target fails on a failed check. Build guide: `docs/README.md`. Bench tests for a packaged chip: `docs/test_plan.md`.

## Quick start

In an IIC-OSIC-TOOLS 2026.12 container (the PDK is selected by `sim/env.sh`, which every target loads):

```
cd /foss/designs
git clone https://github.com/u-su/Project-BGR-1v2-SG13G2.git
cd Project-BGR-1v2-SG13G2
make sim
make fill drc lvs
```

The repository uses SHA-256 object IDs: clone it with Git 2.29 or newer.

## Files

| Path | Content |
|---|---|
| `xschem/` | `bgr.sch` (core), `bgr_top.sch` (chip), testbench |
| `netlist/bgr.spice` | Core netlist, simulation form |
| `layout/` | `bgr.gds` (core, top cell `bgr`), `bgr_top.gds` (chip, top cell `bgr_top`); `make fill` writes `bgr_top_filled.gds` |
| `sim/tb/`, `sim/results/` | Testbenches, run scripts, result tables and corner files |
| `pex/` | Extracted netlists |
| `scripts/` | Checks and extraction; `fill/` runs the PDK fillers |
| `docs/` | Build guide, layout notes, bench test plan, related work, pictures |
| `plan.md` | Design plan, rules, specification and design decisions |
| `CITATION.cff` | How to cite |

## Licence

Apache-2.0, see `LICENSE`.
