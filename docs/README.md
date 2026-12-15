# Build guide

How this bandgap is designed, drawn and checked, and how to rerun every step.

## Environment

- IIC-OSIC-TOOLS container (release 2026.12), project folder `/foss/designs/Project-BGR-1v2-SG13G2`.
- The container defaults to another PDK. `sim/env.sh` selects `ihp-sg13g2`, sets `KLAYOUT_PATH` and single-threaded ngspice (`.spiceinit`). The scripts source it themselves, and the Makefile loads it into every shell it starts (`BASH_ENV`).
- Tools: Xschem, ngspice, KLayout 0.30.14 (PDK DRC and LVS decks), kpex 0.15.0.
- Memory: with about 8 GB in the container, run chip DRC and a parallel corner sweep one after the other. `make fill drc lvs` takes about 7 min.

## Flow

| Step | What | Command | Output |
|---|---|---|---|
| 1 | Netlist and pre-layout simulation | `make sim`, `make corners` | `sim/results/prelayout_summary.md`, `corners.txt` |
| 2 | Schematic, checked against the netlist (testbench `xschem/tb_bgr_temp.sch`, picture `docs/img/tb_bgr_temp.png`) | `bash scripts/check_sch.sh` | `xschem/bgr.sch` |
| 3 | Core layout, by hand in KLayout | GUI | `layout/bgr.gds` |
| 4 | Core DRC and LVS | `make drc`, `make lvs` | `drc/latest/summary.txt`, `lvs/full/run.log` |
| 5 | Extraction and post-layout simulation | `make pex`, `make post`, `make post-corners`, `make stb` | `pex/`, `sim/results/postlayout_summary.md` |
| 5a | Monte Carlo and noise | `make mc`, `make noise` | `sim/results/mc_summary.md` |
| 5b | Buffer and enable: offset, load, loop gain, load step, turn-on, shutdown | `bash sim/tb/run_buf.sh netlist/bgr.spice pre`, `TNET=pex/bgr_pex_red.spice bash sim/tb/run_buf.sh pex/bgr_pex.spice post` | `sim/results/buf_pre.txt`, `buf_post.txt` |
| 5c | Buffer over 45 corners, with start-up at 7 (pre) or 5 (post) corners | `bash sim/tb/run_buf_corners.sh`; post: `NET=pex/bgr_pex.spice TNET=pex/bgr_pex_red.spice MOSSET=tt OUT=sim/results/buf_corners_post_tt.txt TAG=post STSET=... bash sim/tb/run_buf_corners.sh`, one run per MOS corner | `sim/results/buf_corners.txt`, `buf_corners_post.txt` (the five post-layout runs merged) |
| 5d | EN threshold, pull-up current, open pin, glitches | `bash sim/tb/run_en.sh netlist/bgr.spice pre`, `TNET=pex/bgr_pex_red.spice bash sim/tb/run_en.sh pex/bgr_pex.spice post` | `sim/results/en_pre.txt`, `en_post.txt` |
| 5e | Chip-level simulation: core behind its pad cells, bond wires | `make chip` | `sim/results/chip_pre.txt`, `chip_post.txt` |
| 6 | Chip schematic | `bash scripts/top_netlist.sh` | `xschem/bgr_top.sch` |
| 7 | Chip layout (pad ring), by hand | GUI | `layout/bgr_top.gds` |
| 8 | Chip DRC, LVS and connectivity | `make drc`, `make lvs` | `drc/top/summary.txt`, `lvs/chip/run.log` |
| 8a | Bondpads, seal ring, fill blockage, by hand | GUI | `layout/bgr_top.gds` |
| 8b | Density fill, then DRC with density and LVS on the filled chip | `make fill`, `make drc`, `make lvs` | `layout/bgr_top_filled.gds`, `drc/top_filled/summary.txt`, `lvs/chip_filled/run.log` |

Plots of the main results are in `docs/img/` (`plot_*.png`, `ngspice_vref_temp.png`) and are shown in the top-level README and in `sim/results/postlayout_summary.md` and `mc_summary.md`.

Schematic first, then layout: every layout detail that the netlist must reflect (series MS2 devices, MIM terminal order) is in `netlist/bgr.spice` and `xschem/bgr.sch` and simulated.

## How the layout was drawn

- PCells (`pmosHV`, `nmosHV`, `pnpMPA`, `rppd`, `cmim`, `guard_ring`) placed with the Instance tool; parameters set in the PCell dialog. IO cells placed the same way from the `sg13g2_io` library (made visible to KLayout by linking `sg13g2_io.gds` into `~/.klayout/libraries/`).
- Boxes, vias and labels drawn with the Box and Text tools. Coordinates in um on the 5 nm grid.
- After every batch: save, then DRC.
- Bondpads (`bondpad`, square, 70 um, TopMetal1 to TopMetal2), the seal ring (`sealring`, 820 um) and the fill blockage (`NoFillerStack`, 139 x 119 um over the core) are SG13_dev PCells placed the same way; the 4 um TopMetal1/TopMetal2 straps between each bondpad and its IO cell are boxes.
- The density fill (`scripts/fill.sh`) is the only generated layout; it goes to a separate file.

Block positions, wiring and chip details: `layout_status.md`.

## Checks in detail

| Script | Does | Pass |
|---|---|---|
| `scripts/check_sch.sh` | Netlists `xschem/tb_bgr_temp.sch`, compares devices, nets and sizes with `netlist/bgr.spice`, re-simulates | 0 mismatches |
| `scripts/fill.sh [in] [out]` | PDK Metal and TopMetal fillers; Activ/GatPoly filler from the copy in `scripts/fill/` (GatPoly tile 5 x 1.7 um) | filled file written |
| `scripts/drc.sh [gds] [top] [tag]` | PDK `run_drc.py`, all rules including recommended; `DENSITY=1` adds the density rules | 0 violations |
| `scripts/antenna.sh [gds] [top] [tag]` | PDK antenna rules (`--antenna_only`; `run_drc.py` skips them by default) and `scripts/antenna_steps.drc`, which checks each metal level as built, with only the layers below it connected and the S/D diffusion as diode | 0 and 0 |
| `scripts/lvs.sh` | PDK `run_lvs.py`, strict ports, `--combine_devices` | "Netlists match" |
| `scripts/lvs_chip.sh [gds] [tag]` | PDK `run_lvs.py` in deep mode with `scripts/lvs_chip.lvs`: IO cells reduced to their wiring, grounds joined, corner Activ cleared in memory (see Notes on the PDK and tools) | "Netlists match" |
| `scripts/lvs_top.sh` | `scripts/top_connect.py`: metal and via connectivity of the chip, probed at the bondpads, core pins and seal ring | every pad on its core pin, no pad nets shorted |
| `scripts/pex.sh` | kpex 2.5D; `MODE=CC OUT=...` for the coupling-capacitance netlist, `REDUCE=ticer TAU=1n` for the reduced RC netlist | netlist written |
| `sim/tb/run_mc.sh` | Monte Carlo, one ngspice run per sample with its own seed; `KIND=mismatch` or `process`, `MOS=`, `N=`, `PAR=`, `MMSEL=` (devices that get mismatch) | statistics printed |
| `sim/tb/mk_stb_post.py` | Loop-broken copy of the extracted netlist at the MN3 gate, for `sim/tb/tb_stb_post.spice` | phase margin above 60 deg |
| `sim/tb/run_corners.sh` | 45 corners: DC temperature sweep, start-up transients; `NET=`, `TAG=`, `OUT=`, `PAR=`, `STSET=` | every start-up within 1.2 V +- 80 mV |
| `sim/tb/run_buf_corners.sh` | Buffer at 45 corners: offset over -40 to 125 C, current, 100 uA load, EN-low current, loop phase margin; VBUF after supply ramps at the `STSET` corners | start-ups within 1.2 V +- 80 mV, phase margin above 60 deg, offset below 10 mV |
| `sim/tb/run_chip.sh [netlist] [tag]` | The core with the `sg13g2_io` SPICE models of its pads (substrate node tied to ground), 0.1 ohm + 2 nH bond wires: DC over temperature with IOVDD on and off, loop gain with 0 to 100 nF on VREF, power-up with IOVDD late, supply and load steps | results printed |
| `sim/tb/run_en.sh` | EN threshold at 5 MOS corners and 3 temperatures, pull-up current, open-pin voltage, VBUF error after EN lows of 10 ns to 10 us | results printed |

## Notes on the PDK and tools

| Item | Cause | Handling |
|---|---|---|
| LVS: schematic side empty | The PDK LVS reader takes primitives as M/Q/R/C elements, not X subcircuit calls | `scripts/lvs_netlist.sh` strips the X prefix into `netlist/bgr_lvs.spice` |
| LVS: capacitor nets swapped | `cap_cmim` first terminal is the TopMetal1 plate | Terminal order in the schematic follows the drawn device |
| kpex refuses the schematic | kpex wants the X-form netlist | `--schematic netlist/bgr.spice` |
| HV PMOS PCell draws L up to 10 um | PCell limit | MS2 is eight series 0.35/10 um devices |
| A psub guard ring around the `pnpMPA` array hides the PNPs from extraction | The deck finds PNPs by their own collector rings | No ring around the array; each `pnpMPA` has its own collector ring |
| pSD.b in the PNP array | Minimum pSD spacing between cells | Pitch 6.3 x 6.82 um |
| NBL.c between n-wells on different nets | 3.2 um minimum | Wells 5 um apart on the grid |
| ngspice time-step aborts in start-up runs | PNP model, many runs in one session | One ngspice run per transient, maximum step 20 or 100 ns |
| Extracted start-up runs are slow | 4500 wire resistors | TICER-reduced RC netlist (314 R): same DC and AC results, transients in seconds |
| Mismatch Monte Carlo needs `mm_ok=1` | The PDK mismatch models act only on instances with `mm_ok=1` | `sim/tb/run_mc.sh` adds `mm_ok=1` to a copy of the netlist |
| `sg13g2_IOPadAnalog` SPICE model has seven pins | The model adds `padbare`, the core-side end of the pad metal (1 mOhm from `pad`); the CDL has six | `sim/tb/run_chip.sh` reads the pin count from the model and leaves `padbare` open |
| Chip LVS through IO cells fails | IO cells do not match their own CDL in the PDK deck | IO cells reduced to their wiring on both sides (`scripts/lvs_chip.lvs`) |
| Chip LVS: PNP array merges into one device | The PDK deck marks PNPs by holes in closed p+ tap rings; the IO guard ring, closed by the corners, makes the whole core one hole | Corner Activ cleared in memory before extraction |
| Chip LVS: VSS, IOVSS and VSSA one net | With taps not extracted, the substrate joins every grounded tap | Grounds joined in the schematic; their metal checked apart by `scripts/lvs_top.sh` |
| Bondpads | The `sg13g2_io` cells end in a 3 um pad stub; the bondpad is a separate PCell outside the cell | 70 um bondpads, 4 um from the cell, joined by TopMetal1/TopMetal2 straps (recommended rules Pad.fR and Pad.d1R) |
| GatPoly density minimum 15 % | The pad ring is 39 % of the die and takes little GatPoly fill | GatPoly filler tile 5 x 1.7 um (`scripts/fill/`) |
| Ctrl+S in KLayout fails with a library map error | The PDK binds Ctrl+S to Save Hierarchical Layout | File > Save |
| Antenna rules | `run_drc.py` runs them only with `--antenna` or `--antenna_only` | `scripts/antenna.sh`, part of `make drc`; negative test: an isolated gate with a 100 x 50 um Metal1 plate gives 7 PDK and 1 per-step violation |
| Buffer turn-on transient aborts (time step too small) on the extracted netlist | PNP model during the enable edge | Maximum step 20 ns in `run_buf.sh` |
| Long post-layout corner runs | Many parallel transients | Transients on the TICER-reduced netlist (`TNET=`), corners split by MOS corner (`MOSSET=`) |
