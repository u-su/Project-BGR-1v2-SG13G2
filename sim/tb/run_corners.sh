#!/bin/bash
# Corner sweep (5 MOS x 3 HBT x 3 RES): DC temp sweep at 3.3 V, and
# supply-ramp start-up (10 us and 1 ms) at -40/27/125 C.
# Writes sim/results/corners.txt. Exit 1 if any start-up misses 1.2 V +- 80 mV.
# NET=<netlist> OUT=<file> TAG=<prefix> select the netlist (default: pre-layout).
# STSET="tt_typ_typ ss_wcs_wcs ..." limits the start-up transients to those corners ("-" elsewhere).
# MOSSET="tt ss" limits the MOS corners (default all five).
source sim/env.sh   # PDK and ngspice settings, also when run outside make
mkdir -p sim/results sim/tb/gen
export NET=${NET:-netlist/bgr.spice} TAG=${TAG:-c} STSET=${STSET:-}
out=${OUT:-sim/results/corners.txt}
echo "mos hbt res vref25 vmin vmax tc_ppm idd25_uA st10u_m40 st10u_27 st10u_125 st1m_m40 st1m_27 st1m_125" > $out
fail=0
run1() {
mos=$1; hbt=$2; res=$3
d=sim/tb/gen/${TAG}_${mos}_${hbt}_${res}
lib=".lib cornerHBT.lib hbt_$hbt
.lib cornerRES.lib res_$res
.lib cornerMOShv.lib mos_$mos
.lib cornerCAP.lib cap_typ
.include $NET"
cat > $d.dc.spice <<EOD
* dc $mos $hbt $res
$lib
VDD vdd 0 3.3
X1 vdd 0 vref vbuf vdd bgr
.control
dc temp -40 125 1
let tc = (maximum(v(vref))-minimum(v(vref)))/mean(v(vref))/165*1e6
let vmn = minimum(v(vref))
let vmx = maximum(v(vref))
meas dc v25 find v(vref) at=25
meas dc i25 find i(VDD) at=25
let iu = -i25*1e6
echo "RES_DC \$&v25 \$&vmn \$&vmx \$&tc \$&iu"
.endc
.end
EOD
# start-up: one ngspice run per (ramp, temperature); max step 20 ns for the 10 us ramp, 100 ns for 1 ms,
# end time = ramp + 290 us (VREF read 10 ns before the end)
mk_tr() {
cat > $d.tr_$1_$2.spice <<EOD
* start-up $mos $hbt $res ramp $1 temp $2
$lib
.option temp=$2
VDD vdd 0 pwl 0 0 $1 3.3
X1 vdd 0 vref vbuf vdd bgr
.control
tran 100n $3 0 $4 uic
meas tran vend find v(vref) at=$5
echo "RES_ST \$&vend"
.endc
.end
EOD
}
dc=$(ngspice -b $d.dc.spice 2>&1 | grep RES_DC | cut -d' ' -f2-)
st=""
if [ -n "$STSET" ] && ! grep -qw "${mos}_${hbt}_${res}" <<< "$STSET"; then echo "$mos $hbt $res $dc - - - - - -"; return; fi
for r in 10u 1m; do for t in -40 27 125; do
  case $r in 10u) te=300u; tm=20n; tv=299.99u;; 1m) te=1.29m; tm=100n; tv=1.28999m;; esac
  mk_tr $r $t $te $tm $tv
  v=$(ngspice -b $d.tr_${r}_${t}.spice 2>&1 | grep RES_ST | cut -d' ' -f2)
  st="$st ${v:-FAIL}"
done; done
echo "$mos $hbt $res $dc $st"
}
export -f run1
for mos in ${MOSSET:-tt ss ff sf fs}; do for hbt in typ bcs wcs; do for res in typ bcs wcs; do echo "$mos $hbt $res"; done; done; done \
 | xargs -P ${PAR:-10} -L1 bash -c 'run1 $0 $1 $2' | sort -k1,1 -k2,2 -k3,3 >> $out
column -t $out
python3 - "$out" <<'PY'
import sys
rows=[l.split() for l in open(sys.argv[1]).read().splitlines()[1:]]
def ok(v):
    if v == "-": return True
    try: return abs(float(v)-1.2) <= 0.08
    except ValueError: return False
bad=[r for r in rows if len(r)<14 or not all(ok(v) for v in r[8:14])]
tc=[float(r[6]) for r in rows if len(r)>=14]
nst=sum(1 for r in rows for v in r[8:14] if v != "-")
print("corners:",len(rows)," start-up runs:",nst," start-up failures:",len(bad)," worst TC ppm/C:",max(tc)," VREF25 range:",min(float(r[3]) for r in rows),max(float(r[3]) for r in rows))
sys.exit(1 if bad else 0)
PY
