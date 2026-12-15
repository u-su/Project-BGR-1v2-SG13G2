# Related work

Bandgap and voltage-reference cores of similar size, for comparison. This design has a 0.014 mm2 core with buffer and enable and runs from 3.3 V. It draws 17.6 uA in the core (55.7 uA with the buffer) and reaches 11.7 ppm/C typical and 26.2 ppm/C at the worst corner (post-layout simulation, untrimmed).

## Open-source designs

| Design | Process | Type | Core | Notes |
|---|---|---|---|---|
| [IHP TO_Apr2025 `bandgap_ref_cmos`](https://github.com/IHP-GmbH/TO_Apr2025) | IHP SG13G2 | CMOS only, weak inversion, `sg13_lv` MOS, `rppd`, `cap_cmim` | about 88 x 69 um (0.0061 mm2), measured here from the GDS (device layers) | 800 x 800 um chip; fabricated (April 2025 shuttle, samples available); specification page not filled in |
| [IHP TO_Nov2024 `BG`](https://github.com/IHP-GmbH/TO_Nov2024) | IHP SG13G2 | Bandgap built on a 3.3 V OTA, on a test chip with regulators and mmW detectors | not a separate cell | |
| [avsdbgp_3v3 v1](https://github.com/vsdip/avsdbgp_3v3_sky130_v1), [v2](https://github.com/vsdip/avsdbgp_3v3_sky130_v2) | SkyWater 130 nm | Current mirror, no op-amp, 3.3 V | not stated | 6.87 ppm/C (-40 to 140 C), 3.95 uA, simulated; on the MPW-2 shuttle |
| [aloe-sky130](https://github.com/Li-Yueting/aloe-sky130) | SkyWater 130 nm | Bandgap laid out by an automatic analogue layout tool and by hand | not stated | No areas or measurements given |
| [ihp-sg13g2-ams-chip-template](https://github.com/iic-jku/ihp-sg13g2-ams-chip-template) | IHP SG13G2 | No bandgap; reference flow for a full chip with padframe, DRC, LVS, PEX | | |

## Published cores (papers)

| Process | Type | Area | Performance | Status |
|---|---|---|---|---|
| 130 nm BiCMOS | Bandgap | 67.98 x 161.7 um (0.011 mm2) | 56 ppm/C average, -40 to 85 C, 5 chips | measured |
| 130 nm CMOS, thick oxide | Bandgap | 100 x 100 um (0.010 mm2) | 25.3 ppm/C, -40 to 85 C, 25 uA | |
| 130 nm | Voltage reference | about 0.0075 mm2 | 10.3 uW | |
| 0.18 um CMOS, 3.3 V | Curvature-compensated BGR, MOS in weak inversion for PTAT | 0.01 mm2 | 7.86 ppm/C, -40 to 125 C | simulated (IEICE Electronics Express 22(7), 2025) |
| not stated in the abstract | MOSFET-only reference, 625 mV | 0.0099 mm2 | 2.3 ppm/C, -40 to 125 C, 40 nW | |

Most precision or trimmed references are larger (0.06 to 0.15 mm2). For comparisons with measured silicon, the mismatch spread of this design is in `sim/results/mc_summary.md`.

Sources for the paper rows:
- 130 nm BiCMOS, 130 nm 0.0075 mm2: https://www.researchgate.net/figure/Bandgap-Reference-Circuit-Design_fig1_224629694
- 130 nm thick oxide: https://www.researchgate.net/publication/226224623_Sub_1_V_CMOS_bandgap_reference_design_techniques_a_survey
- 0.18 um, 3.3 V: https://www.jstage.jst.go.jp/article/elex/22/7/22_22.20250028/_article/-char/en
- MOSFET-only: https://www.researchgate.net/publication/267764497_23_ppm_c_40_nw_MOSFET-only_voltage_reference
