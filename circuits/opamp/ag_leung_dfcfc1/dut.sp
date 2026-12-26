* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_leung_dfcfc1 ip im out bias vdd vss
${prefix}1 out n5 vdd vdd ${pmos} ${drive}
${prefix}2 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 ip n11 n11 ${pmos} ${inp}
${prefix}7 n12 im n11 n11 ${pmos} ${inp}
${prefix}8 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n16 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 out n6 vss vss ${nmos} ${sink}
${prefix}15 n6 n8 vss vss ${nmos} ${tail}
${prefix}16 n8 n8 vss vss ${nmos} ${tail}
${prefix}17 n12 n16 vss vss ${nmos} ${tail}
${prefix}18 n9 n13 n12 vss ${nmos} ${tail}
${prefix}19 n10 n16 vss vss ${nmos} ${tail}
${prefix}20 n5 n13 n10 vss ${nmos} ${tail}
${prefix}21 n17 n16 vss vss ${nmos} ${tail}
${prefix}22 n15 n6 vss vss ${nmos} ${tail}
${prefix}23 n13 n13 vss vss ${nmos} ${tail}
${prefix}24 n16 n13 n17 vss ${nmos} ${tail}
${prefix}25 n18 n16 vss vss ${nmos} ${tail}
${prefix}26 n14 n13 n18 vss ${nmos} ${tail}
G27 n7 vss cur='v(bias,vss)*10u/vd'
C28 n6 n15 'ccpf*1p'
C29 n5 out 'ccpf*1p'
.ends ag_leung_dfcfc1
