#!/bin/bash
# EN input checks on a bgr netlist (default netlist/bgr.spice). Usage: run_en.sh [netlist] [tag] -> sim/results/en_<tag>.txt
#  1. Threshold: EN swept 0 -> 3.3 -> 0 V (DC, no hysteresis expected); EN level where VBUF crosses 0.6 V,
#     MOS tt/ss/ff/sf/fs at -40/27/125 C.
#  2. Pull-up: EN voltage when open, and current out of EN when held at 0 V (sets the drive needed to hold it low).
#  3. Glitches: EN pulled low for 10 ns to 10 us while running (VDD 3.3 V, 100 pF on VBUF): largest VBUF error
#     and time until VBUF is back within 1 mV.
NET=${1:-netlist/bgr.spice}; TAG=${2:-pre}
source sim/env.sh   # PDK and ngspice settings, also when run outside make
TNET=${TNET:-$NET}   # netlist for the glitch transients (the TICER-reduced one for post-layout)
G=sim/tb/gen; mkdir -p $G sim/results; OUT=sim/results/en_$TAG.txt; : > $OUT
for mos in tt ss ff sf fs; do for t in -40 27 125; do
cat > $G/en_dc_${TAG}_${mos}_$t.spice <<EOD
.lib cornerMOShv.lib mos_$mos
.lib cornerHBT.lib hbt_typ
.lib cornerRES.lib res_typ
.lib cornerCAP.lib cap_typ
.include $NET
.option temp=$t
VDD vdd 0 3.3
VEN en 0 0
X1 vdd 0 vref vbuf en bgr
.control
dc VEN 0 3.3 0.005
meas dc vth when v(vbuf)=0.6 rise=1
meas dc ienlow find i(VEN) at=0
let iu=ienlow*1e6
echo "THRESH mos=$mos T=$t EN_threshold=\$&vth V  pull-up current at EN=0: \$&iu uA"
.endc
.end
EOD
ngspice -b $G/en_dc_${TAG}_${mos}_$t.spice 2>&1 | grep "^THRESH" > $G/en_th_${TAG}_${mos}_$t.out &
done; done; wait
cat $G/en_th_${TAG}_*.out >> $OUT
cat > $G/en_open_$TAG.spice <<EOD
.include sim/tb/models_tt.inc
.include $NET
VDD vdd 0 3.3
X1 vdd 0 vref vbuf en bgr
.control
foreach t -40 27 125
  option temp=\$t
  op
  echo "OPEN T=\$t EN=\$&v(en) V VBUF=\$&v(vbuf) V"
end
.endc
.end
EOD
ngspice -b $G/en_open_$TAG.spice 2>&1 | grep "^OPEN" >> $OUT
for w in 10n 100n 1u 10u; do
cat > $G/en_gl_${TAG}_$w.spice <<EOD
.include sim/tb/models_tt.inc
.include $TNET
VDD vdd 0 3.3
VEN en 0 pulse(3.3 0 400u 1n 1n $w 1)
X1 vdd 0 vref vbuf en bgr
CL vbuf 0 100p
.control
tran 0.05u 1000u 0 20n
meas tran v0 find v(vbuf) at=399u
meas tran vmin min v(vbuf) from=400u to=1000u
let err=(v0-vmin)*1e3
let vb=abs(v(vbuf)-v0)
meas tran trec when vb=1e-3 fall=last from=400u to=1000u
let tr=(trec-400e-6)*1e6
meas tran vend find v(vbuf) at=999u
echo "GLITCH width=$w VBUF_dip=\$&err mV recovered_within_1mV_after=\$&tr us VBUF_end=\$&vend V"
.endc
.end
EOD
ngspice -b $G/en_gl_${TAG}_$w.spice 2>&1 | grep "^GLITCH" > $G/en_gl_${TAG}_$w.out &
done; wait
cat $G/en_gl_${TAG}_*.out >> $OUT
sort $OUT -o $OUT; cat $OUT
