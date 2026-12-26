* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_peng_acbc ip im out bias vdd vss
${prefix}1 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}2 out n6 vdd vdd ${pmos} ${drive}
${prefix}3 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n11 ip n12 n12 ${pmos} ${inp}
${prefix}8 n13 im n12 n12 ${pmos} ${inp}
${prefix}9 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n5 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 out n7 vss vss ${nmos} ${sink}
${prefix}16 n7 n9 vss vss ${nmos} ${tail}
${prefix}17 n9 n9 vss vss ${nmos} ${tail}
${prefix}18 n13 n16 vss vss ${nmos} ${tail}
${prefix}19 n10 n14 n13 vss ${nmos} ${tail}
${prefix}20 n11 n16 vss vss ${nmos} ${tail}
${prefix}21 n6 n14 n11 vss ${nmos} ${tail}
${prefix}22 n17 n16 vss vss ${nmos} ${tail}
${prefix}23 n5 n9 vss vss ${nmos} ${tail}
${prefix}24 n14 n14 vss vss ${nmos} ${tail}
${prefix}25 n16 n14 n17 vss ${nmos} ${tail}
${prefix}26 n18 n16 vss vss ${nmos} ${tail}
${prefix}27 n15 n14 n18 vss ${nmos} ${tail}
G28 n8 vss cur='v(bias,vss)*10u/vd'
C29 n7 n5 'ccpf*1p'
C30 n6 out 'ccpf*1p'
.ends ag_peng_acbc
