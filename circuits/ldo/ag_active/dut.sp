* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_active vref out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 n7 ib vss vss ${nmos} ${tail}
${prefix}2 n8 vref n7 vss ${nmos} ${inp}
${prefix}3 n9 fb n7 vss ${nmos} ${inp}
${prefix}4 n10 ib vss vss ${nmos} ${tail}
${prefix}5 n11 ib vss vss ${nmos} ${tail}
${prefix}6 n12 n13 vss vss ${nmos} ${tail}
${prefix}7 n13 n13 vss vss ${nmos} ${tail}
${prefix}8 n14 vref n11 vss ${nmos} ${inp}
${prefix}9 ib ib vss vss ${nmos} ${tail}
${prefix}10 n15 n16 vss vss ${nmos} ${tail}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}13 fb n8 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n10 fb fb ${pmos} ${mir}
${prefix}15 n11 n10 out out ${pmos} ${mir}
${prefix}16 out n12 vdd vdd ${pmos} ${drive} M=8
${prefix}17 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n15 n15 vdd vdd ${pmos} ${mir}
R21 ib n16 10k
C22 n8 vss 'ccpf*1p'
C23 n14 out 'ccpf*1p'
C24 out n16 'ccpf*1p'
.ends ag_active
