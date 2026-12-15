#!/bin/bash
# Supply-step transient (3.3 -> 3.6 V in 100 ns at 50 us, back at 150 us), typical, 27 C.
# A loop-stability check that works on the extracted netlist (no loop-breaking needed).
NET=${1:-netlist/bgr.spice}; TAG=${2:-pre}
source sim/env.sh   # PDK and ngspice settings, also when run outside make
mkdir -p sim/tb/gen
cat > sim/tb/gen/step_$TAG.spice <<EOD
* supply step $TAG
.include sim/tb/models_tt.inc
.include $NET
VDD vdd 0 pwl 0 3.3 50u 3.3 50.1u 3.6 150u 3.6 150.1u 3.3
X1 vdd 0 vref vbuf vdd bgr
.control
tran 10n 250u 0 10n
set wr_singlescale
set wr_vecnames
wrdata sim/tb/res_step_$TAG.txt v(vref) v(vdd)
meas tran v0 find v(vref) at=49u
meas tran vpk max v(vref) from=50u to=60u
meas tran vlo min v(vref) from=50u to=60u
meas tran v1 find v(vref) at=149u
meas tran vhi max v(vref) from=150u to=160u
meas tran vmn min v(vref) from=150u to=160u
meas tran v2 find v(vref) at=249u
let epk=max(max(vpk-v0, v0-vlo), max(vhi-v1, v1-vmn))*1e3
echo "epk \$&epk mV (largest VREF swing after either edge)"
.endc
.end
EOD
out=$(ngspice -b sim/tb/gen/step_$TAG.spice 2>&1 | grep -E "^(v0|vpk|vlo|vhi|vmn|v1|v2|epk) ")
echo "$out" | sed "s/^/[$TAG] /"
grep -q "^vpk " <<< "$out" || { echo "[$TAG] run_step.sh: no result, the simulation failed" >&2; exit 1; }
