# Bench test plan

How to check a packaged chip against the simulation. Expected values are post-layout, typical, 3.3 V, 27 C, from `sim/results/` (the chip-level ones from `make chip`).

## Board

| Item | What |
|---|---|
| Supplies | VDDA 3.3 V and IOVDD 3.3 V from the same regulator, or IOVDD first. VDD 1.2 V (ring core rail; nothing in the bandgap uses it, but the IO cells expect it) |
| Grounds | VSSA, VSSA guard, IOVSS (both pads) and VSS to one ground plane. VSSA sense: no current; the low terminal of the VREF and VBUF measurements |
| Decoupling | 100 nF and 10 uF at VDDA and at IOVDD; 100 nF at VDD |
| VREF | No load, or a high-impedance buffer (op amp with pA input current). Optional capacitor to ground: the loop is unchanged up to 100 nF |
| VBUF | 100 pF to ground; switchable 12 kOhm (100 uA) load for the load tests |
| EN | Jumper to VDDA, to ground, or open; SMA for the pulse tests |
| Current sense | 1 kOhm shunt in VDDA (55 mV at 55 uA) with a differential amplifier, or an SMU on VDDA |

Supply order: raise IOVDD with or before VDDA (`sim/results/chip_post.txt`).

## Instruments

A DMM with at least 1 GOhm input, or a buffered input, on VREF. VREF has 177 kOhm output resistance, so a 10 MOhm DMM reads it 1.7 % low; VBUF has no such error. An SMU or bench supply with a programmable step (3.3 to 3.6 V in 100 ns, or the fastest available). An oscilloscope with 1 MOhm, 10x probes. A temperature chamber for -40 to 125 C. For noise, a battery-powered low-noise amplifier with a 0.1 to 10 Hz band-pass.

## Tests

| # | Test | Set-up | Expected (simulation) | Pass |
|---|---|---|---|---|
| 1 | Supply currents | EN high, no load | IVDDA 55.7 uA; IVDDA 1.3 uA with EN low; IIOVDD below 0.1 uA (55 nA at 125 C) | IVDDA 43 to 72 uA (corner range) |
| 2 | VREF and VBUF at 27 C | No load | VREF 1.2029 V, VBUF 1.2033 V (VBUF - VREF 0.43 mV) | VREF 1.17 to 1.23 V (3 sigma mismatch 2.5 %); VBUF - VREF within +- 6 mV (3 sigma) |
| 3 | Temperature | Chamber -40 to 125 C, 15 C steps, VREF and VBUF | TC 11.7 ppm/C (box) typical; 28 ppm/C worst with mismatch | below 30 ppm/C |
| 4 | Line regulation | VDDA 2.7 to 3.6 V | 0.013 %/V | below 0.05 %/V |
| 5 | Start-up | VDDA and IOVDD ramped together, 10 us and 1 ms | VBUF at 1.19 V after 18 us (10 us ramp) | settles within 1.2 V +- 80 mV every time, 100 power-ups |
| 6 | Load regulation | VBUF 0 to 100 uA | 0.5 mV drop | below 2 mV |
| 7 | Load step | 0 to 100 uA, 1 us edges, 100 pF | dip 47 mV, overshoot 51 mV, no ringing | below 70 mV |
| 8 | Supply step | VDDA 3.3 to 3.6 V in 100 ns | VREF rises 2.9 mV, then dips 4 to 5 mV; VBUF 7.3 mV peak | below 15 mV |
| 9 | PSRR | 100 mV sine on VDDA, VREF (buffered input) and VBUF by lock-in | VREF 77 dB at 1 kHz, 43 dB at 100 kHz (98 and 104 dB with 10 nF on the pin); VBUF 55 dB at 1 kHz, 48 dB at 100 kHz | within 6 dB |
| 10 | EN threshold | EN swept 0 to 3.3 V and back | VBUF switches at 1.09 to 1.18 V (all corners and temperatures) | 0.9 to 1.4 V |
| 11 | EN pull-up | EN to ground through an ammeter; EN open | 0.6 to 1.2 uA out of EN; open pad at 2.4 V, chip on | chip on with EN open |
| 12 | EN glitches | 10 ns, 100 ns, 1 us, 10 us lows on EN | 10 and 100 ns: VBUF moves below 0.2 mV; 1 and 10 us: shut-down, back within 1 mV in 13 and 22 us | 100 ns ignored |
| 13 | Enable time | EN low to high | VBUF at 1.19 V after 11 us | below 30 us |
| 14 | Noise | 0.1 to 10 Hz at VBUF | 121 uV rms | below 200 uV rms |

Record the die number, the package pin of each pad (`docs/img/chip_pins.png`) and the board temperature with every result. Compare tests 2 and 3 across dies: the spread is set by the error amplifier's mismatch (`sim/results/mc_summary.md`).
