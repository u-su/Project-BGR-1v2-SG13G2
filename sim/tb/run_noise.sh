#!/bin/bash
# Output noise of VREF, typical, 27 C, 3.3 V. Usage: run_noise.sh <netlist> <tag>
# Prints the density at 10 Hz, 1 kHz, 100 kHz and the integrated noise over 0.1-10 Hz and 10 Hz-100 kHz.
NET=${1:-netlist/bgr.spice}; TAG=${2:-pre}
source sim/env.sh   # PDK and ngspice settings, also when run outside make
mkdir -p sim/tb/gen
cat > sim/tb/gen/noise_$TAG.spice <<EOD
* VREF noise $TAG
.include sim/tb/models_tt.inc
.include $NET
VDD vdd 0 dc 3.3 ac 1
X1 vdd 0 vref vbuf vdd bgr
.control
set wr_singlescale
set wr_vecnames
noise v(vref) VDD dec 20 0.1 1Meg
setplot noise1
wrdata sim/tb/res_noise_$TAG.txt onoise_spectrum
noise v(vref) VDD dec 20 0.1 10
setplot noise4
echo "RES_LF \$&onoise_total"
noise v(vref) VDD dec 20 10 100k
setplot noise6
echo "RES_BB \$&onoise_total"
.endc
.end
EOD
out=$(ngspice -b sim/tb/gen/noise_$TAG.spice 2>&1 | grep -E "RES_|rror")
echo "$out" | sed "s/^/[$TAG] /"
grep -q "RES_LF [0-9]" <<< "$out" || { echo "[$TAG] run_noise.sh: no result, the simulation failed" >&2; exit 1; }
python3 - sim/tb/res_noise_$TAG.txt $TAG <<'PY'
import sys, math
rows=[l.split() for l in open(sys.argv[1]).read().splitlines()[1:]]
f=[float(r[0]) for r in rows]; n=[float(r[1]) for r in rows]
def at(x):
    for i in range(len(f)-1):
        if f[i] <= x <= f[i+1]:
            a=(math.log10(x)-math.log10(f[i]))/(math.log10(f[i+1])-math.log10(f[i]))
            return 10**(math.log10(n[i])*(1-a)+math.log10(n[i+1])*a)
print("[%s] density nV/rtHz: 10 Hz %.0f, 1 kHz %.0f, 100 kHz %.0f" % (sys.argv[2], at(10)*1e9, at(1e3)*1e9, at(1e5)*1e9))
PY
