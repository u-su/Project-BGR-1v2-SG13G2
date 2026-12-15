# Post-layout results (layout/bgr.gds)

Extraction: kpex 2.5D, RC mode (`scripts/pex.sh`), netlist `pex/bgr_pex.spice`. The MIM capacitor is whiteboxed by kpex and comes back as extracted capacitance: 1.36 pF between O1 and VSS (drawn 30 x 30 um). Typical corner, 3.3 V, 27 C unless stated.

| Quantity | Pre-layout | Post-layout | Source |
|---|---|---|---|
| VREF at 3.3 V | 1.2031 V | 1.2029 V | run_perf.sh |
| TC, -40 to 125 C, box method | 11.48 ppm/C | 11.73 ppm/C | run_perf.sh |
| Supply current (core 17.6 uA, buffer 38.3 uA) | 55.91 uA | 55.67 uA | run_perf.sh |
| Line regulation, 2.7 to 3.6 V | 0.0131 %/V | 0.0130 %/V | run_perf.sh |
| PSRR at DC / 1 kHz / 100 kHz | 78.0 / 76.7 / 42.9 dB | 78.0 / 76.8 / 43.1 dB | run_perf.sh |
| Supply step 3.3 to 3.6 V: peak VREF error | 4.3 mV | 4.9 mV | run_step.sh |
| Loop gain / unity-gain frequency / phase margin, 27 C | 43.1 dB / 0.40 MHz / 65.6 deg | 43.1 dB / 0.38 MHz / 64.7 deg | tb_stb, tb_stb_post |
| Phase margin at -40 / 125 C | 65.4 / 66.9 deg | 64.4 / 65.9 deg | tb_stb, tb_stb_post |
| Noise, 0.1 to 10 Hz / density at 1 kHz | 121 uV rms / 1.24 uV/rtHz | 121 uV rms / 1.24 uV/rtHz | run_noise.sh |
| Buffer: VBUF - VREF / load regulation 0 to 100 uA | 0.42 mV / 0.20 mV | 0.43 mV / 0.48 mV | run_buf.sh |
| Buffer phase margin, worst (100 pF, no load, 125 C) | 67.8 deg | 67.8 deg | run_buf.sh |
| 100 uA load step, 100 pF: dip / overshoot | 46 / 50 mV | 47 / 51 mV | run_buf.sh |
| Enable to VBUF 1.19 V / current with EN low | 11.0 us / 1.30 uA | 11.5 us / 1.30 uA | run_buf.sh |
| EN threshold, MOS tt/ss/ff/sf/fs, -40/27/125 C | 1.09 to 1.18 V | 1.09 to 1.18 V | run_en.sh |
| EN pull-up current at EN = 0 V | 0.60 to 1.16 uA | 0.60 to 1.16 uA | run_en.sh |
| EN open: pad voltage / VBUF, 27 C | 2.43 V / 1.2035 V | 2.43 V / 1.2033 V | run_en.sh |
| VBUF error after an EN low of 10 ns / 100 ns | 0 / 0.004 mV | 0.01 / 0.11 mV | run_en.sh |
| Back within 1 mV after an EN low of 1 us / 10 us | 12.1 / 21.1 us | 12.4 / 21.5 us | run_en.sh |

Supply step: the step couples in through the wiring capacitance of VG (the PMOS mirror gate) to ground and to VREF. VREF first rises by 3.2 mV, then dips by 4.9 mV. XCV, 2 pF from VREF to VSS, limits the first rise. The phase margin does not change with up to 100 nF on VREF (`make chip`). Post-layout loop gain: `sim/tb/mk_stb_post.py` breaks the loop in a copy of the extracted netlist at the gates of MN3A/B/C, which it finds as the 2/6 um NMOS on the MIM net. This is the same break that `sim/tb/mk_stb.sh` makes in the schematic. `sim/tb/tb_stb_post.spice` measures the loop gain; the layout costs about 1 degree of phase margin. The buffer loop is broken at the XMBB gates in the same way (`sim/tb/mk_stb_buf.py`).

## Plots

Typical corner, 3.3 V. Solid blue is post-layout; dashed grey is pre-layout.

<p>
<img src="../../docs/img/plot_vref_temp.png" width="49%" alt="VREF against temperature">
<img src="../../docs/img/plot_line_regulation.png" width="49%" alt="VREF against supply voltage">
</p>
<p>
<img src="../../docs/img/plot_psrr.png" width="49%" alt="PSRR against frequency">
<img src="../../docs/img/plot_supply_step.png" width="49%" alt="VREF after a supply step">
</p>
<p>
<img src="../../docs/img/plot_loop_gain.png" width="49%" alt="Loop gain and phase at three temperatures">
<img src="../../docs/img/ngspice_vref_temp.png" width="49%" alt="ngspice plot of VREF and VBUF against temperature">
</p>

## Corners (45: MOS tt/ss/ff/sf/fs x HBT typ/bcs/wcs x RES typ/bcs/wcs)

`sim/tb/run_post_corners.sh`. DC on the RC netlist at all corners (`corners_post.txt`). Start-up transients with wire resistance on a TICER-reduced RC netlist (`pex/bgr_pex_red.spice`: `TAG=red REDUCE=ticer TAU=1n OUT=pex/bgr_pex_red.spice scripts/pex.sh`) at five corners (`corners_post_startup_rc.txt`). The reduced netlist gives the same VREF, TC, line regulation and PSRR as the full one to 4 digits, and a transient takes seconds.

| Quantity | Pre-layout | Post-layout |
|---|---|---|
| VREF at 25 C over corners | 1.1984 to 1.2077 V | 1.1982 to 1.2074 V |
| TC, worst corner | 25.9 ppm/C | 26.2 ppm/C (ff, bcs HBT, wcs RES) |
| Supply current over corners | 43.1 to 71.5 uA | 43.0 to 71.2 uA |
| Start-up, 10 us and 1 ms ramps, -40/27/125 C | 270 of 270 settle, 1.1936 to 1.2084 V | 30 of 30 settle with wire resistance (tt, ss/wcs/wcs, ff/bcs/bcs, sf, fs), 1.1977 to 1.2058 V |

## Buffer over corners (`sim/tb/run_buf_corners.sh`)

45 corners; DC and loop gain on the full RC netlist, start-up on the TICER-reduced one. Pre-layout `buf_corners.txt`, post-layout `buf_corners_post.txt` (run one MOS corner at a time with `MOSSET=`, then merged).

| Quantity | Pre-layout | Post-layout |
|---|---|---|
| Offset VBUF - VREF, -40 to 125 C | 0.16 to 0.77 mV | 0.17 to 0.79 mV |
| Supply current, 27 C | 43.3 to 71.8 uA | 43.2 to 71.4 uA |
| VBUF drop, 0 to 100 uA | 0.22 mV max | 0.50 mV max |
| Current with EN low, 27 / 125 C | 1.39 / 1.06 uA max | 1.39 / 1.06 uA max |
| Buffer phase margin, 100 pF, -40 to 125 C | 65.7 deg min (ss) | 65.7 deg min (ss) |
| VBUF after 10 us and 1 ms supply ramps, -40/27/125 C | 42 of 42, 1.1981 to 1.2066 V | 30 of 30, 1.1980 to 1.2064 V |

## Chip level (`make chip`, `sim/results/chip_pre.txt`, `chip_post.txt`)

The core behind its `sg13g2_io` pad cells (SPICE models from the PDK, substrate at ground), 0.1 ohm and 2 nH on every pin.

| Quantity | Pre-layout | Post-layout |
|---|---|---|
| VREF over -40 to 125 C at the board | 1.2013 to 1.2031 V | 1.2012 to 1.2029 V |
| IOVDD current at 125 C (pad leakage) | 55 nA | 55 nA |
| IOVDD at 0 V, VDDA at 3.3 V | VREF 0.24 to 0.42 V, 150 mA into IOVDD | same |
| Core loop phase margin with 0 to 100 nF on VREF | 65.4 deg minimum, unchanged by the capacitor | (pre-layout loop break only) |
| Power-up, IOVDD with VDDA / 100 us late | VBUF at 1.19 V after 17 / 108 us | 18 / 108 us |
| VDDA step 3.3 to 3.6 V in 100 ns: VREF first rise / VBUF peak error | 0.7 / 5.9 mV | 2.9 / 7.3 mV |
| 100 uA load step at the board, 100 pF | dip 46 mV | dip 47 mV |
| PSRR at VREF, 1 kHz / 100 kHz / 1 MHz: bare pin | 76.7 / 43.0 / 36.2 dB | 76.8 / 43.1 / 31.7 dB |
| same, 10 nF / 100 nF on the VREF pin | 97.6 / 103.6 / 108.5; 117.6 / 123.6 / 128.5 dB | 97.8 / 103.8 / 103.8; 117.7 / 123.8 / 123.8 dB |
| PSRR at VBUF, 1 kHz / 100 kHz / 1 MHz: bare VREF pin / 10 nF on VREF | 55.1 / 52.3 / 31.2; 55.8 / 42.8 / 32.6 dB | 55.2 / 48.4 / 30.3; 55.8 / 41.9 / 32.1 dB |
