* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_tan_clia ip im out bias vdd vss
${prefix}1 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 out n8 vdd vdd ${pmos} ${drive}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n10 ip n11 n11 ${pmos} ${inp}
${prefix}8 n12 im n11 n11 ${pmos} ${inp}
${prefix}9 n11 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}13 n5 n7 vss vss ${nmos} ${tail}
${prefix}14 n7 n15 vss vss ${nmos} ${tail}
${prefix}15 n7 n7 vss vss ${nmos} ${tail}
${prefix}16 n12 n15 vss vss ${nmos} ${tail}
${prefix}17 n9 n14 n12 vss ${nmos} ${tail}
${prefix}18 n10 n15 vss vss ${nmos} ${tail}
${prefix}19 n8 n14 n10 vss ${nmos} ${tail}
${prefix}20 n16 n15 vss vss ${nmos} ${tail}
${prefix}21 n15 n14 n17 vss ${nmos} ${tail}
${prefix}22 n6 n14 n16 vss ${nmos} ${tail}
${prefix}23 n17 n15 vss vss ${nmos} ${tail}
${prefix}24 out n5 vss vss ${nmos} ${sink}
${prefix}25 n14 n14 vss vss ${nmos} ${tail}
G26 n13 vss cur='v(bias,vss)*10u/vd'
C27 n10 out 'ccpf*1p'
C28 n18 vss 'ccpf*1p'
R29 n5 n18 10k
.ends ag_tan_clia
