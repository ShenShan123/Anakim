* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_qu_lec ip im out bias vdd vss
${prefix}1 n5 n6 n7 vdd ${pmos} ${mir}
${prefix}2 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}5 out n8 vdd vdd ${pmos} ${drive}
${prefix}6 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n12 ip n13 n13 ${pmos} ${inp}
${prefix}9 n14 im n13 n13 ${pmos} ${inp}
${prefix}10 n13 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}16 n5 n18 vss vss ${nmos} ${tail}
${prefix}17 n5 n19 vss vss ${nmos} ${tail}
${prefix}18 n14 n18 vss vss ${nmos} ${tail}
${prefix}19 n11 n17 n14 vss ${nmos} ${tail}
${prefix}20 n12 n18 vss vss ${nmos} ${tail}
${prefix}21 n8 n17 n12 vss ${nmos} ${tail}
${prefix}22 n20 n18 vss vss ${nmos} ${tail}
${prefix}23 n9 n9 vss vss ${nmos} ${tail}
${prefix}24 n18 n17 n21 vss ${nmos} ${tail}
${prefix}25 n6 n17 n20 vss ${nmos} ${tail}
${prefix}26 n21 n18 vss vss ${nmos} ${tail}
${prefix}27 out n16 vss vss ${nmos} ${sink}
${prefix}28 n16 n5 vss vss ${nmos} ${tail}
${prefix}29 n10 n5 vss vss ${nmos} ${tail}
${prefix}30 n17 n17 vss vss ${nmos} ${tail}
G31 n15 vss cur='v(bias,vss)*10u/vd'
C32 n8 out 'ccpf*1p'
C33 n19 vss 'ccpf*1p'
R34 n19 n9 10k
.ends ag_qu_lec
