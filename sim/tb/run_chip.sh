#!/bin/bash
# Chip-level checks: the bgr core with the sg13g2_io pad cells it sits behind in layout/bgr_top.gds
# (IOPadAnalog on VDDA, VSSA, VREF, VBUF and EN, IO supply pads, corners) and a bond wire on every pin
# (0.1 ohm + 2 nH). VSSA has three pads: supply and guard are bonded to the board ground, sense carries no current. Typical models. Usage: [TNET=<netlist for transients>] run_chip.sh [netlist] [tag]
#  1. VREF and VBUF at the board over -40..125 C, with the IO supply on and off; supply currents
#  2. Core loop phase margin with the VREF pad and 0 to 100 nF on the VREF board node
#     (loop broken as in sim/tb/mk_stb.sh; pre-layout netlist only)
#  3. Power-up: VDDA and IOVDD together, and IOVDD 100 us after VDDA
#  4. VDDA step 3.3 -> 3.6 V in 100 ns at the board: VREF and VBUF error
#  5. 100 uA load step on VBUF at the board, 100 pF
#  6. PSRR at the board, VREF and VBUF, with 0 / 10 nF / 100 nF on the VREF pin
# -> sim/results/chip_<tag>.txt
NET=${1:-netlist/bgr.spice}; TAG=${2:-pre}; TNET=${TNET:-$NET}
source sim/env.sh   # PDK and ngspice settings, also when run outside make
G=sim/tb/gen; mkdir -p $G sim/results; OUT=sim/results/chip_$TAG.txt; : > $OUT
IO=$G/sg13g2_io_sub0.spi   # PDK IO netlist with the substrate node sub! tied to ground
sed "s/sub!/0/g" $PDK_ROOT/$PDK/libs.ref/sg13g2_io/spice/sg13g2_io.spi > $IO
# The PDK model of IOPadAnalog has a seventh pin, padbare (the core-side end of the pad metal); left open here
PB=$(awk 'tolower($1)==".subckt" && $2=="sg13g2_IOPadAnalog" && NF==9 {print 1}' $IO)
hdr() { # $1 = netlist, $2 = core subckt name, $3 = extra core port
cat <<EOD
.include sim/tb/models_tt.inc
.lib cornerMOSlv.lib mos_tt
.lib cornerDIO.lib dio_tt
.include $IO
.include $1
.subckt bw a b
R1 a m 0.1
L1 m b 2n
.ends
.subckt chip VDDA_B VSSA_B VREF_B VBUF_B EN_B IOVDD_B IOVSS_B VDD_B VSS_B $3
XW1 VDDA_B vdda bw
XW2 VSSA_B vssa bw
XW3 VREF_B vref bw
XW4 VBUF_B vbuf bw
XW5 EN_B en bw
XW6 IOVDD_B iovdd bw
XW7 IOVSS_B iovss bw
XW8 IOVSS_B iovss bw
XW9 VDD_B vdd bw
XW10 VSS_B vss bw
XW11 VSSA_B vssa bw
XP_VDDA vdda vdda_r vdd vss iovdd iovss ${PB:+vdda_b }sg13g2_IOPadAnalog
XP_VSSA vssa vssa_r vdd vss iovdd iovss ${PB:+vssa_b }sg13g2_IOPadAnalog
XP_VSSAG vssa vssag_r vdd vss iovdd iovss ${PB:+vssag_b }sg13g2_IOPadAnalog
XP_VSSAS vssa vssas_r vdd vss iovdd iovss ${PB:+vssas_b }sg13g2_IOPadAnalog
XP_VREF vref vref_r vdd vss iovdd iovss ${PB:+vref_b }sg13g2_IOPadAnalog
XP_VBUF vbuf vbuf_r vdd vss iovdd iovss ${PB:+vbuf_b }sg13g2_IOPadAnalog
XP_EN en en_r vdd vss iovdd iovss ${PB:+en_b }sg13g2_IOPadAnalog
XP_VDD vdd vss iovdd iovss sg13g2_IOPadVdd
XP_VSS vdd vss iovdd iovss sg13g2_IOPadVss
XP_IOVDD vdd vss iovdd iovss sg13g2_IOPadIOVdd
XP_IOVSS1 vdd vss iovdd iovss sg13g2_IOPadIOVss
XP_IOVSS2 vdd vss iovdd iovss sg13g2_IOPadIOVss
XC1 vdd vss iovdd iovss sg13g2_Corner
XC2 vdd vss iovdd iovss sg13g2_Corner
XC3 vdd vss iovdd iovss sg13g2_Corner
XC4 vdd vss iovdd iovss sg13g2_Corner
X1 vdda vssa vref vbuf en $3 $2
.ends
EOD
}

# 1. DC over temperature, IO supply on and off
for io in 3.3 0; do
{ hdr $NET bgr ""; cat <<EOD
VA va 0 3.3
VIO vio 0 $io
VC vc 0 1.2
XC va 0 vref vbuf va vio 0 vc 0 chip
.control
dc temp -40 125 5
let vr=v(vref)
let vb=v(vbuf)
meas dc vr_min min vr
meas dc vr_max max vr
meas dc vb_min min vb
meas dc vb_max max vb
meas dc ia27 find i(VA) at=25
meas dc iio125 find i(VIO) at=125
meas dc ia125 find i(VA) at=125
echo "DC IOVDD=$io V: VREF \$&vr_min to \$&vr_max V, VBUF \$&vb_min to \$&vb_max V, -40..125 C; IVDDA(25C)=\$&ia27 A IVDDA(125C)=\$&ia125 A IIOVDD(125C)=\$&iio125 A"
let tc=(vr_max-vr_min)/1.2/165*1e6
echo "DC IOVDD=$io V: VREF TC (box) \$&tc ppm/C"
.endc
.end
EOD
} > $G/chip_dc_${TAG}_$io.spice
ngspice -b $G/chip_dc_${TAG}_$io.spice 2>&1 | grep "^DC " >> $OUT
done

# 2. Loop stability with the VREF pad and board capacitance (pre-layout loop-broken netlist)
if [ "$NET" = netlist/bgr.spice ]; then
bash sim/tb/mk_stb.sh
for c in 0 10p 100p 1n 10n 100n; do
{ hdr sim/tb/bgr_stb.spice bgr_stb inj; cat <<EOD
VA va 0 3.3
VIO vio 0 3.3
VC vc 0 1.2
VINJ inj 0 dc 0 ac 1
XC va 0 vref vbuf va vio 0 vc 0 inj chip
$( [ $c = 0 ] || echo "CL vref 0 $c" )
.control
foreach t -40 27 125
  option temp = \$t
  ac dec 20 0.1 1G
  let T = -v(xc.x1.o1)/v(xc.x1.g3)
  let Tdb = db(T)
  let Tph = 180/PI*cph(T)
  meas ac fu when Tdb=0
  meas ac ph_u find Tph when Tdb=0
  let pm=180+ph_u
  echo "STB CVREF=$c T=\$t fu=\$&fu Hz PM=\$&pm deg"
end
.endc
.end
EOD
} > $G/chip_stb_${TAG}_$c.spice
ngspice -b $G/chip_stb_${TAG}_$c.spice 2>&1 | grep "^STB" >> $OUT
done
fi

# 3. Power-up: together, and IOVDD 100 us late
for d in 1n 100u; do
t2=$( [ $d = 1n ] && echo 10u || echo 110u )
{ hdr $TNET bgr ""; cat <<EOD
VA va 0 pwl 0 0 10u 3.3
VIO vio 0 pwl 0 0 $d 0 $t2 3.3
VC vc 0 pwl 0 0 10u 1.2
XC va 0 vref vbuf va vio 0 vc 0 chip
CB vbuf 0 100p
.control
tran 0.1u 400u 0 20n uic
meas tran vr find v(vref) at=399u
meas tran vb find v(vbuf) at=399u
meas tran vr50 find v(vref) at=50u
meas tran t99 when v(vbuf)=1.19 rise=1
echo "POWERUP IOVDD delay=$d: VREF(50us)=\$&vr50 V VREF(400us)=\$&vr V VBUF(400us)=\$&vb V VBUF at 1.19 V after \$&t99 s"
.endc
.end
EOD
} > $G/chip_up_${TAG}_$d.spice
ngspice -b $G/chip_up_${TAG}_$d.spice 2>&1 | grep "^POWERUP" >> $OUT &
done

# 6. PSRR at the board with 0 / 10 nF / 100 nF on the VREF pin (VBUF with 100 pF)
for c in 0 10n 100n; do
{ hdr $NET bgr ""; cat <<EOD
VA va 0 dc 3.3 ac 1
VIO vio 0 3.3
VC vc 0 1.2
XC va 0 vref vbuf va vio 0 vc 0 chip
CB vbuf 0 100p
$( [ $c = 0 ] || echo "CR vref 0 $c" )
.control
ac dec 20 1 10Meg
let pr=-db(v(vref))
let pb=-db(v(vbuf))
meas ac r1k find pr at=1k
meas ac r100k find pr at=100k
meas ac r1m find pr at=1Meg
meas ac b1k find pb at=1k
meas ac b100k find pb at=100k
meas ac b1m find pb at=1Meg
echo "PSRR CVREF=$c: VREF \$&r1k / \$&r100k / \$&r1m dB, VBUF \$&b1k / \$&b100k / \$&b1m dB at 1 kHz / 100 kHz / 1 MHz"
.endc
.end
EOD
} > $G/chip_psrr_${TAG}_$c.spice
ngspice -b $G/chip_psrr_${TAG}_$c.spice 2>&1 | grep "^PSRR" >> $OUT &
done

# 4. Supply step and 5. load step
{ hdr $TNET bgr ""; cat <<EOD
VA va 0 pwl 0 3.3 50u 3.3 50.1u 3.6 150u 3.6 150.1u 3.3
VIO vio 0 3.3
VC vc 0 1.2
XC va 0 vref vbuf va vio 0 vc 0 chip
CB vbuf 0 100p
.control
tran 10n 250u 0 10n
meas tran r0 find v(vref) at=49u
meas tran rpk max v(vref) from=50u to=60u
meas tran rmn min v(vref) from=150u to=160u
meas tran b0 find v(vbuf) at=49u
meas tran bpk max v(vbuf) from=50u to=60u
meas tran bmn min v(vbuf) from=150u to=160u
let er=max(rpk-r0, r0-rmn)*1e3
let eb=max(bpk-b0, b0-bmn)*1e3
echo "SUPPLYSTEP 3.3-3.6 V in 100 ns: peak error VREF \$&er mV, VBUF \$&eb mV"
.endc
.end
EOD
} > $G/chip_step_${TAG}.spice
ngspice -b $G/chip_step_${TAG}.spice 2>&1 | grep "^SUPPLYSTEP" >> $OUT &
{ hdr $TNET bgr ""; cat <<EOD
VA va 0 3.3
VIO vio 0 3.3
VC vc 0 1.2
XC va 0 vref vbuf va vio 0 vc 0 chip
CB vbuf 0 100p
IL vbuf 0 pulse(0 100u 100u 1u 1u 100u 1)
.control
tran 0.1u 300u 0 20n
meas tran v0 find v(vbuf) at=99u
meas tran vmin min v(vbuf) from=100u to=200u
meas tran vmax max v(vbuf) from=200u to=300u
let dn=(v0-vmin)*1e3
let up=(vmax-v0)*1e3
echo "LOADSTEP 0-100 uA, 100 pF at the board: dip \$&dn mV, overshoot \$&up mV"
.endc
.end
EOD
} > $G/chip_load_${TAG}.spice
ngspice -b $G/chip_load_${TAG}.spice 2>&1 | grep "^LOADSTEP" >> $OUT &
wait
cat $OUT
# fail on a missing or empty result (a failed analysis leaves "= " or a blank value)
for k in DC PSRR POWERUP SUPPLYSTEP LOADSTEP; do grep -q "^$k" $OUT || { echo "run_chip.sh: no $k result" >&2; exit 1; }; done
! grep -qE '= |  (mV|dB|V|s|Hz)\b|/  /' $OUT || { echo "run_chip.sh: empty result in $OUT" >&2; exit 1; }
