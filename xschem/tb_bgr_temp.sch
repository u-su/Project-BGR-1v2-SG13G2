v {xschem version=3.4.5 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
T {Testbench: VREF versus temperature, -40 to 125 C, VDD = 3.3 V, typical models} -200 -300 0 0 0.4 0.4 {}
N 0 -80 0 -180 {lab=VDD}
N 0 -180 -120 -180 {lab=VDD}
N -120 -180 -120 -150 {lab=VDD}
N -120 -90 -120 120 {lab=GND}
N 0 80 0 120 {lab=GND}
N -120 120 0 120 {lab=GND}
N 100 0 160 0 {lab=VREF}
C {bgr.sym} 0 0 0 0 {name=x1}
C {vsource.sym} -120 -120 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 0 120 0 0 {name=l1 lab=GND}
C {lab_pin.sym} 160 0 0 1 {name=l2 sig_type=std_logic lab=VREF}
C {lab_pin.sym} 0 -180 0 1 {name=l3 sig_type=std_logic lab=VDD}
N 100 40 160 40 {lab=VBUF}
C {lab_pin.sym} 160 40 0 1 {name=l4 sig_type=std_logic lab=VBUF}
N -100 0 -160 0 {lab=VDD}
C {lab_pin.sym} -160 0 0 0 {name=l5 sig_type=std_logic lab=VDD}
C {code_shown.sym} 250 -250 0 0 {name=MODELS only_toplevel=true
format="tcleval( @value )"
value=".lib cornerHBT.lib hbt_typ
.lib cornerRES.lib res_typ
.lib cornerMOShv.lib mos_tt
.lib cornerCAP.lib cap_typ"}
C {code_shown.sym} 250 -100 0 0 {name=NGSPICE only_toplevel=true
value=".control
dc temp -40 125 1
let tc = (maximum(v(vref))-minimum(v(vref)))/mean(v(vref))/165*1e6
meas dc v25 find v(vref) at=25
meas dc i25 find i(VDD) at=25
echo \\"TC_PPM=$&tc\\"
.endc"}
