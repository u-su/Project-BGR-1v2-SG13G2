# Pre-layout results (netlist/bgr.spice)

Typical corner unless stated. Supply 3.3 V.

| Quantity | Result | Target | Source |
|---|---|---|---|
| VREF at 25 C | 1.2031 V | about 1.2 V | tb_perf |
| VREF at 25 C, 45 corners | 1.1984 to 1.2077 V | | corners.txt |
| TC, -40 to 125 C, box method | 11.5 ppm/C | below 20 ppm/C typ | tb_perf |
| TC, worst of 45 corners | 25.9 ppm/C | below 30 ppm/C | corners.txt |
| Supply current, core / with buffer | 17.6 / 55.9 uA (43.1 to 71.5 uA over corners, with buffer) | below 20 uA (core) | tb_perf, corners.txt |
| Supply current, EN low | 1.3 uA | | run_buf.sh |
| Line regulation, 2.7 to 3.6 V | 0.013 %/V | below 0.05 %/V | tb_perf |
| PSRR at DC / 1 kHz / 100 kHz | 78.0 / 76.7 / 42.9 dB | above 70 dB at DC | tb_perf |
| Loop gain / unity-gain frequency / phase margin | 43.1 dB / 0.40 MHz / 65.6 deg (27 C); 65.4 and 66.9 deg at -40 and 125 C | PM above 60 deg | tb_stb |
| VREF output resistance | 177 kOhm, flat to 100 kHz (unbuffered pin); with XCV (2 pF) it rolls off above about 450 kHz | | tb_zout |
| VBUF: offset to VREF, load regulation, phase margin | 0.42 mV; 0.20 mV for 0 to 100 uA; 67.8 deg worst (100 pF); 100 uA step 46 mV | PM above 60 deg | run_buf.sh, buf_pre.txt |
| Start-up, 10 us and 1 ms supply ramps, -40/27/125 C | 270 of 270 transients settle, 1.1936 to 1.2084 V | all | corners.txt |

Monte Carlo and noise: `sim/results/mc_summary.md`. Mismatch sigma of VREF 9.9 mV (3 sigma 2.5 %), set by the error amplifier offset; 0.1 to 10 Hz noise 121 uV rms.

Corner set: MOS tt/ss/ff/sf/fs x HBT typ/bcs/wcs x RES typ/bcs/wcs.

The start-up pull-up MS2 is eight series 0.35/10 um PMOS, because the HV PCell caps L at 10 um. Each start-up transient is a separate ngspice run. The maximum step is limited to 20 ns (10 us ramp, 300 us run) or 100 ns (1 ms ramp, 1.29 ms run), which keeps the PNP model clear of time-step errors.
