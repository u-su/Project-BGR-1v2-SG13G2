#!/bin/bash
# Monte Carlo of the bandgap (pre-layout netlist), one ngspice run per sample with its own seed.
#   KIND=mismatch : device mismatch (PDK *_mismatch libraries, mm_ok=1 on every MOS, rppd, cap_cmim)
#                   at the MOS corner MOS=tt|ss|ff|sf|fs (HBT, RES, CAP typical)
#   KIND=process  : global process variation (PDK *_stat libraries)
# Each sample: VREF, supply current and buffer offset (VBUF - VREF, no load) at 27 C; temperature sweep -40..125 C (box TC).
# The PDK has no mismatch model for pnpMPA (only global process variation), so Q1/Q2 mismatch is not included.
# Usage: KIND=mismatch MOS=tt N=300 PAR=6 bash sim/tb/run_mc.sh   -> sim/results/mc_<kind>_<mos>.txt
KIND=${KIND:-mismatch}; MOS=${MOS:-tt}; N=${N:-300}; PAR=${PAR:-6}; NET=${NET:-netlist/bgr.spice}
# S0: first sample number (seed 1000 + sample), to split a long run into parts with distinct seeds
S0=${S0:-1}
# MMSEL: regex of the netlist lines that get mismatch (default all MOS, resistors, MIM); TAGX: suffix for the result name
MMSEL=${MMSEL:-^X(M|R|CC)}; TAGX=${TAGX:-}
export KIND MOS NET
mkdir -p sim/tb/gen sim/results
TAG=mc_${KIND}_${MOS}${TAGX}
OUT=sim/results/$TAG.txt
# netlist copy with mismatch enabled on every device that supports it
sed -E "/$MMSEL/ s/\$/ mm_ok=1/" "$NET" > sim/tb/gen/bgr_mm$TAGX.spice
if [ "$KIND" = mismatch ]; then
  LIBS=".lib cornerMOShv.lib mos_${MOS}_mismatch
.lib cornerHBT.lib hbt_typ
.lib cornerRES.lib res_typ_mismatch
.lib cornerCAP.lib cap_typ_mismatch
.include sim/tb/gen/bgr_mm$TAGX.spice"
else
  LIBS=".lib cornerMOShv.lib mos_tt_stat
.lib cornerHBT.lib hbt_typ_stat
.lib cornerRES.lib res_stat
.lib cornerCAP.lib cap_typ_stat
.include $NET"
fi
export LIBS TAG
one() {
  s=$1; f=sim/tb/gen/${TAG}_$s.spice
  cat > $f <<EOD
* $TAG sample $s
.option seed=$((1000 + s))
$LIBS
VDD vdd 0 3.3
X1 vdd 0 vref vbuf vdd bgr
.control
dc temp -40 125 5
let tc = (maximum(v(vref))-minimum(v(vref)))/mean(v(vref))/165*1e6
meas dc v27 find v(vref) at=27
meas dc i27 find i(VDD) at=27
meas dc b27 find v(vbuf) at=27
let iu = -i27*1e6
let bo = (b27-v27)*1e3
echo "RES_MC $s \$&v27 \$&tc \$&iu \$&bo"
.endc
.end
EOD
  ngspice -b $f 2>&1 | grep RES_MC | cut -d' ' -f2-
}
export -f one
echo "sample vref27 tc_ppm idd27_uA vbuf_minus_vref_mV" > $OUT
seq $S0 $((S0 + N - 1)) | xargs -P $PAR -I{} bash -c 'one {}' | sort -n >> $OUT
python3 - "$OUT" <<'PY'
import sys, statistics as st
rows=[l.split() for l in open(sys.argv[1]).read().splitlines()[1:] if len(l.split())>=4]
v=[float(r[1]) for r in rows]; t=[float(r[2]) for r in rows]; i=[float(r[3]) for r in rows]
q=lambda a,p: sorted(a)[min(len(a)-1,int(p*len(a)))]
print("%s: %d samples" % (sys.argv[1], len(rows)))
print("VREF27 mean %.4f V  sigma %.2f mV  3sigma %.2f %%  min %.4f  max %.4f" % (st.mean(v), st.stdev(v)*1e3, 3*st.stdev(v)/st.mean(v)*100, min(v), max(v)))
print("TC mean %.1f  sigma %.1f  median %.1f  95th pct %.1f  max %.1f ppm/C" % (st.mean(t), st.stdev(t), st.median(t), q(t,0.95), max(t)))
print("IDD mean %.2f  sigma %.2f uA" % (st.mean(i), st.stdev(i)))
b=[float(r[4]) for r in rows if len(r) > 4]
if len(b) > 1: print("VBUF-VREF mean %.2f  sigma %.2f mV" % (st.mean(b), st.stdev(b)))
PY
