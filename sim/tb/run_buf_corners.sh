#!/bin/bash
# Buffer and enable over the 45 corners (5 MOS x 3 HBT x 3 RES), one row per corner:
#   offset VBUF-VREF min/max over -40..125 C (mV), IDD at 27 C (uA), VBUF drop 0 -> 100 uA at 27 C (mV),
#   IDD with EN low at 27 and 125 C (uA), buffer phase margin min over -40/27/125 C at 100 pF, no load (deg),
#   and, for the STSET corners, VBUF at the end of supply ramps (10 us, 1 ms) at -40/27/125 C with EN on VDD.
# MOSSET="tt ss" limits the MOS corners (default all five).
# NET=<netlist for DC/AC> TNET=<netlist for transients> OUT=<file> TAG=<prefix> PAR=<jobs> STSET="tt_typ_typ ..."
# Exit 1 if any start-up misses 1.2 V +- 80 mV, a phase margin is below 60 deg or an offset exceeds 10 mV.
source sim/env.sh   # PDK and ngspice settings, also when run outside make
mkdir -p sim/results sim/tb/gen
export NET=${NET:-netlist/bgr.spice}
export TNET=${TNET:-$NET} TAG=${TAG:-bc} STSET=${STSET:-}
out=${OUT:-sim/results/buf_corners.txt}
echo "mos hbt res off_min off_max idd27 drop100u ioff27 ioff125 pm_min st10u_m40 st10u_27 st10u_125 st1m_m40 st1m_27 st1m_125" > $out
run1() {
mos=$1; hbt=$2; res=$3
d=sim/tb/gen/${TAG}_${mos}_${hbt}_${res}
lib=".lib cornerHBT.lib hbt_$hbt
.lib cornerRES.lib res_$res
.lib cornerMOShv.lib mos_$mos
.lib cornerCAP.lib cap_typ"
python3 sim/tb/mk_stb_buf.py $NET $d.bgrb.spice
cat > $d.dc.spice <<EOD
$lib
.include $NET
VDD vdd 0 3.3
VEN en 0 3.3
X1 vdd 0 vref vbuf en bgr
IL vbuf 0 dc 0
.control
dc temp -40 125 5
let off=(v(vbuf)-v(vref))*1e3
let omn=minimum(off)
let omx=maximum(off)
echo "RES_D1 \$&omn \$&omx"
option temp=27
op
let idd=-i(VDD)*1e6
echo "RES_D2 \$&idd"
dc IL 0 100u 100u
let vb=v(vbuf)
let drop=(vb[0]-vb[1])*1e3
echo "RES_D3 \$&drop"
alter VEN dc=0
op
let i27=-i(VDD)*1e6
echo "RES_D4 \$&i27"
option temp=125
op
let i125=-i(VDD)*1e6
echo "RES_D5 \$&i125"
.endc
.end
EOD
cat > $d.ac.spice <<EOD
$lib
.include $d.bgrb.spice
VDD vdd 0 3.3
VEN en 0 3.3
VI inj 0 dc 0 ac 1
X1 vdd 0 vref vbuf en inj bgrb
CL vbuf 0 100p
.control
let pmmin=180
foreach t -40 27 125
  option temp=\$t
  ac dec 20 1 100Meg
  let T=-v(vbuf)/v(x1.bg)
  meas ac ph find vp(T) when vdb(T)=0
  let pm=180+ph*180/pi
  if pm < pmmin
    let pmmin=pm
  end
end
echo "RES_AC \$&pmmin"
.endc
.end
EOD
dc=$(ngspice -b $d.dc.spice 2>&1 | grep -E "^RES_D[1-5] " | sort | cut -d' ' -f2- | tr '\n' ' ')
ac=$(ngspice -b $d.ac.spice 2>&1 | grep RES_AC | cut -d' ' -f2)
if [ -n "$STSET" ] && ! grep -qw "${mos}_${hbt}_${res}" <<< "$STSET"; then echo "$mos $hbt $res $dc ${ac:-FAIL} - - - - - -"; return; fi
st=""
for r in 10u 1m; do for t in -40 27 125; do
  case $r in 10u) te=300u; tm=20n; tv=299.99u;; 1m) te=1.29m; tm=100n; tv=1.28999m;; esac
  cat > $d.tr_${r}_${t}.spice <<EOD
$lib
.include $TNET
.option temp=$t
VDD vdd 0 pwl 0 0 $r 3.3
X1 vdd 0 vref vbuf vdd bgr
CL vbuf 0 100p
.control
tran 100n $te 0 $tm uic
meas tran vend find v(vbuf) at=$tv
echo "RES_ST \$&vend"
.endc
.end
EOD
  v=$(ngspice -b $d.tr_${r}_${t}.spice 2>&1 | grep RES_ST | cut -d' ' -f2)
  st="$st ${v:-FAIL}"
done; done
echo "$mos $hbt $res $dc ${ac:-FAIL} $st"
}
export -f run1
for mos in ${MOSSET:-tt ss ff sf fs}; do for hbt in typ bcs wcs; do for res in typ bcs wcs; do echo "$mos $hbt $res"; done; done; done \
 | xargs -P ${PAR:-8} -L1 bash -c 'run1 $0 $1 $2' | sort -k1,1 -k2,2 -k3,3 >> $out
column -t $out
python3 - "$out" <<'PY'
import sys
rows=[l.split() for l in open(sys.argv[1]).read().splitlines()[1:]]
f=lambda v: float(v) if v not in ("-","FAIL") else None
bad=[]
for r in rows:
    if len(r)<16 or "FAIL" in r: bad.append(r); continue
    st=[f(v) for v in r[10:16] if v!="-"]
    if any(abs(v-1.2)>0.08 for v in st) or f(r[9])<60 or max(abs(f(r[3])),abs(f(r[4])))>10: bad.append(r)
col=lambda i: [f(r[i]) for r in rows if len(r)>=16 and f(r[i]) is not None]
print("corners:",len(rows)," failures:",len(bad)," offset mV:",round(min(col(3)),2),"to",round(max(col(4)),2),
      " IDD uA:",round(min(col(5)),1),"to",round(max(col(5)),1)," drop 100uA mV max:",round(max(col(6)),2),
      " EN-low IDD uA max (27/125 C):",round(max(col(7)),2),round(max(col(8)),2)," PM min deg:",round(min(col(9)),1),
      " start-ups:",sum(1 for r in rows for v in r[10:16] if v!="-"))
for r in bad: print("FAIL", " ".join(r))
sys.exit(1 if bad else 0)
PY
