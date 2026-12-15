v {xschem version=3.4.5 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {bgr_top: bandgap core in an sg13g2_io pad ring, 600 x 600 um. Pads: VDDA, VSSA (supply, guard, sense), VREF, VBUF, EN on IOPadAnalog (pad pin to the core);} -400 -520 0 0 0.4 0.4 {}
T {IOVDD/IOVSS power the ESD rails (3.3 V); VDD/VSS feed the ring core rails (1.2 V). The three grounds share the p-substrate. padres pins are left open.} -400 -480 0 0 0.4 0.4 {}
C {sg13g2_Corner.sym} -400 -400 0 0 {name=XIC_LL}
C {lab_pin.sym} -400 -400 3 0 {name=l1 sig_type=std_logic lab=VSS}
C {lab_pin.sym} -380 -400 3 0 {name=l2 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -360 -400 3 0 {name=l3 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} -340 -400 3 0 {name=l4 sig_type=std_logic lab=IOVDD}
C {sg13g2_Corner.sym} -240 -400 0 0 {name=XIC_LR}
C {lab_pin.sym} -240 -400 3 0 {name=l5 sig_type=std_logic lab=VSS}
C {lab_pin.sym} -220 -400 3 0 {name=l6 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -200 -400 3 0 {name=l7 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} -180 -400 3 0 {name=l8 sig_type=std_logic lab=IOVDD}
C {sg13g2_Corner.sym} -80 -400 0 0 {name=XIC_UR}
C {lab_pin.sym} -80 -400 3 0 {name=l9 sig_type=std_logic lab=VSS}
C {lab_pin.sym} -60 -400 3 0 {name=l10 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -40 -400 3 0 {name=l11 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} -20 -400 3 0 {name=l12 sig_type=std_logic lab=IOVDD}
C {sg13g2_Corner.sym} 80 -400 0 0 {name=XIC_UL}
C {lab_pin.sym} 80 -400 3 0 {name=l13 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 100 -400 3 0 {name=l14 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 120 -400 3 0 {name=l15 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 140 -400 3 0 {name=l16 sig_type=std_logic lab=IOVDD}
C {sg13g2_IOPadIOVdd.sym} 260 -400 0 0 {name=XIP_IOVDD}
C {lab_pin.sym} 260 -400 3 0 {name=l17 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 280 -400 3 0 {name=l18 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 300 -400 3 0 {name=l19 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 320 -400 3 0 {name=l20 sig_type=std_logic lab=IOVDD}
C {sg13g2_IOPadIOVss.sym} 420 -400 0 0 {name=XIP_IOVSS1}
C {lab_pin.sym} 420 -400 3 0 {name=l21 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 440 -400 3 0 {name=l22 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 460 -400 3 0 {name=l23 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 480 -400 3 0 {name=l24 sig_type=std_logic lab=IOVDD}
C {sg13g2_IOPadIOVss.sym} 580 -400 0 0 {name=XIP_IOVSS2}
C {lab_pin.sym} 580 -400 3 0 {name=l25 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 600 -400 3 0 {name=l26 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 620 -400 3 0 {name=l27 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 640 -400 3 0 {name=l28 sig_type=std_logic lab=IOVDD}
C {sg13g2_IOPadVdd.sym} 740 -400 0 0 {name=XIP_VDD}
C {lab_pin.sym} 740 -400 3 0 {name=l29 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 760 -400 3 0 {name=l30 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 780 -400 3 0 {name=l31 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 800 -400 3 0 {name=l32 sig_type=std_logic lab=IOVDD}
C {sg13g2_IOPadVss.sym} 900 -400 0 0 {name=XIP_VSS}
C {lab_pin.sym} 900 -400 3 0 {name=l33 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 920 -400 3 0 {name=l34 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 940 -400 3 0 {name=l35 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 960 -400 3 0 {name=l36 sig_type=std_logic lab=IOVDD}
C {sg13g2_IOPadAnalog.sym} -340 -100 0 0 {name=XIP_VDDA}
C {lab_pin.sym} -340 -100 3 0 {name=l37 sig_type=std_logic lab=VSS}
C {lab_pin.sym} -320 -100 3 0 {name=l38 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -260 -100 3 0 {name=l39 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} -240 -100 3 0 {name=l40 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} -400 -10 0 0 {name=l41 sig_type=std_logic lab=VDDA_R}
C {lab_pin.sym} -180 -10 0 1 {name=l42 sig_type=std_logic lab=VDDA}
C {sg13g2_IOPadAnalog.sym} 0 -100 0 0 {name=XIP_VSSA}
C {lab_pin.sym} 0 -100 3 0 {name=l43 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 20 -100 3 0 {name=l44 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 80 -100 3 0 {name=l45 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 100 -100 3 0 {name=l46 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} -60 -10 0 0 {name=l47 sig_type=std_logic lab=VSSA_R}
C {lab_pin.sym} 160 -10 0 1 {name=l48 sig_type=std_logic lab=VSSA}
C {sg13g2_IOPadAnalog.sym} 340 -100 0 0 {name=XIP_VREF}
C {lab_pin.sym} 340 -100 3 0 {name=l49 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 360 -100 3 0 {name=l50 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 420 -100 3 0 {name=l51 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 440 -100 3 0 {name=l52 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} 280 -10 0 0 {name=l53 sig_type=std_logic lab=VREF_R}
C {lab_pin.sym} 500 -10 0 1 {name=l54 sig_type=std_logic lab=VREF}
C {sg13g2_IOPadAnalog.sym} 340 250 0 0 {name=XIP_VBUF}
C {lab_pin.sym} 340 250 3 0 {name=l55 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 360 250 3 0 {name=l56 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 420 250 3 0 {name=l57 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 440 250 3 0 {name=l58 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} 280 340 0 0 {name=l59 sig_type=std_logic lab=VBUF_R}
C {lab_pin.sym} 500 340 0 1 {name=l60 sig_type=std_logic lab=VBUF}
C {sg13g2_IOPadAnalog.sym} 680 250 0 0 {name=XIP_EN}
C {lab_pin.sym} 680 250 3 0 {name=l61 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 700 250 3 0 {name=l62 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 760 250 3 0 {name=l63 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 780 250 3 0 {name=l64 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} 620 340 0 0 {name=l65 sig_type=std_logic lab=EN_R}
C {lab_pin.sym} 840 340 0 1 {name=l66 sig_type=std_logic lab=EN}
C {sg13g2_IOPadAnalog.sym} -340 250 0 0 {name=XIP_VSSAG}
C {lab_pin.sym} -340 250 3 0 {name=l67 sig_type=std_logic lab=VSS}
C {lab_pin.sym} -320 250 3 0 {name=l68 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -260 250 3 0 {name=l69 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} -240 250 3 0 {name=l70 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} -400 340 0 0 {name=l71 sig_type=std_logic lab=VSSAG_R}
C {lab_pin.sym} -180 340 0 1 {name=l72 sig_type=std_logic lab=VSSA}
C {sg13g2_IOPadAnalog.sym} 0 250 0 0 {name=XIP_VSSAS}
C {lab_pin.sym} 0 250 3 0 {name=l73 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 20 250 3 0 {name=l74 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 80 250 3 0 {name=l75 sig_type=std_logic lab=IOVSS}
C {lab_pin.sym} 100 250 3 0 {name=l76 sig_type=std_logic lab=IOVDD}
C {lab_pin.sym} -60 340 0 0 {name=l77 sig_type=std_logic lab=VSSAS_R}
C {lab_pin.sym} 160 340 0 1 {name=l78 sig_type=std_logic lab=VSSA}
C {bgr.sym} 900 0 0 0 {name=x1}
C {lab_pin.sym} 900 -80 3 0 {name=l79 sig_type=std_logic lab=VDDA}
C {lab_pin.sym} 900 80 1 0 {name=l80 sig_type=std_logic lab=VSSA}
C {lab_pin.sym} 1000 0 0 1 {name=l81 sig_type=std_logic lab=VREF}
C {lab_pin.sym} 1000 40 0 1 {name=l82 sig_type=std_logic lab=VBUF}
C {lab_pin.sym} 800 0 0 0 {name=l83 sig_type=std_logic lab=EN}
C {iopin.sym} -380 200 0 1 {name=p1 lab=VDDA}
C {iopin.sym} -380 240 0 1 {name=p2 lab=VSSA}
C {iopin.sym} -380 280 0 1 {name=p3 lab=VREF}
C {iopin.sym} -380 320 0 1 {name=p4 lab=VBUF}
C {iopin.sym} -380 360 0 1 {name=p5 lab=EN}
C {iopin.sym} -380 400 0 1 {name=p6 lab=IOVDD}
C {iopin.sym} -380 440 0 1 {name=p7 lab=IOVSS}
C {iopin.sym} -380 480 0 1 {name=p8 lab=VDD}
C {iopin.sym} -380 520 0 1 {name=p9 lab=VSS}
