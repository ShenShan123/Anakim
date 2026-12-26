* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_yan_az ip im out bias vdd vss
${prefix}1 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}3 out n9 vdd vdd ${pmos} ${drive}
${prefix}4 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}7 n11 ip n12 n12 ${pmos} ${inp}
${prefix}8 n13 im n12 n12 ${pmos} ${inp}
${prefix}9 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n15 n13 vss vss ${nmos} ${tail}
${prefix}13 n16 n11 vss vss ${nmos} ${tail}
${prefix}14 out n5 vss vss ${nmos} ${sink}
${prefix}15 n10 n17 vss vss ${nmos} ${tail}
${prefix}16 n5 n10 vss vss ${nmos} ${tail}
${prefix}17 n13 n14 vss vss ${nmos} ${tail}
${prefix}18 n6 n15 n13 vss ${nmos} ${tail}
${prefix}19 n11 n14 vss vss ${nmos} ${tail}
${prefix}20 n9 n16 n11 vss ${nmos} ${tail}
${prefix}21 n14 n14 vss vss ${nmos} ${tail}
G22 n8 vss cur='v(bias,vss)*10u/vd'
C23 n17 vss 'ccpf*1p'
C24 n11 out 'ccpf*1p'
R25 n10 n17 10k
R26 n7 n16 10k
R27 n7 n15 10k
.ends ag_yan_az
