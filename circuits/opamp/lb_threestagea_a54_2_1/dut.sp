* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_threestagea_a54_2_1 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n7 ib vss vss ${nmos} ${tail}
${prefix}6 n9 n6 n10 n10 ${nmos} ${tail}
${prefix}7 n8 ib vss vss ${nmos} ${tail}
${prefix}8 n11 n6 n12 n12 ${nmos} ${tail}
${prefix}9 n10 n11 vss vss ${nmos} ${tail}
${prefix}10 n12 n11 vss vss ${nmos} ${tail}
${prefix}11 n13 ip n14 n14 ${nmos} ${inp}
${prefix}12 n15 im n14 n14 ${nmos} ${inp}
${prefix}13 n14 ib vss vss ${nmos} ${tail}
${prefix}14 n9 n8 n15 n15 ${pmos} ${mir}
${prefix}15 n11 n8 n13 n13 ${pmos} ${mir}
${prefix}16 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}17 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}18 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}19 n16 n16 vss vss ${nmos} ${tail}
${prefix}20 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n7 vdd vdd ${pmos} ${mir}
${prefix}22 n17 n16 vss vss ${nmos} ${tail}
${prefix}23 out n17 vss vss ${nmos} ${sink}
${prefix}24 out n7 vdd vdd ${pmos} ${drive}
C25 out vss 'ccpf*1p'
C26 n17 out 'ccpf*1p'
.ends lb_threestagea_a54_2_1
