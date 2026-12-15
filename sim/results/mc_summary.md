# Monte Carlo and noise (netlist/bgr.spice)

Pre-layout netlist, 3.3 V. Each sample is a separate ngspice run with its own seed (`sim/tb/run_mc.sh`, `sim/tb/run_mc_all.sh`). VREF at 27 C; TC by the box method over -40 to 125 C.

## Spread

| Run | Samples | VREF at 27 C: mean, sigma | 3 sigma | TC: mean, 95th percentile, max | TC above 30 ppm/C |
|---|---|---|---|---|---|
| Mismatch, MOS tt | 300 | 1.2031 V, 9.9 mV | 2.5 % | 14.9, 22.5, 28.4 ppm/C | 0 % |
| Mismatch, MOS ss | 100 | 1.2030 V, 10.5 mV | 2.6 % | 15.0, 22.7, 26.4 ppm/C | 0 % |
| Mismatch, MOS ff | 100 | 1.2031 V, 10.6 mV | 2.6 % | 14.9, 22.3, 26.1 ppm/C | 0 % |
| Global process | 300 | 1.2029 V, 1.8 mV | 0.46 % | 12.6, 15.9, 19.7 ppm/C | 0 % |

Post-layout (extracted RC netlist `pex/bgr_pex.spice`, `NET=` and `TAGX=_post` in `run_mc.sh`; mismatch on the extracted MOS and `rppd` devices):

| Run | Samples | VREF at 27 C: mean, sigma | 3 sigma | TC: mean, 95th percentile, max | TC above 30 ppm/C |
|---|---|---|---|---|---|
| Mismatch, MOS tt, post-layout | 300 | 1.2023 V, 9.7 mV | 2.4 % | 14.3, 20.5, 25.3 ppm/C | 0 % |
| Global process, post-layout | 150 | 1.2028 V, 1.8 mV | 0.45 % | 12.6, 16.5, 20.0 ppm/C | 0 % |

<p><img src="../../docs/img/plot_mc_mismatch.png" width="49%" alt="VREF over 300 post-layout mismatch runs"></p>

The extracted netlist gives the same spread as the schematic: the wiring adds no offset that matters. The post-layout mismatch run is two parts of 150 samples with distinct seeds (`S0=` in `run_mc.sh`), merged in `mc_mismatch_tt_post.txt`. Buffer offset with mismatch, post-layout: sigma 1.9 mV.

Supply current (core and buffer): 56.1 uA, sigma 1.8 uA (pre-layout, tt). The buffer's own offset, VBUF - VREF, has a mismatch sigma of 1.8 mV (`run_mc.sh`, fifth column).

Mismatch is per device from the PDK `*_mismatch` libraries (`mm_ok=1` on every MOS, `rppd` and `cap_cmim`); process variation from the `*_stat` libraries, including the global variation of the `pnpMPA` IS and BF.

## Where the spread comes from

Mismatch on one group at a time, MOS tt, 100 samples each (`sim/tb/run_mc_contrib.sh`):

| Group | VREF sigma | TC 95th percentile |
|---|---|---|
| Error amplifier input pair MP4/MP5 (4/4 um, m = 4) | 6.9 mV | 16.1 ppm/C |
| Error amplifier NMOS mirror MN1/MN2 (three 2/6 um in series each) | 5.5 mV | 17.8 ppm/C |
| PMOS current mirror MP1/MP2/MP3/MP7 | 3.4 mV | 17.1 ppm/C |
| Resistors R1, R2 | 1.1 mV | 13.9 ppm/C |
| Gain stage MN3 | 0.01 mV | 11.6 ppm/C |
| Start-up, enable, buffer | 0 | 11.5 ppm/C |

The root sum of squares (9.5 mV) matches the full run (9.9 mV). The error amplifier's offset sets the spread: it appears at VREF multiplied by about 1 + R2/R1 = 9. Two groups are sized to keep it below 1 % sigma: the input pair (4/4 um x 4), and the NMOS mirror and gain stage. The latter are stacks of three series 2/6 um devices at the current density of the mirror units, so they add no systematic offset.

## Noise (`sim/tb/run_noise.sh`, typical, 27 C)

| | Pre-layout | Post-layout (RC) |
|---|---|---|
| Density at 10 Hz / 1 kHz / 100 kHz | 15.3 / 1.24 / 0.45 uV/rtHz | 15.2 / 1.24 / 0.45 uV/rtHz |
| Integrated, 0.1 to 10 Hz | 121 uV rms | 121 uV rms |
| Integrated, 10 Hz to 100 kHz | 179 uV rms | 179 uV rms |

Flicker noise of the same devices dominates: input pair MP4/MP5 first, then MN1/MN2, then R1 and the PMOS mirror.
