#!/bin/bash
# VREF buffer and enable checks on a bgr netlist (default netlist/bgr.spice), typical models:
#  DC offset and load regulation (0 to 100 uA source), loop gain at CL 10/100 pF and 0/100 uA,
#  -40/27/125 C; 100 uA load step with 100 pF; enable turn-on time; shutdown current (EN low).
# Usage: [TNET=<netlist for the transient>] run_buf.sh [netlist] [tag]   -> sim/results/buf_<tag>.txt
NET=${1:-netlist/bgr.spice}; TAG=${2:-pre}; TNET=${TNET:-$NET}
source sim/env.sh   # PDK and ngspice settings, also when run outside make
G=sim/tb/gen; mkdir -p $G sim/results; OUT=sim/results/buf_$TAG.txt
python3 sim/tb/mk_stb_buf.py $NET $G/bgrb_$TAG.spice
{
cat > $G/buf_dc_$TAG.spice <<EOD
.include sim/tb/models_tt.inc
.include $NET
VDD vdd 0 dc 3.3
VEN en 0 dc 3.3
X1 vdd 0 vref vbuf en bgr
IL vbuf 0 dc 0
.control
op
let off=(v(vbuf)-v(vref))*1e3
let idd=-i(VDD)*1e6
echo "DC vref=\$&v(vref) V  vbuf=\$&v(vbuf) V  offset=\$&off mV  IDD=\$&idd uA"
dc IL 0 100u 5u
let vb=v(vbuf)
meas dc v0 find vb at=0
meas dc v100 find vb at=100u
let dv=(v0-v100)*1e3
echo "LOAD 0 to 100 uA: VBUF drops \$&dv mV"
alter VEN dc=0
op
let idd=-i(VDD)*1e6
echo "OFF (EN low) IDD=\$&idd uA  VBUF=\$&v(vbuf) V"
.endc
.end
EOD
ngspice -b $G/buf_dc_$TAG.spice 2>&1 | grep -E "^(DC|LOAD|OFF) "
for c in "0 10p" "0 100p" "100u 10p" "100u 100p"; do set -- $c
cat > $G/buf_stb_$TAG.spice <<EOD
.include sim/tb/models_tt.inc
.include $G/bgrb_$TAG.spice
VDD vdd 0 dc 3.3
VEN en 0 dc 3.3
VI inj 0 dc 0 ac 1
X1 vdd 0 vref vbuf en inj bgrb
CL vbuf 0 $2
IL vbuf 0 dc $1
.control
foreach t -40 27 125
  set temp=\$t
  ac dec 20 1 100Meg
  let T=-v(vbuf)/v(x1.bg)
  let Tdb=db(T)
  let Tph=180/pi*cph(T)
  meas ac A0 find Tdb at=10
  meas ac fu when Tdb=0
  meas ac ph find Tph when Tdb=0
  let pm=180+ph
  echo "LOOP IL=$1 CL=$2 T=\$t A0=\$&A0 dB fu=\$&fu Hz PM=\$&pm deg"
end
.endc
.end
EOD
ngspice -b $G/buf_stb_$TAG.spice 2>&1 | grep "^LOOP"
done
cat > $G/buf_step_$TAG.spice <<EOD
.include sim/tb/models_tt.inc
.include $TNET
VDD vdd 0 dc 3.3
VEN en 0 pulse(0 3.3 20u 1u 1u 1 2)
X1 vdd 0 vref vbuf en bgr
CL vbuf 0 100p
IL vbuf 0 pulse(0 100u 600u 1u 1u 300u 2)
.control
tran 0.2u 1200u 0 20n
meas tran t99 when v(vbuf)=1.19 rise=1
let ton=(t99-20e-6)*1e6
meas tran vpre find v(vbuf) at=590u
meas tran vmin min v(vbuf) from=600u to=800u
meas tran vmax max v(vbuf) from=900u to=1100u
let dn=(vpre-vmin)*1e3
let up=(vmax-vpre)*1e3
echo "ENABLE turn-on to 1.19 V: \$&ton us"
echo "STEP 0 to 100 uA, 1 us edges, 100 pF: dip \$&dn mV, overshoot on release \$&up mV"
.endc
.end
EOD
ngspice -b $G/buf_step_$TAG.spice 2>&1 | grep -E "^(ENABLE|STEP) "
} | tee $OUT
