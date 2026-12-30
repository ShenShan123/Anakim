* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
* Direct PMOS gate drive with ratioed mirrors and Miller compensation.
.subckt git_lead_direct vref out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vdd vdd ${pmos} ${tail}
${prefix}2 n7 ib vdd vdd ${pmos} ${tail}
${prefix}3 n8 ib vdd vdd ${pmos} ${tail}
${prefix}4 n9 ib vdd vdd ${pmos} ${tail}
${prefix}5 n10 ib vdd vdd ${pmos} ${tail} M=2
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}10 out n12 vdd vdd ${pmos} ${drive} M=4
${prefix}12 n16 fb n10 n10 ${pmos} ${inp} M=4
${prefix}13 n17 vscale n10 n10 ${pmos} ${inp} M=4
${prefix}14 n9 n9 vss vss ${nmos} ${tail}
${prefix}15 n7 n9 n18 vss ${nmos} ${tail} M=4
${prefix}16 n8 n9 n19 vss ${nmos} ${tail} M=4
${prefix}17 n11 n9 n16 vss ${nmos} ${tail} M=4
${prefix}18 n12 n9 n17 vss ${nmos} ${tail} M=4
${prefix}19 n18 n7 vss vss ${nmos} ${tail} M=4
${prefix}20 n19 n7 vss vss ${nmos} ${tail} M=4
${prefix}21 n16 n7 vss vss ${nmos} ${tail} M=8
${prefix}22 n17 n7 vss vss ${nmos} ${tail} M=8
* Compare 0.80 Vref to 0.64 Vout. The target remains 0.70 VDD.
Rref vref vscale 100k
Rbase vscale vss 400k
Rtop out fb 180k
Rbot fb vss 320k
C27 n12 out 'ccpf*1p'
Clead out fb 'ccpf*1p'
.ends git_lead_direct
