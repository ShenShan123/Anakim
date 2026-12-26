* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_hoilee_affc ip im out bias vdd vss
${prefix}1 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 out n5 vdd vdd ${pmos} ${drive}
${prefix}4 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n5 vdd vdd ${pmos} ${mir}
${prefix}6 n5 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n11 ip n12 n12 ${pmos} ${inp}
${prefix}9 n13 im n12 n12 ${pmos} ${inp}
${prefix}10 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n15 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n16 vss vss ${nmos} ${tail}
${prefix}16 n5 n14 n17 vss ${nmos} ${tail}
${prefix}17 n18 n16 vss vss ${nmos} ${tail}
${prefix}18 n6 n14 n18 vss ${nmos} ${tail}
${prefix}19 out n7 vss vss ${nmos} ${sink}
${prefix}20 n7 n9 vss vss ${nmos} ${tail}
${prefix}21 n9 n9 vss vss ${nmos} ${tail}
${prefix}22 n13 n16 vss vss ${nmos} ${tail}
${prefix}23 n10 n14 n13 vss ${nmos} ${tail}
${prefix}24 n11 n16 vss vss ${nmos} ${tail}
${prefix}25 n5 n14 n11 vss ${nmos} ${tail}
${prefix}26 n19 n16 vss vss ${nmos} ${tail}
${prefix}27 n14 n14 vss vss ${nmos} ${tail}
${prefix}28 n16 n14 n19 vss ${nmos} ${tail}
${prefix}29 n20 n16 vss vss ${nmos} ${tail}
${prefix}30 n15 n14 n20 vss ${nmos} ${tail}
G31 n8 vss cur='v(bias,vss)*10u/vd'
C32 out n17 'ccpf*1p'
C33 n7 out 'ccpf*1p'
.ends ag_hoilee_affc
